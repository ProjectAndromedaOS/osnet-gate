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
# Andromeda LLVM host build: the maintained-file policy checks of
# run-tests.sh (sourced; POSIX sh): copyright and licence lines, the
# imported bmake files, the downstream LLVM patches and IMPORT records,
# the descriptions that the maintenance scripts derive, no Python, Perl,
# CMake or Autotools in the build, and the 80-column limit.  They read
# only the maintained trees and write only below WORK (LOG), so they need
# neither the copy nor its object directory: run-tests.sh -p runs only
# them.  The calling suite sets TOOLS, TOOLSMK, SRC, BMSRC, BMTOOLS,
# USRSRC, WORK and LOG, and sources lib.sh.
#

# -- maintained-file policy ------------------------------------------------
CP='Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>'
AND=$SRC/andromeda
# Authored files: everything here except checksum lists.
authored() {
	find "$TOOLS" "$TOOLSMK" "$AND" "$BMTOOLS" "$USRSRC/share/mk" -type f \
	    ! -name SHA256SUMS | sort
}
nocp=$(authored | while read -r f; do
	grep -qF "$CP" "$f" || echo "$f"
done)
check "rt-every-authored-file-carries-the-andromeda" \
    "every authored file carries the Andromeda copyright line" none "$nocp"
nolic=$(authored | while read -r f; do
	case $f in
	(*.patch) grep -q '^License: ' "$f" || echo "$f" ;;
	(*) grep -q 'CDDL HEADER START' "$f" || echo "$f" ;;
	esac
done)
check "rt-every-authored-file-states-its-licence" \
    "every authored file states its licence" none "$nolic"
# Imported bmake files carry no Andromeda line (unmodified upstream files).
cpin=$(grep -rlF "$CP" "$BMSRC")
check "rt-imported-bmake-files-unannotated" \
    "imported bmake files carry no Andromeda copyright line" none "$cpin"
# Modified and added upstream files carry the line and the licence of
# the tree (CMake lists have no licence line upstream).
bad=$(awk '$1 == "modified" || $1 == "added" { print $2 }' "$AND/IMPORT" |
    while read -r f; do
	grep -qF "$CP" "$SRC/$f" && case $f in
	(*/CMakeLists.txt) : ;;
	(*) grep -q 'SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception' \
	    "$SRC/$f" ;;
	esac || echo "$f"
done)
check "rt-modified-upstream-files-licence-kept" \
    "modified upstream files: licence kept, copyright added" none "$bad"
sh "$AND/scripts/apply-patches.sh" "$SRC" > "$LOG/apply-patches.log" 2>&1 &&
    ! grep -qv 'already applied$' "$LOG/apply-patches.log"
check "rt-downstream-patches-and-import-records-match" \
    "downstream patches and IMPORT records match the maintained tree" \
    test $? -eq 0
# The generated descriptions are the output of the maintenance scripts for
# the retained tree.  The scripts write into WORKDIR, never into the tree.
CD=$TOOLS/components
if command -v python3 >/dev/null 2>&1; then
	python3 -B "$AND/scripts/tblgen_rules.py" "$SRC" "$WORK/tablegen.mk" \
	    > "$LOG/tblgen-rules.log" 2>&1
	check "rt-tablegen-mk-is-what-tblgen-rules-py-derives" \
	    "components/tablegen.mk is what tblgen_rules.py derives" \
	    cmp -s "$WORK/tablegen.mk" "$CD/tablegen.mk"
	python3 -B "$AND/scripts/components.py" -l "$CD" "$SRC" \
	    "$WORK/components" clang > "$LOG/components.log" 2>&1
	check "rt-compiler-mk-is-what-components-py-derives" \
	    "components/compiler.mk is what components.py derives" \
	    cmp -s "$WORK/components/compiler.mk" "$CD/compiler.mk"
	# shellcheck disable=SC2046
	python3 -B "$AND/scripts/components.py" -l "$CD" -o toolchain \
	    "$SRC" "$WORK/components-toolchain" \
	    $(grep -v -e '^#' -e '^$' "$CD/toolchain.roots") \
	    > "$LOG/components-toolchain.log" 2>&1
	check "rt-toolchain-mk-is-what-components-py-derives" \
	    "components/toolchain.mk is what components.py derives" \
	    cmp -s "$WORK/components-toolchain/toolchain.mk" \
	    "$CD/toolchain.mk"
else
	result NOT_RUN "rt-tablegen-mk-is-what-tblgen-rules-py-derives" \
	    "components/tablegen.mk regeneration (no python3)"
	result NOT_RUN "rt-compiler-mk-is-what-components-py-derives" \
	    "components/compiler.mk regeneration (no python3)"
	result NOT_RUN "rt-toolchain-mk-is-what-components-py-derives" \
	    "components/toolchain.mk regeneration (no python3)"
fi
# No Python, Perl, CMake or Autotools in the build: neither the bmake
# bootstrap nor the shared makefiles nor the rules run them.  A command
# word is searched for, outside comment lines (which name the maintenance
# scripts): the rules read CMake templates as data (config.h.cmake,
# llvm/cmake/...) and run configure-file.awk, which are not invocations.
d='[:space:];&|()`"'
cmd="python[0-9.]*|perl|cmake|ctest|autoconf|autoheader|autoreconf"
cmd="$cmd|automake|aclocal|libtoolize|glibtool|libtool|[^$d]*/configure"
re="(^|[$d])($cmd)([$d]|\$)|[^[:space:]]\\.(py|pl)([$d]|\$)"
py=$(for f in "$TOOLS/Makefile" "$TOOLS"/*.mk "$TOOLS"/*.awk "$TOOLSMK"/* \
    "$BMTOOLS"/Makefile "$BMTOOLS"/*.mk "$USRSRC"/share/mk/*; do
	sed '/^[[:space:]]*#/d' "$f" | grep -Eq "$re" && echo "$f"
done)
# Negative control: the search finds a command.
printf '\tcd x; cmake -S .\n' | grep -Eq "$re" || py="$py (control)"
check "rt-no-python-in-the-build" \
    "the bootstrap, shared makefiles and rules run no Python, Perl, CMake" \
    none "$py"
# Line length: 80 columns (tab stops of 8), except records that cannot
# be divided (checksums, IMPORT/UPSTREAM records, one-word assignments and
# TableGen records of the descriptions, whose variable names are output
# paths, and the upstream text inside patches).
long=$(authored | while read -r f; do
	case $f in
	(*/IMPORT|*/UPSTREAM)
		p='!/^[a-z0-9_]+=|^(modified|added) |^[0-9a-f]+  /' ;;
	(*/components/*.mk) p='!/^[A-Za-z_][^=]*=\t[^ \t]+$|^TG_[A-Z]+\./' ;;
	(*.patch) p='!/^(---|\+\+\+|@@|[-+ ])/' ;;
	(*) p='1' ;;
	esac
	awk -v f="$f" "$p"' { w = 0; n = length($0)
	    for (i = 1; i <= n; i++)
		if (substr($0, i, 1) == "\t") w += 8 - w % 8; else w++
	    if (w > 80) { print f ":" FNR; exit } }' "$f"
done)
check "rt-authored-files-fit-in-80-columns" "authored files fit in 80 columns" \
    none "$long"
