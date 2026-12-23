#!/bin/sh
#
# CDDL HEADER START
#
# The contents of this file are subject to the terms of the
# Common Development and Distribution License (the "License").
# You may not use this file except in compliance with the License.
#
# You can obtain a copy of the license at usr/src/OPENSOLARIS.LICENSE
# or http://www.opensolaris.org/os/licensing.
# See the License for the specific language governing permissions
# and limitations under the License.
#
# When distributing Covered Code, include this CDDL HEADER in each
# file and include the License file at usr/src/OPENSOLARIS.LICENSE.
# If applicable, add the following below this CDDL HEADER, with the
# fields enclosed by brackets "[]" replaced with your own identifying
# information: Portions Copyright [yyyy] [name of copyright owner]
#
# CDDL HEADER END
#

#
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

#
# build.sh: the public entry point of the Andromeda OS/NET build.
#
# The reference is NetBSD build.sh.  This script only orchestrates: it
# finds the gate from its own location, validates its arguments, names the
# configuration (MAKECONF=GATE_ROOT/mk.conf), bootstraps or reuses nbmake
# (usr/src/tools/bmake, with a POSIX make), lets nbmake evaluate the
# configuration, establishes the build metadata and the build identity
# once, and runs the requested operations in order with nbmake.
# Dependencies, configuration defaults and validation belong to the
# makefiles (usr/src/share/mk and the area and component makefiles); this
# script parses no mk.conf syntax.  Its only access to mk.conf is the
# update of the one maintained "VERSION= build-NUM" line when it numbers a
# development build (below).  Run "build.sh -h" for the interface.
#
# Every make runs with a cleared environment: PATH, HOME and TMPDIR are
# kept, LC_ALL=C and TZ=UTC0 are set.  Configuration reaches make only as
# command-line assignments, which take precedence over mk.conf.
#
# Validation happens in two stages.  Preliminary validation, before
# anything is created: the arguments, the names of the overrides (against
# PUBLIC_VARS below, a copy of the catalog of sunos.own.mk that must equal
# it), their values, every directory given on the command line (absolute,
# physical, outside the gate, not an existing non-directory, TOOLDIR,
# DESTDIR and PKGARCHIVE distinct and outside the object tree) and the
# availability of every requested operation.  Authoritative validation:
# nbmake evaluates mk.conf and the overrides with sunos.own.mk, which checks
# the complete effective configuration, including the directories that
# only mk.conf names; nothing is created at a configured location before.
#
# Bootstrap.  nbmake is needed to evaluate mk.conf, and mk.conf may name
# the directory nbmake is installed in.  Stage 0 uses an nbmake that
# already exists at the preliminary TOOLDIR (the -T directory, else the
# default below the preliminary object directory); when there is none, it
# bootstraps one into a private temporary directory of this invocation
# (as NetBSD's rebuildmake does), removed when build.sh exits.  That
# nbmake evaluates the configuration; the configured bootstrap then
# installs or reuses ${TOOLDIR}/bin/nbmake, and the configuration is
# evaluated again by that nbmake and must be identical.
#
# Build identity.  An invocation with a "build" operation is a system
# build.  A development build (MKRELEASE=no) is numbered: the VERSION of
# mk.conf (build-NUM) becomes the identity of this build and the VERSION
# line of mk.conf is rewritten to the next number, build-NUM+1.  The
# identity is passed to every make of the invocation (VERSION on the
# command line) and recorded in OBJROOT/builds/VERSION/ and in the object
# directory of every component built.  A release (MKRELEASE=yes) is never
# numbered and needs a clean work tree.  Concurrent invocations on one
# gate are not supported; an interrupted invocation needs no recovery:
# run build.sh again.
#
# Exit status: 0 success, 1 a failed operation or check, 2 invalid
# arguments or configuration, 3 an operation that is not available yet.
#

