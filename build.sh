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

PUBLIC_VARS='VERSION BUILD MKRELEASE MACHINE
MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE
MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS
HOST_CC HOST_CXX HOST_CPPFLAGS HOST_CFLAGS HOST_CXXFLAGS
HOST_LDFLAGS HOST_LIBS HOST_AR HOST_RANLIB HOST_SH
MAKE_JOBS MAKEVERBOSE MKCCACHE CCACHE_DIR PKGPUBLISHER'
MKCONF_ONLY='VERSION BUILD MKRELEASE'
DIR_VARS='MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE CCACHE_DIR'
EMPTY_VARS='HOST_CPPFLAGS HOST_CFLAGS HOST_CXXFLAGS HOST_LDFLAGS HOST_LIBS
CCACHE_DIR'
nl='
'
blank=" $(printf '\t')"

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
options override it for one invocation, and the environment does not
affect it.  mk.conf assigns each variable at most once as NAME=value;
the value is taken literally and must not contain "$" or "#".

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
current directory; mk.conf requires absolute paths.  Directories must
not be /, lie inside the gate or contain it, and their paths may contain
only letters, digits and _ . / + -.  The object, tool, installation and
package directories must not overlap.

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
MKCONF=$GATE_ROOT/mk.conf
if [ ! -f "$MKCONF" ]; then
	die "the build configuration $MKCONF is missing"
elif [ ! -r "$MKCONF" ]; then
	die "the build configuration $MKCONF is not readable"
fi
USRSRC=$GATE_ROOT/usr/src

inlist() {
	case " $(echo $2) " in
	*" $1 "*) return 0 ;;
	esac
	return 1
}

