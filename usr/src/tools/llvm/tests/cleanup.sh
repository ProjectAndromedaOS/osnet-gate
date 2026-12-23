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
# Andromeda LLVM host bootstrap: cleanup checks shared by the test suites
# (sourced; POSIX sh).  The calling suite defines check ID NAME COMMAND...
#
# clean removes the product directories (obj, lib, tblgen) as a
# whole and the listed files (CLEANFILES: programs, links, TableGen
# outputs).  A directory that no longer exists is therefore clean; any
# other find error is a failure and is never discarded.
#
# products OBJDIR DESCRIPTION
#	Every build product, one path per line: the files and links below
#	OBJDIR/obj, lib, tblgen and bin, and the TableGen outputs
#	that exist (R records of DESCRIPTION, the output of
#	tests/describe.mk).  Fails on a find error.
# cleaned OBJDIR STATUS PRODUCTS
#	The clean exit STATUS is 0, the PRODUCTS list is not empty, no
#	listed path exists (as a file or a link), the product directories
#	that still exist hold no file or link, and the configuration
#	records (config/vars, config/build) are kept.
# fails_on COMMAND...
#	Succeeds when COMMAND fails.
# clean_controls ID LABEL WHAT OBJDIR PRODUCTS PLANT LOG
#	Negative controls of cleaned, run on a cleaned OBJDIR: a failed
#	clean, an empty product list, a product (PLANT, a path relative to
#	OBJDIR, at most one directory below it) left behind, an unreadable
#	product directory (its find error is written to LOG); then the
#	planted entries are removed (rm -f, rmdir) and OBJDIR must be clean
#	again.  Test identities are ID-nc-*; LABEL is inserted after
#	"negative control" in the names; WHAT names the object directory.
#

products() {
	cl_r=0
	for cl_d in obj lib tblgen bin; do
		[ -d "$1/$cl_d" ] || continue
		find "$1/$cl_d" ! -type d || cl_r=1
	done
	awk '$1 == "R" && NF == 4 { print $3 }' "$2" | while read -r cl_f; do
		if [ -e "$cl_f" ] || [ -h "$cl_f" ]; then echo "$cl_f"; fi
	done
	return $cl_r
}

cleaned() {
	[ "$2" -eq 0 ] && [ -s "$3" ] || return 1
	while read -r cl_f; do
		if [ -e "$cl_f" ] || [ -h "$cl_f" ]; then return 1; fi
	done < "$3"
	for cl_d in obj lib tblgen; do
		[ -e "$1/$cl_d" ] || continue
		cl_rest=$(find "$1/$cl_d" ! -type d) && [ -z "$cl_rest" ] ||
		    return 1
	done
	test -f "$1/config/vars" -a -f "$1/config/build"
}

fails_on() { if "$@"; then return 1; else return 0; fi; }

clean_controls() {
	cc_id=$1 cc_l=$2 cc_w=$3 cc_o=$4 cc_p=$5 cc_f=$6 cc_log=$7
	check "$cc_id-nc-failed-clean" \
	    "negative control$cc_l: a failed clean is reported" \
	    fails_on cleaned "$cc_o" 2 "$cc_p"
	: > "$cc_p.empty"
	check "$cc_id-nc-empty-list" \
	    "negative control$cc_l: an empty product list is reported" \
	    fails_on cleaned "$cc_o" 0 "$cc_p.empty"
	cc_d=$(dirname "${cc_o:?}/${cc_f:?}")
	cc_new=0
	[ -d "$cc_d" ] || { mkdir "$cc_d" && cc_new=1; }
	: > "${cc_o:?}/${cc_f:?}"
	check "$cc_id-nc-product-left" \
	    "negative control$cc_l: a product left by clean is reported" \
	    fails_on cleaned "$cc_o" 0 "$cc_p"
	rm -f "${cc_o:?}/${cc_f:?}"
	[ $cc_new -eq 0 ] || rmdir "$cc_d"
	cc_u=$cc_o/obj
	cc_unew=0
	[ -d "$cc_u" ] || { mkdir "$cc_u" && cc_unew=1; }
	mkdir "$cc_u/unreadable" && chmod 000 "$cc_u/unreadable"
	cleaned "$cc_o" 0 "$cc_p" 2> "$cc_log"
	cc_r=$?
	chmod 755 "$cc_u/unreadable" && rmdir "$cc_u/unreadable"
	[ $cc_unew -eq 0 ] || rmdir "$cc_u"
	cc_n="an unreadable product directory is reported"
	check "$cc_id-nc-unreadable" "negative control$cc_l: $cc_n" \
	    test $cc_r -ne 0 -a -s "$cc_log" -a ! -e "$cc_u/unreadable"
	check "$cc_id-nc-restored" "negative controls leave the $cc_w clean" \
	    cleaned "$cc_o" 0 "$cc_p"
}