# The names in the caller's environment, before this script sets any
# variable.
env_names=$(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p')
LC_ALL=C
export LC_ALL
progname=build.sh
start_pwd=$(pwd -P) || exit 1

# The public configuration variables: the PUBLIC_VARS of
# usr/src/share/mk/sunos.own.mk, which build.sh compares with this list
# after every evaluation (a difference is an error).  -V accepts only these
# names, before any make runs.
PUBLIC_VARS='VERSION MKRELEASE MACHINE MACHINE_ARCH
MAKEOBJDIRPREFIX MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE
MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS
HOST_CC HOST_CXX HOST_CPPFLAGS HOST_CFLAGS HOST_CXXFLAGS
HOST_LDFLAGS HOST_LIBS HOST_AR HOST_RANLIB HOST_SH
LLVM_HOST_TRIPLE MAKE_JOBS MAKEVERBOSE MKCCACHE CCACHE_DIR
PKGPUBLISHER'
# Public variables set only in mk.conf: the system version is numbered
# from mk.conf, and a release is a committed configuration.
MKCONF_ONLY='VERSION MKRELEASE'
# Public variables that name directories.
DIR_VARS='MAKEOBJDIRPREFIX MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE CCACHE_DIR'

# --- messages ---------------------------------------------------------------

verbose=2
say() {
	printf '%s: %s\n' "$progname" "$*" >&2
}
die() {
	say "$*"
	exit 1
}
usage() {
	[ $# -eq 0 ] || say "$*"
	printf 'Run "%s -h" for help.\n' "$0" >&2
	exit 2
}
msg() {
	[ "$verbose" -lt 1 ] || printf '===> %s\n' "$*"
}
now() {
	date -u '+%Y-%m-%dT%H:%M:%SZ'
}

help() {
	cat <<'EOF'
Usage: build.sh [-h] [-M dir | -O dir] [-T dir] [-D dir] [-P dir]
                [-m machine] [-a arch] [-j jobs] [-N level]
                [-V var=value ...] operation ...

Builds the Andromeda OS/NET consolidation.  The configuration is mk.conf
in the root of the gate; the options below override it for one invocation.
Every option sets the mk.conf variable named after it; mk.conf documents
each variable, its default and its values.

Options:
  -M dir         MAKEOBJDIRPREFIX=dir: the object directory of a source
                 directory DIR is dir/DIR (and MAKEOBJDIR is cleared).
  -O dir         MAKEOBJDIR=${.CURDIR:S,^GATE_ROOT,dir,}: the object
                 directory of GATE_ROOT/X is dir/X (and MAKEOBJDIRPREFIX
                 is cleared).
  -T dir         TOOLDIR=dir: the host tool directory (nbmake, LLVM).
  -D dir         DESTDIR=dir: the installation root of the target build.
  -P dir         PKGARCHIVE=dir: the IPS repository of "publish".
  -m machine     MACHINE=machine: the target machine (amd64).
  -a arch        MACHINE_ARCH=arch: the target architecture (x86_64).
  -j jobs        MAKE_JOBS=jobs: parallel make jobs.
  -N level       MAKEVERBOSE=level: 0 quiet, 1 progress messages, 2 also
                 commands (default), 3 also "@" commands, 4 shell trace.
  -V var=value   Set the public configuration variable var (a variable of
                 mk.conf) to value; "-V var" sets it empty.  Any other
                 name is refused, and so are VERSION and MKRELEASE, which
                 only mk.conf sets.  A value may not contain "$" or a
                 newline; a directory given with -V must be absolute.
  -h             Print this help and exit.

Relative directories are relative to the current directory.  Every
directory must lie outside the gate; TOOLDIR, DESTDIR, PKGARCHIVE and the
object directories must not overlap.

Operations, run in the order given; the first failure stops the sequence:
  tools[=dir]      Build and install the host tools into TOOLDIR: dir is
                   relative to usr/src/tools (bmake, llvm); without dir,
                   every host tool built with BSD make.
  build[=dir]      Build the target (dir relative to usr/src).
  install[=dir]    Install the target into DESTDIR.
  publish          Publish the OS/NET IPS packages into PKGARCHIVE.
  test[=dir]       Run the test suites.
  analyze[=dir]    Run the Clang Static Analyzer.
  clean[=dir]      Remove the build products of dir (relative to usr/src,
                   for instance tools/llvm); without dir, of every
                   component built with BSD make.  The configuration
                   records stay.
  cleandir[=dir]   Remove the object directory of dir, only if it was
                   created by build.sh (it holds the marker .objdir).

Every invocation bootstraps nbmake into TOOLDIR when it is missing or out
of date, and records the build metadata in the object directory of the
gate (buildinfo).  Builds are incremental: an interrupted or failed
build is resumed by running the same command again.

Build numbering: an invocation with a build operation is a system build.
With MKRELEASE=no it takes VERSION (build-NUM) from mk.conf as its
identity and rewrites mk.conf to the next number, so that every
development build has its own number; operations without a build
operation are not numbered.  install uses the identity recorded with the
artifacts it installs.  A release (MKRELEASE=yes in a committed mk.conf)
is not numbered and needs a clean Git work tree.

Available now: tools (bmake, readlink, xargs, llvm), clean and cleandir
of a component built with BSD make, and build=dir and install=dir of a
component built with BSD make that builds no target code.  Every
invocation builds or reuses TOOLDIR/bin/readlink and TOOLDIR/bin/xargs,
which establish the source identity.  Not available yet (exit status 3,
nothing is done, no build number is taken): build and install of target
code (cmd/readlink, cmd/bmake, cmd/llvm: the target toolchain and sysroot
do not exist yet), of the whole target and of a legacy dmake area (such
as cmd/xargs), test, analyze and publish, which need the migration of
the target areas and of the IPS packaging to BSD make.

Exit status: 0 success, 1 failure, 2 invalid arguments or configuration,
3 operation not available.
EOF
}

# --- the gate -----------------------------------------------------------------

case $0 in
*/*)	self=$0 ;;
*)	if [ -f "$0" ]; then
		self=./$0
	else
		self=$(command -v -- "$0") || die "cannot locate $0"
	fi
	;;
esac
GATE_ROOT=$(cd -- "${self%/*}" && pwd -P) || die "cannot locate the gate"
case $GATE_ROOT in
*[!A-Za-z0-9_./+-]*)
	die "the gate path $GATE_ROOT has characters other than letters," \
	    "digits and _ . / + -"
	;;
esac
for f in build.sh usr/src/share/mk/sys.mk usr/src/share/mk/sunos.own.mk \
    usr/src/share/mk/sunos.obj.mk usr/src/share/mk/sunos.host.mk \
    usr/src/tools/bmake/Makefile usr/src/tools/mk/bmake.boot.mk \
    usr/src/contrib/bmake/Makefile.boot usr/src/contrib/CONTRIB; do
	[ -f "$GATE_ROOT/$f" ] ||
	    die "$GATE_ROOT is not an OS/NET source tree: $f is missing"
done
MAKECONF=$GATE_ROOT/mk.conf
if [ ! -f "$MAKECONF" ]; then
	die "the build configuration $MAKECONF is missing"
elif [ ! -r "$MAKECONF" ]; then
	die "the build configuration $MAKECONF is not readable"
fi
USRSRC=$GATE_ROOT/usr/src

# --- helpers ------------------------------------------------------------------

# shquote WORD: WORD quoted for eval.
shquote() {
	printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

# run CMD...: CMD with the cleared environment of the build.
run() {
	env -i PATH="$PATH" HOME="${HOME:-/}" \
	    ${TMPDIR:+"TMPDIR=$TMPDIR"} LC_ALL=C TZ=UTC0 "$@"
}

# inlist WORD LIST: WORD is a word of LIST.
inlist() {
	case " $(echo $2) " in
	*" $1 "*) return 0 ;;
	esac
	return 1
}

# abspath NAME PATH: PATH made absolute (relative to the directory
# build.sh was started in) and physical up to its longest existing
# prefix; the part that does not exist yet may not contain . or ..
# components.  The result is checked: letters, digits and _ . / + -, not
# the root directory, outside the gate, and a directory if it exists.
abspath() {
	ap_n=$1 ap_p=$2
	case $ap_p in
	'')	usage "$ap_n: empty directory" ;;
	/*)	;;
	*)	ap_p=$start_pwd/$ap_p ;;
	esac
	case $ap_p in
	*[!A-Za-z0-9_./+-]*)
		usage "$ap_n $2: only letters, digits and _ . / + - are" \
		    "supported in directory names"
		;;
	esac
	while :; do
		case $ap_p in
		*/)	ap_p=${ap_p%/} ;;
		*)	break ;;
		esac
	done
	ap_d=$ap_p ap_rest=
	while [ -n "$ap_d" ] && [ ! -d "$ap_d" ]; do
		[ -n "$ap_rest" ] || [ ! -e "$ap_d" ] ||
		    usage "$ap_n $2 exists and is not a directory"
		[ ! -h "$ap_d" ] ||
		    usage "$ap_n $2: $ap_d is a symbolic link to a" \
		    "missing directory"
		ap_rest=/${ap_d##*/}$ap_rest
		ap_d=${ap_d%/*}
	done
	[ -n "$ap_d" ] || ap_d=/
	case $ap_rest/ in
	*/./*|*/../*|*//*)
		usage "$ap_n $2: the part that does not exist yet has" \
		    "., .. or empty components"
		;;
	esac
	ap_d=$(cd -- "$ap_d" && pwd -P) || die "$ap_n $2: cannot resolve"
	[ "$ap_d" != / ] || ap_d=
	ap_p=$ap_d$ap_rest
	case $ap_p/ in
	/)	usage "$ap_n $2: the root directory is not allowed" ;;
	"$GATE_ROOT"/*)
		usage "$ap_n $2 lies inside the gate $GATE_ROOT" ;;
	esac
	printf '%s\n' "$ap_p"
}

# within A B: A is B or lies below B.
within() {
	case $1/ in
	"$2"/*)	return 0 ;;
	esac
	return 1
}

# --- arguments ----------------------------------------------------------------

ovr=		# the overrides, as quoted VAR=value words
ovnames=	# their names
# override NAME VALUE: validated before any make sees it.
override() {
	inlist "$1" "$PUBLIC_VARS" ||
	    usage "-V $1: not a public configuration variable (see mk.conf)"
	! inlist "$1" "$MKCONF_ONLY" ||
	    usage "-V $1: $1 is set only in mk.conf (development builds" \
	    "are numbered from it, a release is a committed configuration)"
	case $2 in
	*'
'*)	usage "-V $1: the value contains a newline" ;;
	esac
	eval "ov_$1=\$2"
	ovr="$ovr $(shquote "$1=$2")"
	ovnames="$ovnames $1"
}
# uservalue NAME VALUE: an override given with -V: no make expression,
# and an absolute directory for a directory variable.
uservalue() {
	case $2 in
	*'$'*)	usage "-V $1: the value may not contain \"\$\"" \
		    "(make expressions are not accepted on the command line)" ;;
	esac
	if inlist "$1" "$DIR_VARS" && [ -n "$2" ]; then
		case $2 in
		/*)	;;
		*)	usage "-V $1=$2 is not an absolute path" \
			    "(-M -O -T -D -P accept relative directories)" ;;
		esac
		uv=$(abspath "-V $1" "$2") || exit 2
		override "$1" "$uv"
	else
		override "$1" "$2"
	fi
}
isset() {
	inlist "$1" "$ovnames"
}
ovval() {
	eval "printf '%s\n' \"\${ov_$1}\""
}

objroot0=	# the object directory of the gate, when the options name it
while getopts ':M:O:T:D:P:m:a:j:N:V:h' opt; do
	case $opt in
	M)	p=$(abspath -M "$OPTARG") || exit 2
		objroot0=$p$GATE_ROOT
		override MAKEOBJDIRPREFIX "$p"
		override MAKEOBJDIR ''
		;;
	O)	p=$(abspath -O "$OPTARG") || exit 2
		objroot0=$p
		override MAKEOBJDIRPREFIX ''
		override MAKEOBJDIR "\${.CURDIR:S,^$GATE_ROOT,$p,}"
		;;
	T)	p=$(abspath -T "$OPTARG") || exit 2
		override TOOLDIR "$p" ;;
	D)	p=$(abspath -D "$OPTARG") || exit 2
		override DESTDIR "$p" ;;
	P)	p=$(abspath -P "$OPTARG") || exit 2
		override PKGARCHIVE "$p" ;;
	m)	uservalue MACHINE "$OPTARG" ;;
	a)	uservalue MACHINE_ARCH "$OPTARG" ;;
	j)	case $OPTARG in
		''|0*|*[!0-9]*) usage "-j $OPTARG: not a positive integer" ;;
		esac
		override MAKE_JOBS "$OPTARG" ;;
	N)	case $OPTARG in
		[0-4])	;;
		*)	usage "-N $OPTARG: the level is 0, 1, 2, 3 or 4" ;;
		esac
		override MAKEVERBOSE "$OPTARG"
		verbose=$OPTARG ;;
	V)	case $OPTARG in
		[A-Za-z_]*=*)	n=${OPTARG%%=*} v=${OPTARG#*=} ;;
		[A-Za-z_]*)	n=$OPTARG v= ;;
		*)		usage "-V $OPTARG: not VAR=value" ;;
		esac
		case $n in
		*[!A-Za-z0-9_]*) usage "-V $OPTARG: bad variable name" ;;
		esac
		uservalue "$n" "$v"
		case $n in
		MAKEOBJDIRPREFIX)
			objroot0=
			[ -z "$v" ] || objroot0=$(ovval "$n")$GATE_ROOT ;;
		MAKEOBJDIR)
			objroot0=$(ovval "$n") ;;
		esac
		;;
	h)	help
		exit 0 ;;
	:)	usage "-$OPTARG needs an argument" ;;
	*)	usage "unknown option -$OPTARG" ;;
	esac
done
shift $((OPTIND - 1))
[ $# -gt 0 ] || usage "no operation given"

# Preliminary directory validation of what the command line names: the
# makefiles repeat it for the complete configuration.
for a in TOOLDIR DESTDIR PKGARCHIVE; do
	isset "$a" || continue
	pa=$(ovval "$a")
	if [ -n "$objroot0" ]; then
		if [ "$pa" = "$objroot0" ] || within "$pa" "$objroot0/usr" ||
		    within "$objroot0" "$pa"; then
			usage "$a=$pa overlaps the object directories" \
			    "($objroot0)"
		fi
	fi
	for b in TOOLDIR DESTDIR PKGARCHIVE; do
		[ "$a" != "$b" ] && isset "$b" || continue
		pb=$(ovval "$b")
		! within "$pa" "$pb" ||
		    usage "$a=$pa and $b=$pb must be distinct and not nested"
	done
done

# checkcomp OP AREA DIR: DIR is a relative path of an existing directory
# below AREA, without . or .. components.
checkcomp() {
	case $3 in
	''|/*|*//*|*/|./*|../*|*/./*|*/../*|*/.|*/..|.|..)
		usage "$1=$3: give a path relative to $2, without . or .."
		;;
	*[!A-Za-z0-9_./+-]*)
		usage "$1=$3: only letters, digits and _ . / + - are supported"
		;;
	esac
	[ -d "$2/$3" ] || usage "$1=$3: $2/$3 does not exist"
}
ops=
sysbuild=no	# an operation builds the system: the invocation is numbered
for a in "$@"; do
	case $a in
	*=*)	op=${a%%=*} comp=${a#*=} ;;
	*)	op=$a comp= ;;
	esac
	case $op in
	tools)
		[ -z "$comp" ] || checkcomp "$op" "$USRSRC/tools" "$comp" ;;
	build|install|test|analyze|clean|cleandir)
		[ -z "$comp" ] || checkcomp "$op" "$USRSRC" "$comp" ;;
	publish)
		[ "$a" = publish ] || usage "publish takes no directory" ;;
	*)	usage "unknown operation \"$a\"" ;;
	esac
	case $a in
	*=)	usage "$a: empty directory" ;;
	esac
	[ "$op" != build ] || sysbuild=yes
	ops="$ops $a"
