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
# Build the Andromeda OS/NET consolidation.
#
# Native builds use the installed SDK. Cross-builds bootstrap
# BSD make and build the required host tools.
#
# Build configuration is read from mk.conf.
#

# Captured before this script sets any variable.
env_names=$(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p')
LC_ALL=C
export LC_ALL
progname=build.sh
start_pwd=$(pwd -P) || exit 1

# Must equal PUBLIC_VARS of usr/src/share/mk/sunos.own.mk (checked by
# readconfig).
PUBLIC_VARS='VERSION BUILD MKRELEASE MACHINE
MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE
MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS
HOST_CC HOST_CXX HOST_CPPFLAGS HOST_CFLAGS HOST_CXXFLAGS
HOST_LDFLAGS HOST_LIBS HOST_AR HOST_RANLIB HOST_SH
MAKE_JOBS MAKEVERBOSE MKCCACHE CCACHE_DIR PKGPUBLISHER'
MKCONF_ONLY='VERSION BUILD MKRELEASE'
DIR_VARS='MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE CCACHE_DIR'

# die exits with status 1, usage with status 2.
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
Usage: build.sh [-h] [-O dir] [-T dir] [-D dir] [-P dir]
                [-m machine] [-j jobs] [-N level]
                [-V var=value ...] operation ...

Build the Andromeda OS/NET consolidation.  The build configuration is
mk.conf in the root of the gate, which documents its variables; the
options override it for one invocation.

Options:
  -O dir         Object directory (MAKEOBJDIR).
  -T dir         Host tool directory of a cross-build (TOOLDIR).
  -D dir         Installation root (DESTDIR).
  -P dir         IPS repository for publish (PKGARCHIVE).
  -m machine     Target machine (MACHINE).
  -j jobs        Number of parallel make jobs (MAKE_JOBS).
  -N level       Verbosity (MAKEVERBOSE): 0 quiet, 1 progress, 2 also
                 commands, 3 also silent commands, 4 shell trace.
  -V var=value   Set the mk.conf variable var; "-V var" sets it empty.
                 VERSION, BUILD and MKRELEASE can be set only in mk.conf.
                 The value must not contain "$" or a newline, and a
                 directory must be an absolute path.
  -h             Print this help and exit.

Relative directories given with -O, -T, -D and -P are relative to the
current directory.  Directories must not be / or lie inside the gate,
and their paths may contain only letters, digits and _ . / + -.  The
object, tool, installation and package directories must not overlap.

Operations:
  tools[=dir]     Build and install the host tools, or usr/src/tools/dir.
  build[=dir]     Build the target, or usr/src/dir.
  install[=dir]   Install the target, or usr/src/dir.
  publish         Publish the IPS packages.
  test[=dir]      Run the test suites.
  analyze[=dir]   Run the Clang Static Analyzer.
  clean[=dir]     Remove the build products of usr/src/dir, or of the
                  host tools.
  cleandir[=dir]  Remove the object directories created by the build for
                  usr/src/dir, or for the host tools.

Operations run in the order given; the first failure stops the
sequence.  An operation that is not available is reported before any
operation runs, and build.sh exits with status 3.  install requires a
complete build with the current VERSION, BUILD and MKRELEASE.

On an Andromeda (SunOS) host the build is native and requires the
installed SDK; it builds no host tools.  On other hosts the build is a
cross-build and requires make(1) and a host C compiler.

Exit status:
  0  Success.
  1  An operation or a check failed.
  2  Invalid arguments or configuration.
  3  An operation is not available.
EOF
}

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
	die "$GATE_ROOT: the gate path may contain only letters, digits" \
	    "and _ . / + -"
	;;
esac
for f in build.sh usr/src/share/mk/sys.mk usr/src/share/mk/sunos.own.mk \
    usr/src/share/mk/sunos.obj.mk usr/src/share/mk/sunos.host.mk \
    usr/src/tools/make/Makefile usr/src/tools/mk/bmake.boot.mk \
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