# abspath WHAT PATH: PATH made absolute and physical up to its longest
# existing prefix; the nonexistent remainder may not contain ., .. or
# empty components.  WHAT identifies PATH in diagnostics.
abspath() {
	ap_n=$1 ap_p=$2
	case $ap_p in
	/*)	;;
	*)	ap_p=$start_pwd/$ap_p ;;
	esac
	while :; do
		case $ap_p in
		*/)	ap_p=${ap_p%/} ;;
		*)	break ;;
		esac
	done
	ap_d=$ap_p ap_rest=
	while [ -n "$ap_d" ] && [ ! -d "$ap_d" ]; do
		if [ -e "$ap_d" ]; then
			usage "$ap_n: $ap_d is not a directory"
		elif [ -h "$ap_d" ]; then
			usage "$ap_n: $ap_d is a symbolic link to a missing" \
			    "directory"
		fi
		ap_rest=/${ap_d##*/}$ap_rest
		ap_d=${ap_d%/*}
	done
	[ -n "$ap_d" ] || ap_d=/
	case $ap_rest/ in
	*/./*|*/../*|*//*)
		usage "$ap_n: the nonexistent part of the path has ., .. or" \
		    "empty components"
		;;
	esac
	ap_d=$(cd -- "$ap_d" && pwd -P) || die "$ap_n: cannot resolve $ap_d"
	[ "$ap_d" != / ] || ap_d=
	ap_p=$ap_d$ap_rest
	case $ap_p in
	*[!A-Za-z0-9_./+-]*)
		usage "$ap_n: $ap_p: the path may contain only letters," \
		    "digits and _ . / + -"
		;;
	esac
	case $ap_p/ in
	/)	usage "$ap_n: the root directory is not allowed" ;;
	"$GATE_ROOT"/*)
		usage "$ap_n: $ap_p lies inside the gate $GATE_ROOT" ;;
	esac
	case $GATE_ROOT/ in
	"$ap_p"/*)
		usage "$ap_n: $ap_p contains the gate $GATE_ROOT" ;;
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

ovnames=
# option NAME VALUE ORIGIN: an option sets NAME to VALUE.
option() {
	inlist "$1" "$PUBLIC_VARS" ||
	    usage "-V $1: not a public configuration variable (see mk.conf)"
	! inlist "$1" "$MKCONF_ONLY" ||
	    usage "-V $1: $1 is set only in mk.conf"
	eval "ov_$1=\$2 ovsrc_$1=\$3"
	ovnames="$ovnames $1"
}

while getopts ':O:T:D:P:m:j:N:V:h' opt; do
	case $opt in
	O)	option MAKEOBJDIR "$OPTARG" -O ;;
	T)	option TOOLDIR "$OPTARG" -T ;;
	D)	option DESTDIR "$OPTARG" -D ;;
	P)	option PKGARCHIVE "$OPTARG" -P ;;
	m)	option MACHINE "$OPTARG" -m ;;
	j)	option MAKE_JOBS "$OPTARG" -j ;;
	N)	option MAKEVERBOSE "$OPTARG" -N ;;
	V)	case $OPTARG in
		[A-Za-z_]*=*)	n=${OPTARG%%=*} v=${OPTARG#*=} ;;
		[A-Za-z_]*)	n=$OPTARG v= ;;
		*)		usage "-V $OPTARG: not var=value" ;;
		esac
		case $n in
		*[!A-Za-z0-9_]*) usage "-V $OPTARG: invalid variable name" ;;
		esac
		case $v in
		*'$'*)	usage "-V $n: the value may not contain \"\$\"" ;;
		*"$nl"*) usage "-V $n: the value contains a newline" ;;
		esac
		option "$n" "$v" -V
		;;
	h)	help
		exit 0 ;;
	:)	usage "option -$OPTARG requires an argument" ;;
	*)	usage "unknown option -$OPTARG" ;;
	esac
done
shift $((OPTIND - 1))
[ $# -gt 0 ] || usage "no operation given"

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

for n in $PUBLIC_VARS MACHINE_ARCH LLVM_HOST_TRIPLE MAKEOBJDIRPREFIX \
    MAKEFLAGS MFLAGS MAKELEVEL MAKESYSPATH GATE_ROOT; do
	case "
$env_names
" in
	*"
$n
"*)	say "note: $n in the environment is ignored" ;;
	esac
done

# readconf FILE: set cf_NAME from the assignments of FILE.  A line is
# blank, a comment or NAME=value; the value is taken literally.
readconf() {
	rc_n=0
	while IFS= read -r rc_l || [ -n "$rc_l" ]; do
		rc_n=$((rc_n + 1))
		rc_w=$1:$rc_n
		case $rc_l in
		*[![:print:]$blank]*)
			usage "$rc_w: the line contains a character other" \
			    "than printable ASCII and tab"
			;;
		esac
		case ${rc_l#"${rc_l%%[!$blank]*}"} in
		''|'#'*) continue ;;
		esac
		case $rc_l in
		[A-Za-z_]*=*) ;;
		*)	usage "$rc_w: not an assignment NAME=value" ;;
		esac
		rc_k=${rc_l%%=*} rc_v=${rc_l#*=}
		case $rc_k in
		*[$blank])
			usage "$rc_w: blank before \"=\"" ;;
		*[!A-Za-z0-9_]*)
			usage "$rc_w: $rc_k=: not an assignment NAME=value" ;;
		esac
		inlist "$rc_k" "$PUBLIC_VARS" ||
		    usage "$rc_w: $rc_k is not a public configuration variable"
		eval "rc_p=\${ln_$rc_k:-}"
		[ -z "$rc_p" ] ||
		    usage "$rc_w: $rc_k is already assigned at line $rc_p"
		rc_v=${rc_v#"${rc_v%%[!$blank]*}"}
		rc_v=${rc_v%"${rc_v##*[!$blank]}"}
		case $rc_v in
		*'$'*|*'#'*)
			usage "$rc_w: $rc_k: the value may not contain" \
			    "\"\$\" or \"#\""
			;;
		*'\')
			usage "$rc_w: $rc_k: the value may not end with" \
			    "\"\\\"" ;;
		esac
		eval "cf_$rc_k=\$rc_v ln_$rc_k=\$rc_n src_$rc_k=\$rc_w"
	done < "$1"
}

# validate NAME: check cf_NAME and make a directory physical.
validate() {
	eval "vd_v=\$cf_$1 vd_s=\$src_$1"
	vd_w="$vd_s: $1=$vd_v"
	case $vd_v in
	*[!$blank]*) ;;
	*)	! inlist "$1" "$EMPTY_VARS" || return 0
		[ "$vd_s" != default ] || usage "$1 is not set in $MKCONF"
		usage "$vd_s: $1 is empty"
		;;
	esac
	if inlist "$1" "$DIR_VARS"; then
		case $vd_v in
		/*)	;;
		*)	case $vd_s in
			-[OTDP]) ;;
			*)	usage "$vd_w: not an absolute path (-O, -T," \
				    "-D and -P accept relative paths)" ;;
			esac ;;
		esac
		vd_v=$(abspath "$vd_w" "$vd_v") || exit 2
		eval "cf_$1=\$vd_v"
		return 0
	fi
	case $1 in
	VERSION)
		case $vd_v in
		[0-9][0-9][0-9][0-9].[0-9]) ;;
		*)	usage "$vd_w: not an operating system version YYYY.N" \
			    "(a four-digit year and a minor version digit)" ;;
		esac ;;
	BUILD|MAKE_JOBS)
		case $vd_v in
		0*|*[!0-9]*)
			usage "$vd_w: not a positive decimal integer without" \
			    "leading zeros" ;;
		esac ;;
	MKRELEASE|MKDIAGNOSTIC|MKDEBUG|MKSMBPRINTING|MKTESTS|MKCCACHE)
		case $vd_v in
		yes|no)	;;
		*)	usage "$vd_w: must be yes or no" ;;
		esac ;;
	MAKEVERBOSE)
		case $vd_v in
		[0-4])	;;
		*)	usage "$vd_w: must be 0, 1, 2, 3 or 4" ;;
		esac ;;
	MACHINE)
		case $vd_v in
		*[!A-Za-z0-9_.+-]*) usage "$vd_w: not a machine name" ;;
		esac ;;
	PKGPUBLISHER)
		case $vd_v in
		[!A-Za-z0-9]*|*[!-A-Za-z0-9.]*)
			usage "$vd_w: not an IPS publisher name (letters," \
			    "digits, \"-\" and \".\", beginning with a letter" \
			    "or digit)" ;;
		esac ;;
	HOST_SH)
		case $vd_v in
		/*)	;;
		*)	usage "$vd_w: not an absolute path" ;;
		esac ;;
	esac
}

# The configuration: the defaults, mk.conf, then the options.
cf_VERSION= cf_BUILD= cf_MKRELEASE=no cf_MACHINE=amd64
cf_MAKEOBJDIR=$GATE_ROOT.obj cf_TOOLDIR= cf_DESTDIR= cf_PKGARCHIVE=
cf_MKDIAGNOSTIC=yes cf_MKDEBUG=yes cf_MKSMBPRINTING=yes cf_MKTESTS=yes
cf_HOST_CC=cc cf_HOST_CXX=c++ cf_HOST_CPPFLAGS= cf_HOST_CFLAGS=
cf_HOST_CXXFLAGS= cf_HOST_LDFLAGS= cf_HOST_LIBS= cf_HOST_AR=ar
cf_HOST_RANLIB=ranlib cf_HOST_SH=/bin/sh cf_MAKE_JOBS=1 cf_MAKEVERBOSE=2
cf_MKCCACHE=no cf_CCACHE_DIR= cf_PKGPUBLISHER=andromeda
for n in $PUBLIC_VARS; do
	eval "src_$n=default"
done
readconf "$MKCONF"
for n in $ovnames; do
	eval "cf_$n=\$ov_$n src_$n=\$ovsrc_$n"
done

validate MACHINE
validate MAKEOBJDIR
[ "$src_TOOLDIR" != default ] || cf_TOOLDIR=$cf_MAKEOBJDIR/tooldir
[ "$src_DESTDIR" != default ] || cf_DESTDIR=$cf_MAKEOBJDIR/destdir.$cf_MACHINE
[ "$src_PKGARCHIVE" != default ] ||
    cf_PKGARCHIVE=$cf_MAKEOBJDIR/packages.$cf_MACHINE
for n in $PUBLIC_VARS; do
	case $n in
	MACHINE|MAKEOBJDIR) ;;
	*)	validate "$n" ;;
	esac
done
if [ "$cf_MKCCACHE" = yes ] && [ -n "$cf_CCACHE_DIR" ] &&
    [ ! -d "$cf_CCACHE_DIR" ]; then
	p=${cf_CCACHE_DIR%/*}
	[ -d "${p:-/}" ] ||
	    usage "$src_CCACHE_DIR: CCACHE_DIR=$cf_CCACHE_DIR: neither it" \
	    "nor its parent directory exists"
fi
for a in TOOLDIR DESTDIR PKGARCHIVE; do
	eval "pa=\$cf_$a"
	if within "$pa" "$cf_MAKEOBJDIR/usr" || [ "$pa" = "$cf_MAKEOBJDIR" ] ||
	    within "$cf_MAKEOBJDIR" "$pa"; then
		usage "$a=$pa overlaps the object directories" \
		    "($cf_MAKEOBJDIR)"
	fi
	for b in TOOLDIR DESTDIR PKGARCHIVE; do
		[ "$a" != "$b" ] || continue
		eval "pb=\$cf_$b"
		! within "$pa" "$pb" ||
		    usage "$a=$pa and $b=$pb must be distinct and not nested"
	done
done
verbose=$cf_MAKEVERBOSE

# run CMD ARG...: CMD with the build environment: PATH, HOME, TMPDIR,
# LC_ALL, TZ and the configuration.  MAKEOBJDIR is given as the
# expression from which make selects the object directory.
run() {
	for rn_v in $PUBLIC_VARS; do
		if [ "$rn_v" = MAKEOBJDIR ]; then
			set -- "MAKEOBJDIR=$(objdirexpr "$cf_MAKEOBJDIR")" "$@"
		else
			eval "set -- \"$rn_v=\$cf_$rn_v\" \"\$@\""
		fi
	done
	env -i PATH="$PATH" HOME="${HOME:-/}" ${TMPDIR:+"TMPDIR=$TMPDIR"} \
	    LC_ALL=C TZ=UTC0 "$@"
}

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
	NBMAKE=$SDK_MAKE
	MAKESYS=$USRSRC/share/mk
else
	POSIX_MAKE=$(command -v make) ||
	    die "make(1) not found in PATH; a cross-build requires it"
	NBMAKE=$cf_TOOLDIR/bin/nbmake
	MAKESYS=
fi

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
notmigrated() {	# OP DIR
	unavailable "$1=$2: usr/src/$2 is not built with BSD make"
}

# available OP [DIR]: 0 if OP can run, 3 if it is not available, 1 or 2
# if it fails a check.  Checked without make, before the bootstrap.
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
		if [ -z "$av_c" ] && [ "$native" = yes ]; then
			unavailable "$av_op: not available in a native build;" \
			    "use $av_op=dir"
			return 3
		elif [ "$av_c" = tools/make ]; then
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
		unavailable "publish: not available: usr/src/pkg is not" \
		    "built with BSD make (PKGARCHIVE=$cf_PKGARCHIVE," \
		    "PKGPUBLISHER=$cf_PKGPUBLISHER)"
		return 3 ;;
	esac
	return 0
}
# buildable OP [DIR]: as available, for what make evaluates: whether
# build=DIR and install=DIR can build target code (TARGET_UNAVAILABLE of
# sunos.target.mk).  Evaluating it writes nothing.
buildable() {
	case $1/${2:-} in
	build/?*|install/?*) ;;
	*)	return 0 ;;
	esac
	if ! bu_u=$(cd "$USRSRC/$2" && run "$NBMAKE" ${MAKESYS:+-m} \
	    ${MAKESYS:+"$MAKESYS"} -V '${TARGET_UNAVAILABLE:U}' print-objdir)
	then
		say "$1=$2: usr/src/$2/Makefile cannot be evaluated (see above)"
		return 2
	elif [ -n "$bu_u" ]; then
		unavailable "$1=$2: target code cannot be built: $bu_u"
		return 3
	fi
}
# checkops FUNC: FUNC accepts every operation, or build.sh exits.
checkops() {
	for a in $ops; do
		case $a in
		*=*)	"$1" "${a%%=*}" "${a#*=}" ;;
		*)	"$1" "$a" ;;
		esac
		st=$?
		if [ "$st" -ne 0 ]; then
			say "$a: rejected (status $st); no operation was run"
			exit "$st"
		fi
	done
}
checkops available

# A signal ends build.sh with status 128 + its number once the running
# command has ended.
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

msg "gate $GATE_ROOT, configuration $MKCONF"

# A cross-build installs TOOLDIR/bin/nbmake, or keeps it when it is
# current.  The POSIX make cannot evaluate the MAKEOBJDIR expression and
# is given the object directory of usr/src/tools/make itself.
if [ "$native" = yes ]; then
	msg "native build: the make of the installed SDK, $SDK_MAKE"
else
	msg "nbmake: bootstrap or reuse $NBMAKE"
	bs_o=$cf_MAKEOBJDIR/usr/src/tools/make
	if [ "$verbose" -ge 2 ]; then
		(cd "$USRSRC/tools/make" &&
		    run env MAKEOBJDIR="$bs_o" "$POSIX_MAKE" install)
	else
		(cd "$USRSRC/tools/make" &&
		    run env MAKEOBJDIR="$bs_o" "$POSIX_MAKE" install \
		    > /dev/null)
	fi || die "nbmake bootstrap failed"
fi

# The attributes that sunos.own.mk derives from the configuration, one
# per line, followed by a line ".", which preserves trailing empty values.
QVARS='BUILD_ID MACHINE_ARCH TARGET_TRIPLE TARGET_DATA_MODEL HOST_OSTYPE
NATIVE_BUILD'
query() {
	set --
	for q_v in $QVARS; do
		set -- "$@" -V "\${$q_v}"
	done
	(cd "$USRSRC/tools/make" && run "$NBMAKE" ${MAKESYS:+-m} \
	    ${MAKESYS:+"$MAKESYS"} -f - "$@" <<'EOF'
.include <sunos.own.mk>
EOF
	) && echo .
}
cfg=$(query) || usage "invalid configuration (see above)"
set -- $QVARS .
while IFS= read -r l; do
	[ $# -gt 0 ] || die "unexpected configuration output: $l"
	if [ "$1" = . ]; then
		[ "$l" = . ] || die "unexpected configuration output: $l"
	else
		eval "cf_$1=\$l"
	fi
	shift
done <<EOF
$cfg
EOF
[ $# -eq 0 ] || die "incomplete configuration output"
[ "$cf_NATIVE_BUILD" = "$native" ] ||
    die "build.sh selects native=$native, but" \
    "usr/src/share/mk/sunos.host.mk sets NATIVE_BUILD=$cf_NATIVE_BUILD"

checkops buildable

OBJROOT=$cf_MAKEOBJDIR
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

# nbm DIR ARG...: make ARG... in DIR.
nbm() {
	nbm_d=$1
	shift
	(cd "$nbm_d" && run "$NBMAKE" ${MAKESYS:+-m} ${MAKESYS:+"$MAKESYS"} \
	    -j "$cf_MAKE_JOBS" BUILDINFO="$run_buildinfo" "$@")
}

op_tools() {
	if [ -n "$1" ]; then
		set -- "$1"
	else
		set -- make $(bsdtools)
	fi
	for c in "$@"; do
		if [ "$c" = make ]; then
			msg "tools=make: $NBMAKE is current"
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