done

# --- the private temporary directory ------------------------------------------

POSIX_MAKE=$(command -v make) ||
    die "a POSIX make(1) is required to bootstrap nbmake"
command -v git >/dev/null 2>&1 ||
    die "git is required: the source identity comes from the Git work tree"

TMPROOT=$(abspath TMPDIR "${TMPDIR:-/tmp}") || exit 2
[ -d "$TMPROOT" ] || usage "TMPDIR $TMPROOT does not exist"
TMPD=
MKCONF_TMP=$GATE_ROOT/.mk.conf.tmp
wrote_tmp=no
cleanup() {
	[ "$wrote_tmp" = no ] || rm -f "$MKCONF_TMP"
	[ -z "$TMPD" ] || rm -rf "$TMPD"
	TMPD=
}
trap cleanup 0
trap 'cleanup; exit 129' HUP
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM
i=0
until (umask 077 && mkdir "$TMPROOT/build.sh.$$.$i") 2>/dev/null; do
	i=$((i + 1))
	[ "$i" -lt 100 ] ||
	    die "cannot create a temporary directory in $TMPROOT"
done
TMPD=$TMPROOT/build.sh.$$.$i

# --- the bootstrap make and the configuration ---------------------------------

hostv() {	# NAME DEFAULT
	if isset "$1"; then ovval "$1"; else printf '%s\n' "$2"; fi
}
host0="$(hostv HOST_CC cc)
$(hostv HOST_CFLAGS '')
$(hostv HOST_LDFLAGS '')
$(hostv HOST_SH /bin/sh)"