shquote() {
	printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

run() {
	env -i PATH="$PATH" HOME="${HOME:-/}" \
	    ${TMPDIR:+"TMPDIR=$TMPDIR"} LC_ALL=C TZ=UTC0 "$@"
}

inlist() {
	case " $(echo $2) " in
	*" $1 "*) return 0 ;;
	esac
	return 1
}

# abspath NAME PATH: PATH made absolute and physical up to its longest
# existing prefix; the nonexistent remainder may not contain ., .. or
# empty components.  NAME identifies PATH in diagnostics.
abspath() {
	ap_n=$1 ap_p=$2
	case $ap_p in
	'')	usage "$ap_n: empty directory" ;;
	/*)	;;
	*)	ap_p=$start_pwd/$ap_p ;;
	esac
	case $ap_p in
	*[!A-Za-z0-9_./+-]*)
		usage "$ap_n $2: the path may contain only letters, digits" \
		    "and _ . / + -"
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
		    usage "$ap_n $2: not a directory"
		[ ! -h "$ap_d" ] ||
		    usage "$ap_n $2: $ap_d is a symbolic link to a" \
		    "missing directory"
		ap_rest=/${ap_d##*/}$ap_rest
		ap_d=${ap_d%/*}
	done
	[ -n "$ap_d" ] || ap_d=/
	case $ap_rest/ in
	*/./*|*/../*|*//*)
		usage "$ap_n $2: the nonexistent part of the path has ., .." \
		    "or empty components"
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

# objdirexpr DIR: the MAKEOBJDIR expression from which make selects the
# object directory at startup: GATE_ROOT/X maps to DIR/X.
objdirexpr() {
	printf '%s\n' "\${.CURDIR:S,^$GATE_ROOT,$1,}"
}

ovr=		# overrides, as VAR=value words quoted for eval
ovnames=
# override NAME VALUE: ov_NAME holds VALUE; make receives MAKEOBJDIR as
# an objdirexpr expression.
override() {
	inlist "$1" "$PUBLIC_VARS" ||
	    usage "-V $1: not a public configuration variable (see mk.conf)"
	! inlist "$1" "$MKCONF_ONLY" ||
	    usage "-V $1: $1 is set only in mk.conf"
	case $2 in
	*'
'*)	usage "-V $1: the value contains a newline" ;;
	esac
	eval "ov_$1=\$2"
	ov_w=$2
	[ "$1" != MAKEOBJDIR ] || [ -z "$2" ] || ov_w=$(objdirexpr "$2")
	ovr="$ovr $(shquote "$1=$ov_w")"
	ovnames="$ovnames $1"
}
uservalue() {
	case $2 in
	*'$'*)	usage "-V $1: the value may not contain \"\$\"" ;;
	esac
	if inlist "$1" "$DIR_VARS" && [ -n "$2" ]; then
		case $2 in
		/*)	;;
		*)	usage "-V $1=$2: not an absolute path" \
			    "(-O, -T, -D and -P accept relative paths)" ;;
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

objroot0=	# MAKEOBJDIR from the command line
while getopts ':O:T:D:P:m:j:N:V:h' opt; do
	case $opt in
	O)	p=$(abspath -O "$OPTARG") || exit 2
		objroot0=$p
		override MAKEOBJDIR "$p"
		;;
	T)	p=$(abspath -T "$OPTARG") || exit 2
		override TOOLDIR "$p" ;;
	D)	p=$(abspath -D "$OPTARG") || exit 2
		override DESTDIR "$p" ;;
	P)	p=$(abspath -P "$OPTARG") || exit 2
		override PKGARCHIVE "$p" ;;
	m)	uservalue MACHINE "$OPTARG" ;;
	j)	case $OPTARG in
		''|0*|*[!0-9]*) usage "-j $OPTARG: not a positive integer" ;;
		esac
		override MAKE_JOBS "$OPTARG" ;;
	N)	case $OPTARG in
		[0-4])	;;
		*)	usage "-N $OPTARG: the level must be 0, 1, 2, 3 or 4" ;;
		esac
		override MAKEVERBOSE "$OPTARG"
		verbose=$OPTARG ;;
	V)	case $OPTARG in
		[A-Za-z_]*=*)	n=${OPTARG%%=*} v=${OPTARG#*=} ;;
		[A-Za-z_]*)	n=$OPTARG v= ;;
		*)		usage "-V $OPTARG: not var=value" ;;
		esac
		case $n in
		*[!A-Za-z0-9_]*) usage "-V $OPTARG: invalid variable name" ;;
		esac
		uservalue "$n" "$v"
		[ "$n" != MAKEOBJDIR ] || objroot0=$(ovval "$n")
		;;
	h)	help
		exit 0 ;;
	:)	usage "option -$OPTARG requires an argument" ;;
	*)	usage "unknown option -$OPTARG" ;;
	esac
done
shift $((OPTIND - 1))
[ $# -gt 0 ] || usage "no operation given"

# Preliminary checks; sunos.own.mk validates the complete configuration.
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

checkcomp() {
	case $3 in
	''|/*|*//*|*/|./*|../*|*/./*|*/../*|*/.|*/..|.|..)
		usage "$1=$3: the path must be relative to $2, without . or .." \
		    "components"
		;;
	*[!A-Za-z0-9_./+-]*)
		usage "$1=$3: the path may contain only letters, digits and" \
		    "_ . / + -"
		;;
	esac
	[ -d "$2/$3" ] || usage "$1=$3: $2/$3: no such directory"
}
ops=
sysbuild=no	# an operation builds the system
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

