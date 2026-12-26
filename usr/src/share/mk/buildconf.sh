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
# Build configuration of build.sh.
#
# Sourced by build.sh, which provides GATE_ROOT (the physical path of the
# gate), MKCONF (the configuration file), start_pwd (the directory that
# relative option paths are relative to) and the diagnostic functions say,
# die (exit status 1) and usage (exit status 2).  option records an
# option; configure then sets cf_NAME to the value of each public
# variable NAME and src_NAME to its origin: default, FILE:LINE or the
# option.
#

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

# readconf FILE: set cf_NAME and src_NAME from the assignments of FILE.  A
# line is blank, a comment or NAME=value; the value is taken literally.  A
# NAME whose origin is no longer default is already assigned.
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
		eval "rc_p=\$src_$rc_k"
		[ "$rc_p" = default ] ||
		    usage "$rc_w: $rc_k is already assigned at line ${rc_p##*:}"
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
		eval "cf_$rc_k=\$rc_v src_$rc_k=\$rc_w"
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

# configure: set cf_NAME and src_NAME from the defaults, mk.conf and the
# options, in this order, and validate the result.
configure() {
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
	[ "$src_DESTDIR" != default ] ||
	    cf_DESTDIR=$cf_MAKEOBJDIR/destdir.$cf_MACHINE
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
		    usage "$src_CCACHE_DIR: CCACHE_DIR=$cf_CCACHE_DIR:" \
		    "neither it nor its parent directory exists"
	fi
	for a in TOOLDIR DESTDIR PKGARCHIVE; do
		eval "pa=\$cf_$a"
		if within "$pa" "$cf_MAKEOBJDIR/usr" ||
		    [ "$pa" = "$cf_MAKEOBJDIR" ] ||
		    within "$cf_MAKEOBJDIR" "$pa"; then
			usage "$a=$pa overlaps the object directories" \
			    "($cf_MAKEOBJDIR)"
		fi
		for b in TOOLDIR DESTDIR PKGARCHIVE; do
			[ "$a" != "$b" ] || continue
			eval "pb=\$cf_$b"
			! within "$pa" "$pb" ||
			    usage "$a=$pa and $b=$pb must be distinct and" \
			    "not nested"
		done
	done
}