# bootstrap TOOLDIR OBJDIR HOSTVALUES: install TOOLDIR/bin/nbmake with
# the POSIX bootstrap (an incremental no-op when it is up to date).
bootstrap() {
	bs_cc=$(printf '%s\n' "$3" | sed -n 1p)
	bs_cflags=$(printf '%s\n' "$3" | sed -n 2p)
	bs_ldflags=$(printf '%s\n' "$3" | sed -n 3p)
	bs_sh=$(printf '%s\n' "$3" | sed -n 4p)
	msg "nbmake: bootstrap or reuse $1/bin/nbmake" \
	    "(object directory $2)"
	if [ "$verbose" -ge 2 ]; then
		(cd "$USRSRC/tools/bmake" && run "$POSIX_MAKE" \
		    MAKEOBJDIRPREFIX= MAKEOBJDIR="$2" TOOLDIR="$1" \
		    HOST_CC="$bs_cc" HOST_CFLAGS="$bs_cflags" \
		    HOST_LDFLAGS="$bs_ldflags" HOST_SH="$bs_sh" install)
	else
		(cd "$USRSRC/tools/bmake" && run "$POSIX_MAKE" \
		    MAKEOBJDIRPREFIX= MAKEOBJDIR="$2" TOOLDIR="$1" \
		    HOST_CC="$bs_cc" HOST_CFLAGS="$bs_cflags" \
		    HOST_LDFLAGS="$bs_ldflags" HOST_SH="$bs_sh" install \
		    > /dev/null)
	fi || die "the bootstrap of nbmake failed"
}