# Must agree with NATIVE_BUILD of usr/src/share/mk/sunos.host.mk.
SDK_MAKE=/usr/sdk/bin/make
case $(uname -s) in
SunOS)	native=yes ;;
*)	native=no ;;
esac
# The SDK make reads /usr/sdk/share/mk unless given -m; nbmake has
# usr/src/share/mk built in.
if [ "$native" = yes ]; then
	[ -f "$SDK_MAKE" ] && [ -x "$SDK_MAKE" ] ||
	    die "$SDK_MAKE is missing: a native build requires the" \
	    "installed Andromeda SDK (developer/build/make)"
	MAKESYS=$USRSRC/share/mk
else
	POSIX_MAKE=$(command -v make) ||
	    die "make(1) not found in PATH; a cross-build requires it"
	MAKESYS=
fi

TMPROOT=$(abspath TMPDIR "${TMPDIR:-/tmp}") || exit 2
[ -d "$TMPROOT" ] || usage "TMPDIR=$TMPROOT: no such directory"
TMPD=
cleanup() {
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

# Host values of the stage 0 bootstrap; the defaults are those of
# sunos.own.mk.
hostv() {	# NAME DEFAULT
	if isset "$1"; then ovval "$1"; else printf '%s\n' "$2"; fi
}
host0="$(hostv HOST_CC cc)
$(hostv HOST_CFLAGS '')
$(hostv HOST_LDFLAGS '')
$(hostv HOST_SH /bin/sh)"

# bootstrap TOOLDIR OBJDIR HOSTVALUES: install TOOLDIR/bin/nbmake.
# HOSTVALUES holds HOST_CC, HOST_CFLAGS, HOST_LDFLAGS and HOST_SH, one
# per line.
bootstrap() {
	bs_cc=$(printf '%s\n' "$3" | sed -n 1p)
	bs_cflags=$(printf '%s\n' "$3" | sed -n 2p)
	bs_ldflags=$(printf '%s\n' "$3" | sed -n 3p)
	bs_sh=$(printf '%s\n' "$3" | sed -n 4p)
	msg "nbmake: bootstrap or reuse $1/bin/nbmake" \
	    "(object directory $2)"
	if [ "$verbose" -ge 2 ]; then
		(cd "$USRSRC/tools/make" && run "$POSIX_MAKE" \
		    MAKEOBJDIRPREFIX= MAKEOBJDIR="$2" TOOLDIR="$1" \
		    HOST_CC="$bs_cc" HOST_CFLAGS="$bs_cflags" \
		    HOST_LDFLAGS="$bs_ldflags" HOST_SH="$bs_sh" install)
	else
		(cd "$USRSRC/tools/make" && run "$POSIX_MAKE" \
		    MAKEOBJDIRPREFIX= MAKEOBJDIR="$2" TOOLDIR="$1" \
		    HOST_CC="$bs_cc" HOST_CFLAGS="$bs_cflags" \
		    HOST_LDFLAGS="$bs_ldflags" HOST_SH="$bs_sh" install \
		    > /dev/null)
	fi || die "nbmake bootstrap failed"
}

# query MAKE: the values of QVARS as MAKE evaluates them, one per line,
# followed by a line ".".
QVARS='GATE_ROOT TOOLDIR __objdir _GATE_OBJDIR_ HOST_CC HOST_CFLAGS
HOST_LDFLAGS HOST_SH MAKE_JOBS MAKEVERBOSE PUBLIC_VARS VERSION BUILD
MKRELEASE BUILD_ID MACHINE MACHINE_ARCH TARGET_TRIPLE TARGET_DATA_MODEL
MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS PKGPUBLISHER DESTDIR PKGARCHIVE
MKCCACHE HOST_MACHINE_ARCH HOST_OSTYPE NATIVE_BUILD'
query() {	# MAKE
	q_make=$1
	q_args=
	for q_v in $QVARS; do
		q_args="$q_args -V '\${$q_v}'"
	done
	eval "set -- $ovr $q_args"
	(cd "$USRSRC/tools/make" && run "$q_make" ${MAKESYS:+-m} \
	    ${MAKESYS:+"$MAKESYS"} -f - MAKECONF="$MAKECONF" \
	    GATE_ROOT="$GATE_ROOT" _CONFIG_QUERY=yes "$@" print-objdir \
	    <<'EOF'
.include <sunos.obj.mk>
EOF
	) && echo .
}
# readconfig: set cf_NAME from $cfg.  The final "." preserves trailing
# empty values, which command substitution would remove.
readconfig() {
	set -- $QVARS .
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
	    die "the configuration names the gate $cf_GATE_ROOT, not" \
	    "$GATE_ROOT"
	[ "$(echo $cf_PUBLIC_VARS)" = "$(echo $PUBLIC_VARS)" ] ||
	    die "PUBLIC_VARS of build.sh differs from PUBLIC_VARS of" \
	    "usr/src/share/mk/sunos.own.mk"
	[ "$cf_NATIVE_BUILD" = "$native" ] ||
	    die "build.sh selects native=$native, but" \
	    "usr/src/share/mk/sunos.host.mk sets NATIVE_BUILD=$cf_NATIVE_BUILD"
}
hostvals() {
	printf '%s\n%s\n%s\n%s' "$cf_HOST_CC" "$cf_HOST_CFLAGS" \
	    "$cf_HOST_LDFLAGS" "$cf_HOST_SH"
}
cksum_of() {
	[ -f "$1" ] && cksum < "$1"
}

msg "gate $GATE_ROOT, configuration $MAKECONF"

# Stage 0: the make that first evaluates the configuration.  A
# cross-build uses an existing nbmake or bootstraps a temporary one,
# because mk.conf may set TOOLDIR.
if [ "$native" = yes ]; then
	msg "native build: the make of the installed SDK, $SDK_MAKE"
	qmake=$SDK_MAKE
elif isset TOOLDIR; then
	tooldir0=$(ovval TOOLDIR)
elif [ -n "$objroot0" ]; then
	tooldir0=$objroot0/tooldir
else
	tooldir0=$GATE_ROOT.obj/tooldir
fi
[ "$native" = yes ] || qmake=$tooldir0/bin/nbmake
if [ "$native" = no ] && { [ ! -f "$qmake" ] || [ ! -x "$qmake" ]; }; then
	msg "nbmake: none in $tooldir0; bootstrapping a temporary nbmake" \
	    "in $TMPD"
	bootstrap "$TMPD/tools" "$TMPD/obj" "$host0"
	qmake=$TMPD/tools/bin/nbmake
fi
cfg=$(query "$qmake") || usage "invalid configuration (see above)"
readconfig
isset MAKEVERBOSE || verbose=$cf_MAKEVERBOSE

for n in $PUBLIC_VARS MACHINE_ARCH LLVM_HOST_TRIPLE MAKEOBJDIRPREFIX \
    MAKECONF MAKEFLAGS MFLAGS MAKELEVEL MAKESYSPATH GATE_ROOT; do
	case "
$env_names
" in
	*"
$n
"*)	say "note: $n in the environment is ignored" ;;
	esac
done

# bsdcomp DIR: DIR is built with BSD make: its Makefile includes the
# shared makefiles.
bsdcomp() {
	[ -f "$1/Makefile" ] &&
	    grep -Eq '^\.include[[:space:]]*<sunos\.(obj|own)\.mk>' \
	    "$1/Makefile"
}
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
# of sunos.target.mk), or empty.  Evaluating it writes nothing.
targetunavail() {
	(cd "$1" && eval "set -- $ovr" &&
	    run "$qmake" ${MAKESYS:+-m} ${MAKESYS:+"$MAKESYS"} \
	    MAKECONF="$MAKECONF" GATE_ROOT="$GATE_ROOT" _CONFIG_QUERY=yes \
	    "$@" -V '${TARGET_UNAVAILABLE:U}' print-objdir)
}
notmigrated() {	# OP DIR
	unavailable "$1=$2: usr/src/$2 is not built with BSD make"
}

# available OP [DIR]: 0 if OP can run, 3 if it is not available, 1 or 2
# if it fails a check.  Every operation is checked before the first runs.
available() {
	av_op=$1 av_c=${2:-}
	case $av_op in
	tools)
		if [ "$native" = yes ]; then
			unavailable "$av_op${av_c:+=$av_c}: not available in a" \
			    "native build"
			return 3
		fi
		[ -z "$av_c" ] || [ "$av_c" = make ] ||
		    bsdcomp "$USRSRC/tools/$av_c" ||
		    { notmigrated tools "tools/$av_c"; return 3; } ;;
	clean|cleandir)
		if [ "$av_c" = tools/make ]; then
			unavailable "$av_op=$av_c: not supported by the" \
			    "nbmake bootstrap"
			return 3
		elif [ -n "$av_c" ] && ! bsdcomp "$USRSRC/$av_c"; then
			notmigrated "$av_op" "$av_c"
			return 3
		fi ;;
	build|install|test|analyze)
		case $av_c in
		tools|tools/*)
			unavailable "$av_op=$av_c: host tools are built by the" \
			    "tools operation"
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
				    "cannot be evaluated (see above)"
				return 2
			elif [ -n "$av_u" ]; then
				unavailable "$av_op=$av_c: target code" \
				    "cannot be built: $av_u"
				return 3
			fi ;;
		build/)
			unavailable "build: not available for the entire" \
			    "target; use build=dir"
			return 3 ;;
		install/)
			unavailable "install: installing the entire target" \
			    "into $cf_DESTDIR is not available; use install=dir"
			return 3 ;;
		test/*)
			unavailable "test: not available: no component has" \
			    "a test suite"
			return 3 ;;
		analyze/*)
			av_bin=$cf_TOOLDIR/bin
			[ "$native" = no ] || av_bin=${SDK_MAKE%/*}
			unavailable "analyze: not available: no target" \
			    "component to analyze with $av_bin/clang --analyze"
			return 3 ;;
		esac ;;
	publish)
		if [ -e "$cf_PKGARCHIVE" ] && [ ! -d "$cf_PKGARCHIVE" ]; then
			say "publish: PKGARCHIVE=$cf_PKGARCHIVE is not a" \
			    "directory"
			return 1
		fi
		unavailable "publish: not available: usr/src/pkg is not" \
		    "built with BSD make (PKGARCHIVE=$cf_PKGARCHIVE," \
		    "PKGPUBLISHER=$cf_PKGPUBLISHER)"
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
		say "$a: rejected (status $st); no operation was run"
		exit "$st"
	fi
done

OBJROOT=$cf__GATE_OBJDIR_
BUILDINFO=$OBJROOT/buildinfo
# One object directory holds the objects of one target.
if [ -f "$BUILDINFO" ]; then
	old=$(sed -n 's/^MACHINE=//p; s/^MACHINE_ARCH=//p' "$BUILDINFO" |
	    tr '\n' ' ')
	[ "$old" = "$cf_MACHINE $cf_MACHINE_ARCH " ] ||
	    usage "$OBJROOT holds objects for MACHINE/MACHINE_ARCH" \
	    "$old: use another object directory (-O) for" \
	    "$cf_MACHINE $cf_MACHINE_ARCH"
fi

# A cross-build runs with the nbmake of the configured TOOLDIR, which must
# evaluate the configuration as stage 0 did.
if [ "$native" = yes ]; then
	nb=$qmake
else
	nb=$cf_TOOLDIR/bin/nbmake
	before=$(cksum_of "$nb")
	bootstrap "$cf_TOOLDIR" "$cf___objdir" "$(hostvals)"
	if [ "$nb" != "$qmake" ] || [ "$before" != "$(cksum_of "$nb")" ]
	then
		cfg0=$cfg
		cfg=$(query "$nb") ||
		    usage "invalid configuration (see above)"
		[ "$cfg" = "$cfg0" ] ||
		    die "the configuration evaluated by $nb differs from" \
		    "that evaluated by $qmake"
		readconfig
	fi
fi
NBMAKE=$nb

base="MAKECONF=$(shquote "$MAKECONF") GATE_ROOT=$(shquote "$GATE_ROOT")"
base="$base MAKEOBJDIR=$(shquote "$(objdirexpr "$cf__GATE_OBJDIR_")")"

# Repeated and failed invocations keep the build identifier.
BUILD_KIND=none BUILD_ID=
if [ "$sysbuild" = yes ]; then
	BUILD_KIND=development
	[ "$cf_MKRELEASE" = no ] || BUILD_KIND=release
	BUILD_ID=$cf_BUILD_ID
fi

mkdir -p "$OBJROOT" || die "cannot create $OBJROOT"

# update FILE: replace FILE with the standard input only if it differs;
# FILE is never left partial.
update() {
	cat > "$1.tmp" || return 1
	if cmp -s "$1.tmp" "$1"; then
		rm -f "$1.tmp"
	else
		mv -f "$1.tmp" "$1"
	fi
}
metadata() {
	cat <<EOF
OS_NAME=Andromeda
KERNEL_NAME=SunOS
BUILD_KIND=$BUILD_KIND
VERSION=$cf_VERSION
BUILD=$cf_BUILD
MKRELEASE=$cf_MKRELEASE
BUILD_ID=$cf_BUILD_ID
MACHINE=$cf_MACHINE
MACHINE_ARCH=$cf_MACHINE_ARCH
TARGET_TRIPLE=$cf_TARGET_TRIPLE
TARGET_DATA_MODEL=$cf_TARGET_DATA_MODEL
MKDIAGNOSTIC=$cf_MKDIAGNOSTIC
MKDEBUG=$cf_MKDEBUG
MKSMBPRINTING=$cf_MKSMBPRINTING
MKTESTS=$cf_MKTESTS
PKGPUBLISHER=$cf_PKGPUBLISHER
EOF
}
metadata | update "$BUILDINFO" || die "cannot write $BUILDINFO"

# The record of a system build, named by the identity of its artifacts.
BUILDREC=
if [ -n "$BUILD_ID" ]; then
	BUILDREC=$OBJROOT/builds/$BUILD_ID
	mkdir -p "$BUILDREC" &&
	    metadata | update "$BUILDREC/buildinfo" ||
	    die "cannot record the build in $BUILDREC"
fi

if [ -n "$BUILD_ID" ]; then
	msg "Andromeda $cf_VERSION build $BUILD_ID ($BUILD_KIND build) for" \
	    "$cf_MACHINE $cf_MACHINE_ARCH on $cf_HOST_OSTYPE"
else
	msg "Andromeda $cf_VERSION build $cf_BUILD_ID (no system build) for" \
	    "$cf_MACHINE $cf_MACHINE_ARCH on $cf_HOST_OSTYPE"
fi
if [ "$native" = yes ]; then
	msg "native build with the SDK (${SDK_MAKE%/*}), objects $OBJROOT," \
	    "jobs $cf_MAKE_JOBS, verbosity $cf_MAKEVERBOSE"
else
	msg "cross-build, objects $OBJROOT, tools $cf_TOOLDIR," \
	    "jobs $cf_MAKE_JOBS, verbosity $cf_MAKEVERBOSE"
fi

# BUILDINFO for make; op_install substitutes the record of the artifacts.
run_buildinfo=${BUILDREC:+$BUILDREC/buildinfo}
run_buildinfo=${run_buildinfo:-$BUILDINFO}

# nbm DIR ARG...: make ARG... in DIR with the configuration.
nbm() {
	nbm_d=$1
	shift
	eval "set -- $ovr $base BUILDINFO=$(shquote "$run_buildinfo") \"\$@\""
	(cd "$nbm_d" && run "$NBMAKE" ${MAKESYS:+-m} ${MAKESYS:+"$MAKESYS"} \
	    -j "$cf_MAKE_JOBS" "$@")
}

op_tools() {
	if [ -n "$1" ]; then
		set -- "$1"
	else
		set -- make $(bsdtools)
	fi
	for c in "$@"; do
		if [ "$c" = make ]; then
			bootstrap "$cf_TOOLDIR" "$cf___objdir" "$(hostvals)"
		else
			msg "tools=$c: obj, all, install"
			nbm "$USRSRC/tools/$c" obj &&
			    nbm "$USRSRC/tools/$c" all install || return 1
		fi
	done
}

objdir_of() {
	nbm "$1" -V '${__objdir}' print-objdir
}

# The identity of the artifacts in an object directory.  STATUS is
# incomplete while the build runs.
identity() {	# OBJDIR BUILD_ID BUILDINFO STATUS
	printf 'BUILD_ID=%s\nBUILDINFO=%s\nSTATUS=%s\n' "$2" "$3" "$4" |
	    update "$1/.build-identity"
}
op_build() {	# DIR
	msg "build=$1: obj, all ($BUILD_ID)"
	nbm "$USRSRC/$1" obj || return 1
	bd_o=$(objdir_of "$USRSRC/$1") || return 1
	identity "$bd_o" "$BUILD_ID" "$run_buildinfo" incomplete ||
	    { say "build=$1: cannot record the build identity in $bd_o"; \
	    return 1; }
	nbm "$USRSRC/$1" all || return 1
	identity "$bd_o" "$BUILD_ID" "$run_buildinfo" complete
}
# Only the artifacts of a complete build with the configured build
# identifier, and an intact record of it, are installed.
op_install() {	# DIR
	in_o=$(objdir_of "$USRSRC/$1") || return 1
	in_f=$in_o/.build-identity
	if [ ! -f "$in_f" ]; then
		say "install=$1: $in_o records no build identity (run" \
		    "build=$1 first); nothing was installed"
		return 1
	fi
	in_v=$(sed -n 's/^BUILD_ID=//p' "$in_f")
	in_b=$(sed -n 's/^BUILDINFO=//p' "$in_f")
	in_s=$(sed -n 's/^STATUS=//p' "$in_f")
	if [ "$in_s" != complete ]; then
		say "install=$1: the build $in_v of $in_o is incomplete;" \
		    "nothing was installed"
		return 1
	fi
	if [ "$in_v" != "$cf_BUILD_ID" ]; then
		say "install=$1: the artifacts of $in_o were built as" \
		    "${in_v:-an unidentified build}, not as the configured" \
		    "build $cf_BUILD_ID (run build=$1); nothing was installed"
		return 1
	fi
	if [ ! -f "$in_b" ] ||
	    [ "$(sed -n 's/^BUILD_ID=//p' "$in_b")" != "$in_v" ]; then
		say "install=$1: the record $in_b of build $in_v is" \
		    "missing or names another build; nothing was installed"
		return 1
	fi
	msg "install=$1: artifacts of $in_v into $cf_DESTDIR"
	in_sb=$run_buildinfo
	run_buildinfo=$in_b
	nbm "$USRSRC/$1" install
	in_st=$?
	run_buildinfo=$in_sb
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
			msg "$cl_op=$c: no object directory $o; skipped"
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