# The configuration as nbmake evaluates it (sunos.own.mk, mk.conf, the
# overrides), one value per line, in the order of QVARS.  The object
# directory query runs in usr/src/tools/bmake.
QVARS='GATE_ROOT TOOLDIR __objdir _GATE_OBJDIR_ HOST_CC HOST_CFLAGS
HOST_LDFLAGS HOST_SH MAKE_JOBS MAKEVERBOSE PUBLIC_VARS VERSION MKRELEASE
MACHINE MACHINE_ARCH TARGET_TRIPLE TARGET_DATA_MODEL MKDIAGNOSTIC MKDEBUG
MKSMBPRINTING MKTESTS PKGPUBLISHER DESTDIR PKGARCHIVE MKCCACHE
HOST_MACHINE_ARCH HOST_OSTYPE'
query() {	# NBMAKE
	q_make=$1
	q_args=
	for q_v in $QVARS; do
		q_args="$q_args -V '\${$q_v}'"
	done
	# The raw MAKEOBJDIRPREFIX and MAKEOBJDIR: make evaluates them
	# itself, in every directory.
	q_args="$q_args -V MAKEOBJDIRPREFIX -V MAKEOBJDIR"
	eval "set -- $ovr $q_args"
	(cd "$USRSRC/tools/bmake" && run "$q_make" -f - MAKECONF="$MAKECONF" \
	    GATE_ROOT="$GATE_ROOT" _CONFIG_QUERY=yes "$@" print-objdir \
	    <<'EOF'
.include <sunos.obj.mk>
EOF
	) && echo .
}
# readconfig: set cf_NAME for each line of $cfg, the output of query,
# which ends with a line "." (command substitution would drop trailing
# empty values).
readconfig() {
	set -- $QVARS MAKEOBJDIRPREFIX_RAW MAKEOBJDIR_RAW .
	while IFS= read -r rc_l; do
		[ $# -gt 0 ] || die "unexpected configuration output: $rc_l"
		if [ "$1" = . ]; then
			[ "$rc_l" = . ] ||
			    die "unexpected configuration output: $rc_l"
		else
			eval "cf_$1=\$rc_l"
		fi
		shift
	done <<EOF
$cfg
EOF
	[ $# -eq 0 ] || die "incomplete configuration output"
	[ "$cf_GATE_ROOT" = "$GATE_ROOT" ] ||
	    die "nbmake evaluates another gate ($cf_GATE_ROOT)"
	[ "$(echo $cf_PUBLIC_VARS)" = "$(echo $PUBLIC_VARS)" ] ||
	    die "the public configuration variables of build.sh differ" \
	    "from PUBLIC_VARS of usr/src/share/mk/sunos.own.mk"
}
hostvals() {
	printf '%s\n%s\n%s\n%s' "$cf_HOST_CC" "$cf_HOST_CFLAGS" \
	    "$cf_HOST_LDFLAGS" "$cf_HOST_SH"
}
cksum_of() {
	[ -f "$1" ] && cksum < "$1"
}

msg "gate $GATE_ROOT, configuration $MAKECONF"

# Stage 0: an nbmake at the preliminary TOOLDIR, else one bootstrapped
# into the private temporary directory.
if isset TOOLDIR; then
	tooldir0=$(ovval TOOLDIR)
elif [ -n "$objroot0" ]; then
	tooldir0=$objroot0/tooldir
else
	tooldir0=$GATE_ROOT.obj/tooldir
fi
qmake=$tooldir0/bin/nbmake
if [ ! -f "$qmake" ] || [ ! -x "$qmake" ]; then
	msg "nbmake: none in $tooldir0 (stage 0: bootstrap into the" \
	    "temporary directory $TMPD)"
	bootstrap "$TMPD/tools" "$TMPD/obj" "$host0"
	qmake=$TMPD/tools/bin/nbmake
fi
cfg=$(query "$qmake") || usage "the configuration is invalid (above)"
readconfig
isset MAKEVERBOSE || verbose=$cf_MAKEVERBOSE

# Variables of the environment are not configuration: say which are
# ignored.
for n in $PUBLIC_VARS MAKECONF MAKEFLAGS MFLAGS MAKELEVEL \
    MAKESYSPATH SOURCE_DATE_EPOCH GATE_ROOT; do
	case "
$env_names
" in
	*"
$n
"*)	say "note: $n in the environment is ignored" ;;
	esac
done

# --- availability of the operations -------------------------------------------

# bsdcomp DIR: DIR is described with BSD make (its Makefile includes the
# shared makefiles); the other directories are legacy dmake areas.
bsdcomp() {
	[ -f "$1/Makefile" ] &&
	    grep -Eq '^\.include[[:space:]]*<sunos\.(obj|own)\.mk>' \
	    "$1/Makefile"
}
# The host tools built with BSD make, besides the bmake bootstrap.
bsdtools() {
	for d in "$USRSRC"/tools/*/; do
		d=${d%/}
		! bsdcomp "$d" || printf '%s\n' "${d##*/}"
	done
}
unavailable() {
	say "$*"
	return 3
}
# targetunavail DIR: why DIR cannot build target code (TARGET_UNAVAILABLE
# of usr/src/share/mk/sunos.target.mk), empty when it can or when DIR
# builds none; evaluated by the stage 0 nbmake, which writes nothing.
targetunavail() {
	(cd "$1" && eval "set -- $ovr" &&
	    run "$qmake" MAKECONF="$MAKECONF" GATE_ROOT="$GATE_ROOT" \
	    _CONFIG_QUERY=yes "$@" -V '${TARGET_UNAVAILABLE:U}' print-objdir)
}
notmigrated() {	# OP DIR
	unavailable "$1=$2: usr/src/$2 is built by the legacy dmake" \
	    "infrastructure and is not migrated to BSD make; nothing was done"
}

# available OP [DIR]: OP can run (0), or is not available (3, with the
# reason).  Every operation is checked before the first runs, so that an
# unavailable one does nothing and reserves no build number.
available() {
	av_op=$1 av_c=${2:-}
	case $av_op in
	tools)
		[ -z "$av_c" ] || [ "$av_c" = bmake ] ||
		    bsdcomp "$USRSRC/tools/$av_c" ||
		    { notmigrated tools "tools/$av_c"; return 3; } ;;
	clean|cleandir)
		if [ "$av_c" = tools/bmake ]; then
			unavailable "$av_op=$av_c: the bmake bootstrap" \
			    "removes nothing; it has no $av_op operation"
			return 3
		elif [ -n "$av_c" ] && ! bsdcomp "$USRSRC/$av_c"; then
			notmigrated "$av_op" "$av_c"
			return 3
		fi ;;
	build|install|test|analyze)
		case $av_c in
		tools|tools/*)
			unavailable "$av_op=$av_c: the host tools are built" \
			    "by the tools operation (tools=DIR, relative to" \
			    "usr/src/tools)"
			return 3 ;;
		esac
		if [ -n "$av_c" ] && ! bsdcomp "$USRSRC/$av_c"; then
			notmigrated "$av_op" "$av_c"
			return 3
		fi
		case $av_op/$av_c in
		build/?*|install/?*)
			if ! av_u=$(targetunavail "$USRSRC/$av_c"); then
				say "$av_op=$av_c: usr/src/$av_c/Makefile" \
				    "cannot be evaluated (above)"
				return 2
			elif [ -n "$av_u" ]; then
				unavailable "$av_op=$av_c: target" \
				    "construction is not available: $av_u;" \
				    "nothing was done"
				return 3
			fi ;;
		build/)
			unavailable "build: target construction is not" \
			    "available: no target area of OS/NET is" \
			    "migrated to BSD make, and the target toolchain" \
			    "and sysroot do not exist yet; nothing was built"
			return 3 ;;
		install/)
			unavailable "install: installation into DESTDIR" \
			    "($cf_DESTDIR) is not available: no target area" \
			    "is migrated to BSD make; nothing was installed"
			return 3 ;;
		test/*)
			unavailable "test: no component built with BSD" \
			    "make has a test target yet (the LLVM host" \
			    "toolchain is qualified by" \
			    "usr/src/tools/llvm/tests); nothing was run"
			return 3 ;;
		analyze/*)
			unavailable "analyze: the Clang Static Analyzer is" \
			    "installed ($cf_TOOLDIR/bin/clang --analyze), but" \
			    "no target component built with BSD make exists" \
			    "to analyze; nothing was run"
			return 3 ;;
		esac ;;
	publish)
		if [ -e "$cf_PKGARCHIVE" ] && [ ! -d "$cf_PKGARCHIVE" ]; then
			say "publish: PKGARCHIVE=$cf_PKGARCHIVE is not a" \
			    "directory"
			return 1
		fi
		unavailable "publish: publication to the IPS repository" \
		    "$cf_PKGARCHIVE (publisher $cf_PKGPUBLISHER) is not" \
		    "available: the OS/NET packaging (usr/src/pkg) is not" \
		    "migrated to BSD make and no target is built; nothing" \
		    "was published"
		return 3 ;;
	esac
	return 0
}
for a in $ops; do
	case $a in
	*=*)	available "${a%%=*}" "${a#*=}" ;;
	*)	available "$a" ;;
	esac
	st=$?
	if [ "$st" -ne 0 ]; then
		say "$a: not run (status $st); no operation was run"
		exit "$st"
	fi
done

# --- the source revision and the release policy -----------------------------

gitc() {
	run git -C "$GATE_ROOT" --no-optional-locks -c gc.auto=0 \
	    -c maintenance.auto=false -c core.quotepath=off "$@"
}
top=$(gitc rev-parse --show-toplevel 2>/dev/null) ||
    die "$GATE_ROOT is not a Git work tree: the source identity cannot" \
    "be established"
top=$(cd -- "$top" && pwd -P)
[ "$top" = "$GATE_ROOT" ] ||
    die "the Git work tree is $top, not the gate $GATE_ROOT"
SOURCE_REVISION=$(gitc rev-parse --verify 'HEAD^{commit}') ||
    die "the Git work tree has no HEAD commit"
SOURCE_DATE_EPOCH=$(gitc show -s --format=%ct HEAD) ||
    die "cannot read the commit time of HEAD"

# worktree_clean: the index and the work tree equal HEAD and no file is
# untracked (ignored files excepted); mk.conf is no exception.
worktree_clean() {
	wc_s=$(gitc status --porcelain -z --untracked-files=normal) ||
	    die "cannot read the state of the work tree (git status)"
	[ -z "$wc_s" ] && gitc diff --cached --quiet HEAD --
}
release_policy() {
	[ "$cf_MKRELEASE" = yes ] || return 0
	worktree_clean ||
	    die "a release (MKRELEASE=yes) is built from a completely clean" \
	    "work tree at a commit (no staged, modified, deleted or" \
	    "untracked file, mk.conf included); the work tree is not clean" \
	    "(git status)"
}
# Before anything is created at a configured location.
release_policy

OBJROOT=$cf__GATE_OBJDIR_
BUILDINFO=$OBJROOT/buildinfo
# One object directory holds the objects of one target.
if [ -f "$BUILDINFO" ]; then
	old=$(sed -n 's/^MACHINE=//p; s/^MACHINE_ARCH=//p' "$BUILDINFO" |
	    tr '\n' ' ')
	[ "$old" = "$cf_MACHINE $cf_MACHINE_ARCH " ] ||
	    usage "the object directory $OBJROOT holds a build for" \
	    "MACHINE/MACHINE_ARCH $old: use another -M or -O for" \
	    "$cf_MACHINE $cf_MACHINE_ARCH"
fi

# --- the configured bootstrap -------------------------------------------------

# The configured bootstrap; the configuration is then evaluated again by
# the configured nbmake and must not change.
nb=$cf_TOOLDIR/bin/nbmake
before=$(cksum_of "$nb")
bootstrap "$cf_TOOLDIR" "$cf___objdir" "$(hostvals)"
if [ "$nb" != "$qmake" ] || [ "$before" != "$(cksum_of "$nb")" ]; then
	cfg0=$cfg
	cfg=$(query "$nb") || usage "the configuration is invalid (above)"
	[ "$cfg" = "$cfg0" ] ||
	    die "the configuration evaluated by $nb differs from the one" \
	    "evaluated by $qmake (stage 0)"
	readconfig
fi
NBMAKE=$nb

# The make command line of every build (completed below with the source
# identity).
base="MAKECONF=$(shquote "$MAKECONF") GATE_ROOT=$(shquote "$GATE_ROOT")"
base="$base MAKEOBJDIRPREFIX=$(shquote "$cf_MAKEOBJDIRPREFIX_RAW")"
base="$base MAKEOBJDIR=$(shquote "$cf_MAKEOBJDIR_RAW")"

# --- the host utilities of the build ----------------------------------------

# The source identity (below) reads link targets with readlink(1) and
# passes the paths with xargs(1), both built from usr/src/cmd for the build
# host (usr/src/tools/readlink, usr/src/tools/xargs) and installed into
# TOOLDIR: the utilities of the build host are never used (their options
# and output differ, and illumos has none named readlink).  They are host
# tools, built or found up to date by every invocation before the
# identity is established and before a build number is taken; they do
# not consume the build identity.  The POSIX bootstrap of nbmake does not
# use them.
for c in readlink xargs; do
	(eval "set -- $ovr $base" && cd "$USRSRC/tools/$c" &&
	    run "$NBMAKE" "$@" obj > /dev/null &&
	    run "$NBMAKE" -j "$cf_MAKE_JOBS" "$@" all install) ||
	    die "the host tool $c (usr/src/tools/$c) cannot be built (above)"
done
READLINK=$cf_TOOLDIR/bin/readlink
XARGS=$cf_TOOLDIR/bin/xargs

# --- the source identity ----------------------------------------------------

# The modified source state, written to FILE: one record per path that
# git status reports (tracked changes, staged or not, and deletions; a
# rename is a deletion and an addition; untracked files that are not
# ignored), in the order of git status.  A record is "TYPE MODE OBJECT
# PATH" ended by a NUL byte, PATH exactly as Git stores it (any byte but
# NUL):
#   file 100644|100755 BLOB PATH   a regular file, BLOB its content
#   link 120000 BLOB PATH          a symbolic link, BLOB its exact target
#   deleted - - PATH               a path of HEAD missing from the tree
# BLOB is the Git object name the content would have (git hash-object,
# which writes no object).  Any other type of entry (a directory, such as
# a submodule or a nested repository) is an error.  Git itself lists no
# FIFO, socket or device (it cannot store them): they are not part of
# the source.
# The paths come from git status --porcelain -z, a NUL-separated list of
# "XY PATH" records (with --no-renames, one path each), which reaches the
# per-path script through the xargs -0 of TOOLDIR (above), so that no
# name is parsed: the script drops the three bytes "XY ".  git status
# compares contents and, with --no-optional-locks, never writes the
# index (git diff HEAD refreshes it).  A link target is read with the
# readlink -n of TOOLDIR, which prints it exactly, without a newline,
# into a temporary file, so that a failure of readlink is not hidden by
# the status of git (a pipeline has the status of its last command).  The
# script receives the path of readlink and of that file as its first two
# arguments.
idscript='
rl=$1 t=$2
shift 2
for r do
	p=${r#???}
	if [ -h "./$p" ]; then
		"$rl" -n "./$p" > "$t" || exit 1
		o=$(git --no-optional-locks -c gc.auto=0 \
		    -c maintenance.auto=false hash-object --stdin < "$t") ||
		    exit 1
		printf "link 120000 %s %s\000" "$o" "$p"
	elif [ -f "./$p" ]; then
		m=100644
		[ ! -x "./$p" ] || m=100755
		o=$(git --no-optional-locks -c gc.auto=0 \
		    -c maintenance.auto=false hash-object --no-filters \
		    -- "$p") || exit 1
		printf "file %s %s %s\000" "$m" "$o" "$p"
	elif [ -e "./$p" ]; then
		printf "build.sh: unsupported entry type (not a file or a" >&2
		printf " symbolic link) in the work tree: %s\n" "$p" >&2
		exit 1
	else
		printf "deleted - - %s\000" "$p"
	fi
done'
source_identity() {	# FILE
	gitc status --porcelain -z --no-renames --untracked-files=all \
	    --ignore-submodules=none > "$TMPD/paths" ||
	    die "cannot list the modified files of the work tree"
	(cd "$GATE_ROOT" && run "$XARGS" -0 sh -c "$idscript" sh "$READLINK" \
	    "$TMPD/link" < "$TMPD/paths" > "$1") ||
	    die "cannot record the modified source state (above)"
	if [ -s "$1" ]; then
		SOURCE_TREE_STATE=modified
		SOURCE_TREE_DIGEST=$(gitc hash-object --stdin < "$1") ||
		    die "cannot digest the source state"
	else
		SOURCE_TREE_STATE=clean
		SOURCE_TREE_DIGEST=
	fi
}

# --- the build identity -----------------------------------------------------

# The maintained form of the numbered assignment of mk.conf: exactly one
# line that assigns VERSION, "VERSION=", blanks, build-NUM, blanks.
VERSION_ASSIGN='^[[:blank:]]*VERSION[[:blank:]]*[!?:+]\{0,1\}='
VERSION_FORM='^VERSION=[[:blank:]]*build-\([1-9][0-9]\{0,8\}\)[[:blank:]]*$'
# allocate: number the development build: the effective VERSION,
# build-NUM, becomes BUILD_VERSION, and the VERSION line of mk.conf is
# rewritten to build-NUM+1 (a temporary file with the mode of mk.conf,
# then a rename).  Nothing else of mk.conf changes.
allocate() {
	[ ! -h "$MAKECONF" ] ||
	    die "$MAKECONF is a symbolic link: build.sh updates VERSION" \
	    "only in a regular mk.conf"
	al_n=$(grep -c "$VERSION_ASSIGN" "$MAKECONF")
	[ "$al_n" -eq 1 ] ||
	    die "mk.conf has $al_n assignments of VERSION: build numbering" \
	    "needs exactly one, of the form \"VERSION= build-NUM\""
	al_num=$(sed -n "s/$VERSION_FORM/\\1/p" "$MAKECONF")
	[ -n "$al_num" ] ||
	    die "the assignment of VERSION in mk.conf is not of the" \
	    "maintained form \"VERSION= build-NUM\" (NUM from 1 to" \
	    "999999999, no other text on the line): build.sh cannot number" \
	    "the build"
	[ "build-$al_num" = "$cf_VERSION" ] ||
	    die "the effective VERSION ($cf_VERSION) is not the value of" \
	    "the maintained assignment in mk.conf (build-$al_num)"
	al_next=$((al_num + 1))
	[ "${#al_next}" -le 9 ] ||
	    die "build-$al_num is the last development build number"
	al_e="s/build-$al_num\\([[:blank:]]*\\)\$/build-$al_next\\1/"
	wrote_tmp=yes
	cp -p "$MAKECONF" "$MKCONF_TMP" &&
	    sed "/$VERSION_FORM/$al_e" "$MAKECONF" > "$MKCONF_TMP" &&
	    mv -f "$MKCONF_TMP" "$MAKECONF" ||
	    die "cannot update $MAKECONF; it was not changed"
	wrote_tmp=no
	BUILD_VERSION=build-$al_num
	NEXT_VERSION=build-$al_next
}

# The digest of mk.conf as this invocation evaluated it, the source
# identity and, for a development build, the number.
MAKECONF_DIGEST=$(gitc hash-object --no-filters -- "$MAKECONF") ||
    die "cannot digest $MAKECONF"
source_identity "$TMPD/changes"
BUILD_KIND=none BUILD_VERSION= NEXT_VERSION=
if [ "$sysbuild" = yes ] && [ "$cf_MKRELEASE" = yes ]; then
	BUILD_KIND=release
	BUILD_VERSION=$cf_VERSION
elif [ "$sysbuild" = yes ]; then
	BUILD_KIND=development
	allocate
fi

# --- build metadata ---------------------------------------------------------

mkdir -p "$OBJROOT" || die "cannot create $OBJROOT"

# update FILE: FILE gets the standard input, replaced only when it
# changes and never left partial.
update() {
	cat > "$1.tmp" || return 1
	if cmp -s "$1.tmp" "$1"; then
		rm -f "$1.tmp"
	else
		mv -f "$1.tmp" "$1"
	fi
}
# The metadata of this invocation.  VERSION is the identity of the
# system build (empty without a build operation); MAKECONF_DIGEST is the
# Git object name of mk.conf as this invocation evaluated it, before the
# number was advanced.
metadata() {
	cat <<EOF
OS_NAME=Andromeda
KERNEL_NAME=SunOS
BUILD_KIND=$BUILD_KIND
VERSION=$BUILD_VERSION
NEXT_VERSION=$NEXT_VERSION
MKRELEASE=$cf_MKRELEASE
MACHINE=$cf_MACHINE
MACHINE_ARCH=$cf_MACHINE_ARCH
TARGET_TRIPLE=$cf_TARGET_TRIPLE
TARGET_DATA_MODEL=$cf_TARGET_DATA_MODEL
MKDIAGNOSTIC=$cf_MKDIAGNOSTIC
MKDEBUG=$cf_MKDEBUG
MKSMBPRINTING=$cf_MKSMBPRINTING
MKTESTS=$cf_MKTESTS
PKGPUBLISHER=$cf_PKGPUBLISHER
MAKECONF_DIGEST=$MAKECONF_DIGEST
SOURCE_REVISION=$SOURCE_REVISION
SOURCE_TREE_STATE=$SOURCE_TREE_STATE
SOURCE_TREE_DIGEST=$SOURCE_TREE_DIGEST
SOURCE_DATE_EPOCH=$SOURCE_DATE_EPOCH
EOF
}
metadata | update "$BUILDINFO" || die "cannot write $BUILDINFO"
update "$BUILDINFO.changes" < "$TMPD/changes" ||
    die "cannot write $BUILDINFO.changes"

# A system build keeps its own record, OBJROOT/builds/VERSION, which
# the artifacts it builds name (install reads it).
BUILDREC=
if [ -n "$BUILD_VERSION" ]; then
	BUILDREC=$OBJROOT/builds/$BUILD_VERSION
	mkdir -p "$BUILDREC" &&
	    metadata | update "$BUILDREC/buildinfo" &&
	    update "$BUILDREC/buildinfo.changes" < "$TMPD/changes" ||
	    die "cannot record the build in $BUILDREC"
fi

if [ -n "$BUILD_VERSION" ]; then
	nx=
	[ -z "$NEXT_VERSION" ] || nx="; mk.conf now has $NEXT_VERSION"
	msg "Andromeda $BUILD_VERSION ($BUILD_KIND build$nx) for" \
	    "$cf_MACHINE $cf_MACHINE_ARCH on $cf_HOST_OSTYPE"
else
	msg "Andromeda (no system build: not numbered) for $cf_MACHINE" \
	    "$cf_MACHINE_ARCH on $cf_HOST_OSTYPE"
fi
dg=
[ -z "$SOURCE_TREE_DIGEST" ] || dg=" (digest $SOURCE_TREE_DIGEST)"
msg "source $SOURCE_REVISION, $SOURCE_TREE_STATE$dg," \
    "SOURCE_DATE_EPOCH=$SOURCE_DATE_EPOCH"
msg "objects $OBJROOT, tools $cf_TOOLDIR, jobs $cf_MAKE_JOBS," \
    "verbosity $cf_MAKEVERBOSE"

# The make command line of every build: base (above) and the source
# identity.
for n in SOURCE_REVISION SOURCE_TREE_STATE SOURCE_TREE_DIGEST \
    SOURCE_DATE_EPOCH; do
	eval "base=\"\$base $n=\$(shquote \"\$$n\")\""
done
# The identity a make receives: that of this invocation, or, for the
# installation of earlier artifacts, theirs (op_install).
run_version=$BUILD_VERSION
run_buildinfo=${BUILDREC:+$BUILDREC/buildinfo}
run_buildinfo=${run_buildinfo:-$BUILDINFO}

# nbm DIR ARG...: nbmake ARG... in DIR with the configuration.
nbm() {
	nbm_d=$1
	shift
	nbm_id="BUILDINFO=$(shquote "$run_buildinfo")"
	[ -z "$run_version" ] ||
	    nbm_id="$nbm_id VERSION=$(shquote "$run_version")"
	eval "set -- $ovr $base $nbm_id \"\$@\""
	(cd "$nbm_d" && run "$NBMAKE" -j "$cf_MAKE_JOBS" "$@")
}

# --- operations -------------------------------------------------------------

op_tools() {
	if [ -n "$1" ]; then
		set -- "$1"
	else
		set -- bmake readlink xargs \
		    $(bsdtools | grep -v -x -e readlink -e xargs)
	fi
	for c in "$@"; do
		if [ "$c" = bmake ]; then
			bootstrap "$cf_TOOLDIR" "$cf___objdir" "$(hostvals)"
		else
			msg "tools=$c: obj, all, install"
			nbm "$USRSRC/tools/$c" obj &&
			    nbm "$USRSRC/tools/$c" all install || return 1
		fi
	done
}

# objdir_of DIR: the configured object directory of DIR.
objdir_of() {
	nbm "$1" -V '${__objdir}' print-objdir
}

# The identity of the artifacts in an object directory: the file
# .build-identity, with VERSION, BUILDINFO (the record of that build) and
# STATUS (incomplete while the build runs, complete after it).
identity() {	# OBJDIR VERSION BUILDINFO STATUS
	printf 'VERSION=%s\nBUILDINFO=%s\nSTATUS=%s\n' "$2" "$3" "$4" |
	    update "$1/.build-identity"
}
op_build() {	# DIR
	msg "build=$1: obj, all ($BUILD_VERSION)"
	nbm "$USRSRC/$1" obj || return 1
	bd_o=$(objdir_of "$USRSRC/$1") || return 1
	identity "$bd_o" "$BUILD_VERSION" "$run_buildinfo" incomplete ||
	    { say "build=$1: cannot record the build identity in $bd_o"; \
	    return 1; }
	nbm "$USRSRC/$1" all || return 1
	identity "$bd_o" "$BUILD_VERSION" "$run_buildinfo" complete
}
op_install() {	# DIR
	in_o=$(objdir_of "$USRSRC/$1") || return 1
	in_f=$in_o/.build-identity
	if [ ! -f "$in_f" ]; then
		say "install=$1: the object directory $in_o records no" \
		    "build identity: build it first (build=$1); nothing was" \
		    "installed"
		return 1
	fi
	in_v=$(sed -n 's/^VERSION=//p' "$in_f")
	in_b=$(sed -n 's/^BUILDINFO=//p' "$in_f")
	in_s=$(sed -n 's/^STATUS=//p' "$in_f")
	if [ "$in_s" != complete ]; then
		say "install=$1: the build $in_v of $in_o did not complete;" \
		    "nothing was installed"
		return 1
	fi
	if [ ! -f "$in_b" ] ||
	    [ "$(sed -n 's/^VERSION=//p' "$in_b")" != "$in_v" ]; then
		say "install=$1: the record $in_b of build $in_v is" \
		    "missing or names another build; the identity of the" \
		    "artifacts cannot be established; nothing was installed"
		return 1
	fi
	msg "install=$1: artifacts of $in_v into $cf_DESTDIR"
	in_sv=$run_version in_sb=$run_buildinfo
	run_version=$in_v run_buildinfo=$in_b
	nbm "$USRSRC/$1" install
	in_st=$?
	run_version=$in_sv run_buildinfo=$in_sb
	return "$in_st"
}

op_clean() {	# OP [DIR]
	cl_op=$1
	if [ -n "${2:-}" ]; then
		set -- "$2"
	else
		set -- $(bsdtools | sed 's,^,tools/,')
	fi
	for c in "$@"; do
		o=$(objdir_of "$USRSRC/$c") || return 1
		if [ ! -d "$o" ]; then
			msg "$cl_op=$c: no object directory $o: nothing to do"
			continue
		fi
		msg "$cl_op=$c: $o"
		nbm "$USRSRC/$c" "$cl_op" || return 1
	done
}

status=0
for a in $ops; do
	case $a in
	*=*)	op=${a%%=*} comp=${a#*=} ;;
	*)	op=$a comp= ;;
	esac
	msg "$a: started $(now)"
	case $op in
	tools)		op_tools "$comp" ;;
	build)		op_build "$comp" ;;
	install)	op_install "$comp" ;;
	clean|cleandir)	op_clean "$op" "$comp" ;;
	*)		available "$op" "$comp" ;;
	esac
	status=$?
	if [ "$status" -ne 0 ]; then
		say "$a: failed (status $status) $(now); the remaining" \
		    "operations were not run"
		exit "$status"
	fi
	msg "$a: finished $(now)"
done
exit 0
