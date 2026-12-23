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
# Andromeda LLVM host build: build-system tests (the BSD make rules of
# usr/src/tools/llvm) and the maintained-file policy.
#
# Usage, with the TOOLDIR and MAKECONF of the build in the environment:
#   sh usr/src/tools/llvm/tests/run-tests.sh [-j N] [-r REFOBJDIR] [-p] WORKDIR
#
# WORKDIR must be new or empty, in a safe location (lib.sh workdir).  The
# tests copy the LLVM tree, these tools, usr/src/tools/mk,
# usr/src/share/mk and the gate's mk.conf to WORKDIR/copy, laid out as a
# gate (WORKDIR/copy/mk.conf, WORKDIR/copy/usr/src), set up the
# object directory WORKDIR/obj-b from the copy (nbmake obj and config,
# with the configuration of MAKECONF and without a compiler launcher),
# build the bootstrap target there (the TableGen generators and every
# table: the compilation of this suite, twice: first, and after the
# configuration change) and run every modification, recovery,
# interruption, configuration and cleanup test against that copy and
# object directory.  Every build runs with TOOLDIR/bin/nbmake and the
# copy's shared makefiles (-m WORKDIR/copy/share/mk).  The maintained
# trees are only read; the suite compares checksums of every file in them
# before and after.  REFOBJDIR, an object directory of the maintained tree
# (the primary build), is only read: its generated files must equal those
# of WORKDIR/obj-b.
# The bmake bootstrap (usr/src/tools/bmake) is qualified on its own, not
# here; the build's refusal of another make and its handling of the
# object directory and configuration variables are checks of the build
# description, not of this suite.
#
# The maintained-file policy checks (copyright and licence lines, patches,
# the derived descriptions, no Python in the build, 80 columns) are in
# tests/policy.sh; they read only the maintained trees.  With -p only
# they run (no copy, no build), so that a correction of one of them does
# not repeat the build checks.
#
# Each test prints PASS, FAIL or NOT_RUN; the exit status is the number of
# failures, and LOG/results lists "ID STATUS".  WORKDIR is left in place
# for inspection.
#

set -u
LC_ALL=C
export LC_ALL

JOBS=8
REF=
PART=all
usage() {
	echo "usage: $0 [-j N] [-r REFOBJDIR] [-p] WORKDIR" >&2
	exit 2
}
while [ $# -gt 0 ]; do
	case $1 in
	-j) JOBS=$2; shift 2 ;;
	-r) REF=$2; shift 2 ;;
	-p) PART=policy; shift ;;
	-*) usage ;;
	*) break ;;
	esac
done
[ $# -eq 1 ] || usage
WORK=$1

TESTS=$(cd "$(dirname "$0")" && pwd -P)
TOOLS=$(cd "$TESTS/.." && pwd -P)
USRSRC=$(cd "$TOOLS/../.." && pwd -P)
SRC=$USRSRC/contrib/llvm
BMSRC=$USRSRC/contrib/bmake
BMTOOLS=$USRSRC/tools/bmake
TOOLSMK=$USRSRC/tools/mk
. "$TESTS/lib.sh"
. "$TESTS/cleanup.sh"
contract
# WORKDIR is validated, and created only after every precondition holds.
WORK=$(workdir "$WORK" "$REF") || exit 2
mkdir -p "$WORK" || exit 2
LOG=$WORK/log
mkdir -p "$LOG"
# -p: only the maintained-file policy checks (tests/policy.sh), which
# need no copy and no build.
if [ "$PART" = policy ]; then
	. "$TESTS/policy.sh"
	summary
	exit $?
fi

snapshot "$SRC" "$WORK/src-before"
snapshot "$TOOLS" "$WORK/tools-before"
snapshot "$TOOLSMK" "$WORK/toolsmk-before"
snapshot "$BMSRC" "$WORK/bmsrc-before"
snapshot "$BMTOOLS" "$WORK/bmtools-before"

# -- the copy and its object directory ------------------------------------
C=$WORK/copy/usr/src
mkdir -p "$C/contrib" "$C/tools" "$C/share"
cp -Rp "$SRC" "$C/contrib/llvm" && cp -Rp "$TOOLS" "$C/tools/llvm" &&
    cp -Rp "$TOOLSMK" "$C/tools/mk" &&
    cp -Rp "$USRSRC/share/mk" "$C/share/mk" &&
    cp -p "$MAKECONF" "$WORK/copy/mk.conf"
check "rt-isolated-copy-of-the-llvm-tree-and-tools" \
    "isolated copy of the LLVM tree, tools and shared makefiles" \
    test $? -eq 0
CS=$C/contrib/llvm
CT=$C/tools/llvm
B=$WORK/obj-b
# The copy's tools and shared makefiles; no launcher (an empty
# HOST_LAUNCHER on the command line overrides MAKECONF).
NBM_TOOLS=$CT
NBM_MAKECONF=$WORK/copy/mk.conf
NBM_FLAGS="-m $C/share/mk HOST_LAUNCHER= ${NBM_FLAGS:-}"
nbm "$B" obj > "$LOG/obj-b.log" 2>&1 && mk "$B" config-b.log config
r=$?
check "rt-configure-succeeds-out-of-tree" \
    "obj and config succeed out of tree, without a launcher" \
    test $r -eq 0 -a -f "$B/config/vars" -a -f "$B/config/build" \
    -a -f "$B/gen/include/llvm/Config/llvm-config.h" \
    -a -z "$(nbm "$B" -V '${HOST_LAUNCHER}')" \
    -a "$(nbm "$B" -V '${LLVM_SRC}')" = "$CS"

# The Clang configuration and the other non-TableGen generated files.
CG=$B/gen/tools/clang
missing=$(for f in "$CG/include/clang/Config/config.h" \
    "$CG/include/clang/Basic/Version.inc" "$CG/lib/Basic/VCSVersion.inc" \
    "$CG/tools/driver/clang-driver.cpp" \
    "$B/gen/include/llvm/Support/VCSRevision.h" \
    "$B/gen/include/llvm/Support/Extension.def" \
    "$B/gen/include/llvm/Transforms/IPO/InstrumentorVariables.inc"; do
	[ -s "$f" ] || echo "$f"
done)
check "rt-configure-writes-the-clang-and-llvm-support" \
    "config writes the Clang and LLVM support files" none "$missing"
grep -qx '#define CLANG_ENABLE_STATIC_ANALYZER 1' \
    "$CG/include/clang/Config/config.h" &&
    grep -q '^#define CLANG_VERSION_MAJOR [0-9]' \
    "$CG/include/clang/Basic/Version.inc"
check "rt-clang-configuration-static-analyzer-on" \
    "Clang configuration: static analyzer on, version from LLVM" \
    test $? -eq 0
# configure_file(@ONLY): only @NAME@ references are replaced.
grep -q 'int clang_main(' "$CG/tools/driver/clang-driver.cpp" &&
    ! grep -q '@' "$CG/tools/driver/clang-driver.cpp"
check "rt-driver-main-generated-from-the-llvm-driver" \
    "driver main() generated from the LLVM driver template" test $? -eq 0
# InstrumentorVariables.inc: the template with the helper header embedded
# verbatim, rebuilt here with the shell alone.
IPO=$CS/llvm/include/llvm/Transforms/IPO
tl=$(wc -l < "$IPO/InstrumentorVariables.inc.in")
{
	head -n $((tl - 1)) "$IPO/InstrumentorVariables.inc.in"
	printf '    R"('
	cat "$IPO/InstrumentorRuntimeHelper.h"
	printf ')";\n'
} > "$WORK/instrumentor.inc"
check "rt-instrumentor-runtime-helper-embedded" \
    "instrumentor runtime helper embedded verbatim" cmp -s \
    "$WORK/instrumentor.inc" \
    "$B/gen/include/llvm/Transforms/IPO/InstrumentorVariables.inc"

mark
mk "$B" config-b2.log config
r=$?
check "rt-reconfigure-with-the-same-values-changes-no" \
    "config again with the same values: no action, no file written" \
    test $r -eq 0 -a -z "$(newer "$B")" \
    -a -z "$(actions "$LOG/config-b2.log")"

# -- the description ------------------------------------------------------
describe "$B" "$WORK/desc" 2> "$LOG/describe.log"
check "rt-description-is-read" \
    "bmake reads the rules and the component descriptions" \
    test $? -eq 0 -a -n "$(awk '$1 == "C"' "$WORK/desc")"
dupobj=$(awk '$1 == "O" && NF == 3 { print $3 }' "$WORK/desc" | sort |
    uniq -d)
check "rt-each-object-built-once" "each object is built by one rule" \
    none "$dupobj"
# Negative control: a second component with a source of LLVMDemangle.
D=$CT/components/LLVMDemangle.mk
cp -p "$D" "$WORK/saved-demangle"
printf '%s\n' 'COMPONENTS.bootstrap+=	dupx' 'KIND.dupx=	library' \
    'DIR.dupx=	llvm/lib/Demangle' 'SRCS.dupx=	Demangle.cpp' \
    >> "$D"
dry "$B" dup.log bootstrap
r=$?
cp -p "$WORK/saved-demangle" "$D"
check "rt-rules-refuse-a-duplicate-object" \
    "the rules refuse a source listed for two components" \
    test $r -ne 0 -a -n "$(grep 'objects built twice: .*Demangle\.o' \
    "$LOG/dup.log")"
# clang/CMakeLists.txt include_directories(BEFORE binary source): the
# source include directory comes first, as in the reference build.
inc="-I$CS/clang/include -I$B/gen/tools/clang/include "
nbm "$B" -V '${CPPFLAGS_ALL.clangSupport}' > "$WORK/clangsupport-flags"
grep -qF -- "$inc" "$WORK/clangsupport-flags"
check "rt-clang-project-include-directories-in-cmake" \
    "Clang project include directories in CMake order" test $? -eq 0

# -- the bootstrap build --------------------------------------------------
mk "$B" build-b.log bootstrap
r=$?
check "rt-full-parallel-bootstrap-build" \
    "clean parallel bootstrap build (-j $JOBS), no launcher" test $r -eq 0
check "rt-no-launcher-in-the-commands" \
    "the commands run the compiler directly" \
    test -z "$(grep -e ccache -e '^/usr/bin/env ' "$LOG/build-b.log")"
for t in llvm-min-tblgen llvm-tblgen clang-tblgen; do
	check "rt-runs-on-host-$t" "$t runs on the host" sh -c \
	    "'$B/bin/$t' --version > '$LOG/$t-version.log' 2>&1"
done
missing=$(awk '$1 == "R" && NF == 4 { print $3 }' "$WORK/desc" |
    while read -r f; do [ -f "$f" ] || echo "$f"; done)
check "rt-every-tablegen-output-exists" "every TableGen output exists" \
    none "$missing"
oc() {		# DESCRIPTION LOG: ordercheck of the bootstrap closure
	awk -v ROOTS="llvm-min-tblgen llvm-tblgen clang-tblgen" \
	    -f "$TESTS/ordercheck.awk" "$1" > "$LOG/$2" 2>&1
}
ocsum() {	# LOG WORD: the count after WORD in the last summary line
	awk -v w="$2" '{ for (i = 1; i < NF; i++) if ($i == w) v = $(i + 1) }
	    END { sub(/,$/, "", v); print (v == "" ? "none" : v) }' "$LOG/$1"
}
oc "$WORK/desc" ordercheck.log
r=$?
check "rt-bootstrap-closure-dependency-files-present" \
    "bootstrap closure: dependency files present, tables ordered" \
    test $r -eq 0 -a "$(ocsum ordercheck.log closure)" -gt 0 \
    -a "$(ocsum ordercheck.log references)" -gt 0
# Negative controls: the check fails on a genuine defect.
awk '$1 != "T"' "$WORK/desc" > "$WORK/desc-unordered"
oc "$WORK/desc-unordered" ordercheck-unordered.log
r=$?
check "rt-negative-control-unordered-tables-are" \
    "negative control: unordered tables are reported" \
    test $r -eq 1 -a "$(ocsum ordercheck-unordered.log unordered)" -gt 0
dep=$(find "$B/obj" -name '*.o.d' | sort | sed -n 1p)
r=9
if [ -n "$dep" ] && mv "$dep" "$dep.hidden"; then
	oc "$WORK/desc" ordercheck-missing.log
	r=$?
	mv "$dep.hidden" "$dep" || r=9
fi
check "rt-negative-control-a-missing-dependency-file" \
    "negative control: a missing dependency file is reported" \
    test $r -eq 1 -a "$(ocsum ordercheck-missing.log files)" -eq 1 \
    -a -f "$dep" -a ! -e "$dep.hidden"
nexcl=$(ocsum ordercheck.log excluded)
nobj=$(find "$B/obj" -name '*.o' | wc -l | tr -d ' ')
check "rt-objects-outside-the-bootstrap-closure-are" \
    "objects outside the bootstrap closure are not built" \
    test "$nexcl" -gt 0 -a "$nobj" -eq "$(ocsum ordercheck.log closure)"
if [ -n "$REF" ]; then
	(cd "$B/gen" && find . -type f -exec cksum {} + | sort -k 3) \
	    > "$WORK/gen-b"
	(cd "$B/gen" && find . -type f | sort) | (cd "$REF/gen" &&
	    while read -r f; do cksum "$f"; done | sort -k 3) \
	    > "$WORK/gen-ref" 2> "$LOG/gen-ref.log"
	check "rt-generated-files-independent-of-the-object" \
	    "generated files identical in the reference object directory" \
	    cmp -s "$WORK/gen-b" "$WORK/gen-ref"
else
	result NOT_RUN "rt-generated-files-independent-of-the-object" \
	    "generated files identical in the reference (no -r)"
fi

mark
mk "$B" noop.log bootstrap
r=$?
check "rt-no-change-rebuild-does-nothing" \
    "no-change rebuild does nothing (no action, no file written)" \
    test $r -eq 0 -a -z "$(newer "$B")" -a -z "$(actions "$LOG/noop.log")"
dry "$B" noop-dry.log bootstrap
check "rt-no-change-dry-run-is-empty" "no-change dry run lists no action" \
    test $? -eq 0 -a -z "$(actions "$LOG/noop-dry.log")"

# -- the launcher ---------------------------------------------------------
# The launcher is not part of any record: adding or removing it rebuilds
# nothing (real runs).
mark
mk "$B" launcher-on-noop.log HOST_LAUNCHER=/usr/bin/env bootstrap
check "rt-a-new-launcher-invalidates-nothing" \
    "a new launcher invalidates nothing" \
    test $? -eq 0 -a -z "$(actions "$LOG/launcher-on-noop.log")" \
    -a -z "$(newer "$B")"
touch "$CS/llvm/lib/Demangle/Demangle.cpp"
mk "$B" launcher-on.log HOST_LAUNCHER=/usr/bin/env bootstrap
r=$?
check "rt-the-launcher-runs-the-compiler" \
    "the launcher runs the compiler, unchanged arguments" \
    test $r -eq 0 -a -n "$(grep '^/usr/bin/env c++ .*Demangle\.cpp' \
    "$LOG/launcher-on.log")"
mark
mk "$B" launcher-off.log bootstrap
check "rt-removing-the-launcher-invalidates-nothing" \
    "removing the launcher invalidates nothing" \
    test $? -eq 0 -a -z "$(actions "$LOG/launcher-off.log")" \
    -a -z "$(newer "$B")"

# -- modifications ---------------------------------------------------------
GENVT=$B/gen/include/llvm/CodeGen/GenVT.inc
VTSTAMP=$B/tblgen/include/llvm/CodeGen/GenVT.inc.stamp

# The incremental helpers of lib.sh (stamps_of, ...) read A.
A=$B
mark
VT=$CS/llvm/include/llvm/CodeGen/ValueTypes.td
st=$(stamps_of "$VT")
nst=$(echo "$st" | wc -l | tr -d ' ')
touch "$VT"
mk "$B" td-touch.log bootstrap
r=$?
check "rt-touched-td-table-rerun-unchanged-output" \
    "touched .td: its $nst rules rerun, unchanged outputs kept" \
    test $r -eq 0 -a "$(actions "$LOG/td-touch.log")" = "$st" \
    -a -n "$(echo "$st" | grep -x "$VTSTAMP")" \
    -a -z "$(newer "$B/gen")" -a -z "$(newer "$B/obj" -name '*.o')"
mark
mk "$B" td-touch2.log bootstrap
check "rt-touched-td-second-run-does-nothing" \
    "touched .td: second run does nothing" \
    test -z "$(newer "$B")" -a -z "$(actions "$LOG/td-touch2.log")"

mark
echo 'def AndromedaTestGroup : DiagGroup<"andromeda-test">;' \
    >> "$CS/clang/include/clang/Basic/DiagnosticGroups.td"
mk "$B" td-change.log bootstrap
r=$?
DG=$B/gen/tools/clang/include/clang/Basic/DiagnosticGroups.inc
check "rt-changed-td-output-regenerated-with-the-new" \
    "changed .td: output regenerated with the new content" \
    test $r -eq 0 -a -n "$(newer "$B" -path "$DG")" \
    -a -z "$(newer "$B/obj" -name '*.o')"
check "rt-changed-td-new-record-present" "changed .td: new record present" \
    grep -q andromeda-test "$DG"

mark
touch "$CS/llvm/lib/Support/StringRef.cpp"
mk "$B" source-touch.log bootstrap
r=$?
check "rt-changed-source-only-its-object-is-recompiled" \
    "changed source: only its object is recompiled" \
    test $r -eq 0 -a "$(newer "$B/obj" -name '*.o')" = \
    "$B/obj/llvm/lib/Support/StringRef.o" \
    -a -z "$(newer "$B" -path "$GENVT")"
check "rt-changed-source-actions" \
    "changed source: the actions are exactly the dependent products" \
    expect_actions "$LOG/source-touch.log" "$WORK/desc" \
    "$B/obj/llvm/lib/Support/StringRef.o"

mark
want=$(users "$B" "$CS/llvm/include/llvm/TableGen/Record.h")
touch "$CS/llvm/include/llvm/TableGen/Record.h"
mk "$B" header-touch.log bootstrap
r=$?
check "rt-changed-header-includers-recompiled-others" \
    "changed header: its includers recompiled, others not" \
    test $r -eq 0 -a -n "$want" \
    -a "$(newer "$B/obj" -name '*.o')" = "$want"
# shellcheck disable=SC2086
check "rt-changed-header-actions" \
    "changed header: the actions are exactly the dependent products" \
    expect_actions "$LOG/header-touch.log" "$WORK/desc" $want

mark
echo '// andromeda generator test' \
    >> "$CS/llvm/utils/TableGen/Basic/VTEmitter.cpp"
mk "$B" generator-change.log bootstrap
r=$?
check "rt-changed-generator-relinked-and-its-tables" \
    "changed generator: relinked and its tables rerun" \
    test $r -eq 0 -a -n "$(newer "$B/bin" -name llvm-min-tblgen)" \
    -a -n "$(newer "$B" -path "$VTSTAMP")"
check "rt-changed-generator-identical-tables-do-not" \
    "changed generator: identical tables do not rebuild consumers" \
    test -z "$(newer "$B" -path "$GENVT")" \
    -a -z "$(newer "$B/obj/llvm/lib/CodeGenTypes" -name '*.o')"

# -- recovery of removed outputs -------------------------------------------
cksum < "$GENVT" > "$WORK/genvt-before"
want=$(users "$B" "$GENVT")
mark
rm -f "$GENVT"
mk "$B" generated-removed.log bootstrap
r=$?
cksum < "$GENVT" > "$WORK/genvt-after" 2>/dev/null
check "rt-removed-generated-header-regenerated" \
    "removed generated header: its rule rerun once" \
    test $r -eq 0 -a -f "$GENVT" -a -n "$(newer "$B" -path "$GENVT")" \
    -a "$(grep -c -- '-gen-vt ' "$LOG/generated-removed.log")" -eq 1
check "rt-removed-generated-header-consumers" \
    "removed generated header: its consumers recompiled" \
    test -n "$want" -a "$(newer "$B/obj" -name '*.o')" = "$want"
check "rt-removed-generated-header-same-content" \
    "removed generated header: same content" \
    cmp -s "$WORK/genvt-before" "$WORK/genvt-after"

# Every output of one multi-output rule removed at once: one generator run.
RI=$B/gen/lib/Target/X86/X86GenRegisterInfo
RIO="$RI.inc ${RI}Enums.inc ${RI}Header.inc ${RI}MCDesc.inc ${RI}TargetDesc.inc"
# shellcheck disable=SC2086
cksum $RIO > "$WORK/ri-before"
# shellcheck disable=SC2086
rm -f $RIO
mk "$B" multi-output-removed.log bootstrap
r=$?
runs=$(grep -c -- '-gen-register-info .*/X86/X86\.td ' \
    "$LOG/multi-output-removed.log")
# shellcheck disable=SC2086
cksum $RIO > "$WORK/ri-after" 2>/dev/null
check "rt-removed-multi-output-set-generator-run-once" \
    "removed multi-output set: generator run once ($runs)" \
    test $r -eq 0 -a "$runs" -eq 1
check "rt-removed-multi-output-set-every-output" \
    "removed multi-output set: every output restored identically" \
    cmp -s "$WORK/ri-before" "$WORK/ri-after"
# One output of the set removed: the rule runs once, the others are kept.
rm -f "${RI}Enums.inc"
mark
mk "$B" one-output-removed.log bootstrap
r=$?
check "rt-removed-one-output-of-a-set" \
    "removed output of a set: rule rerun once, the others keep their time" \
    test $r -eq 0 -a -f "${RI}Enums.inc" -a "$(newer "$B/gen")" = \
    "${RI}Enums.inc" -a "$(grep -c -- '-gen-register-info .*/X86/X86\.td ' \
    "$LOG/one-output-removed.log")" -eq 1

# -- interruption and resumption --------------------------------------------
# The LLVMSupport objects are removed and rebuilt; the build is
# interrupted (SIGTERM: a background job of a non-interactive shell
# ignores SIGINT) once some of them exist again.
SUP=$B/obj/llvm/lib/Support
find "$SUP" -name '*.o' | sort > "$WORK/support-objects"
nsup=$(wc -l < "$WORK/support-objects" | tr -d ' ')
find "$SUP" -name '*.o' -exec rm -f {} +
echo "+ MAKEOBJDIR=$B nbmake -j $JOBS bootstrap (interrupted)" \
    > "$LOG/interrupted.log"
# The make itself is the background job (exec), so it gets the signal.
# shellcheck disable=SC2086
(cd "$NBM_TOOLS" && unset MAKEOBJDIRPREFIX MAKEOBJDIR &&
    exec "$TOOLDIR/bin/nbmake" MAKECONF="$NBM_MAKECONF" TOOLDIR="$TOOLDIR" \
    MAKEOBJDIRPREFIX= MAKEOBJDIR="$B" $NBM_FLAGS -j "$JOBS" \
    bootstrap) >> "$LOG/interrupted.log" 2>&1 &
pid=$!
i=0
while [ $i -lt 600 ]; do
	k=$(find "$SUP" -name '*.o' | wc -l | tr -d ' ')
	[ "$k" -ge 10 ] && break
	sleep 1
	i=$((i + 1))
done
kill -TERM $pid 2>/dev/null
wait $pid
r=$?
find "$SUP" -name '*.o' | sort > "$WORK/support-kept"
nkept=$(wc -l < "$WORK/support-kept" | tr -d ' ')
check "rt-interrupted-build-stops" \
    "interrupted build stops with a failure ($nkept of $nsup objects kept)" \
    test $r -ne 0 -a "$nkept" -gt 0 -a "$nkept" -lt "$nsup"
# An object is complete when it starts with an object file magic number
# (Mach-O or ELF, 32 or 64 bit, either byte order).
bad=$(while read -r o; do
	h=$(od -An -tx1 -N4 "$o" | tr -d ' \n')
	case $h in
	(cffaedfe|cefaedfe|feedfacf|feedface|7f454c46) ;;
	(*) echo "$o" ;;
	esac
done < "$WORK/support-kept")
check "rt-interrupted-build-leaves-whole-objects" \
    "interrupted build leaves only complete objects" none "$bad"
mk "$B" resumed.log bootstrap
r=$?
again=$(actions "$LOG/resumed.log" | grep -F -x -f "$WORK/support-kept")
check "rt-resumed-build-completes" \
    "resumed build completes and keeps the work already done" \
    test $r -eq 0 -a -z "$again" \
    -a "$(find "$SUP" -name '*.o' | wc -l | tr -d ' ')" = "$nsup"
mark
mk "$B" resumed-noop.log bootstrap
check "rt-resumed-build-no-op" "after the resumed build, nothing to do" \
    test -z "$(newer "$B")" -a -z "$(actions "$LOG/resumed-noop.log")"

# -- configuration ----------------------------------------------------------
# A changed rules file reruns the host checks and the records, which keep
# their content: nothing is rebuilt.
mark
touch "$C/tools/mk/llvm.config.mk"
mk "$B" config-rules-touched.log bootstrap
r=$?
check "rt-changed-configure-stale-configuration" \
    "touched llvm.config.mk: checks and records rerun, nothing rebuilt" \
    test $r -eq 0 -a -n "$(newer "$B/config" -name build.chk)" \
    -a -z "$(newer "$B/obj" -name '*.o')" -a -z "$(newer "$B/gen")" \
    -a -z "$(newer "$B/config" -name build)"

# A changed configuration (an option on the command line, as from
# MAKECONF): HOST_CPPFLAGS enters every flag record (not the build
# record), so the input record changes, the flag records change and every
# object is rebuilt.  A dry run cannot show it (it assumes a record keeps
# its content), so the build runs; the clean below follows.
mark
mk "$B" config-change.log HOST_CPPFLAGS=-DANDROMEDA_TEST_CONFIG=1 bootstrap
r=$?
find "$B/obj" -name '*.o' | sort > "$WORK/all-objects"
actions "$LOG/config-change.log" | grep '\.o$' > "$WORK/config-objects"
total=$(wc -l < "$WORK/all-objects" | tr -d ' ')
check "rt-changed-configuration-every-object-rebuilt" \
    "changed configuration: every object rebuilt ($total)" \
    test $r -eq 0 -a "$total" -gt 0 -a -n "$(grep -- \
    '-DANDROMEDA_TEST_CONFIG=1' "$LOG/config-change.log")" -a \
    -n "$(newer "$B/config/flags" ! -name '*.chk')" -a \
    "$(cksum < "$WORK/all-objects")" = "$(cksum < "$WORK/config-objects")"

# -- clean: see tests/cleanup.sh --------------------------------------------
describe "$B" "$WORK/desc-b"
products "$B" "$WORK/desc-b" > "$WORK/b-products"
pr=$?
mkdir -p "$WORK/unrelated"
echo keep > "$WORK/unrelated/file"
snapshot "$WORK/unrelated" "$WORK/unrelated-before"
snapshot "$TOOLDIR" "$WORK/tooldir-before-clean"
snapshot "$SRC" "$WORK/src-before-clean"
snapshot "$CS" "$WORK/copy-before-clean"
mk "$B" clean.log clean
r=$?
b_cleaned() {	# products listed, each kind among them, all removed
	[ $pr -eq 0 ] &&
	    grep -q '/obj/.*\.o$' "$WORK/b-products" &&
	    grep -q '/lib/lib.*\.a$' "$WORK/b-products" &&
	    grep -q '/tblgen/.*\.stamp$' "$WORK/b-products" &&
	    grep -q '/gen/.*\.inc$' "$WORK/b-products" &&
	    grep -qx "$B/bin/llvm-tblgen" "$WORK/b-products" &&
	    cleaned "$B" $r "$WORK/b-products"
}
check "rt-clean-removes-build-products" "clean removes build products" \
    b_cleaned
check "rt-clean-keeps-the-configuration" "clean keeps the configuration" \
    test -f "$B/config/inputs" -a -f "$B/config/vars" \
    -a -f "$B/config/build" -a -f "$B/gen/include/llvm/Config/llvm-config.h"
snapshot "$WORK/unrelated" "$WORK/unrelated-after"
snapshot "$TOOLDIR" "$WORK/tooldir-after-clean"
check "rt-clean-keeps-unrelated-artifacts" \
    "clean keeps TOOLDIR and unrelated files" \
    sh -c "cmp -s '$WORK/unrelated-before' '$WORK/unrelated-after' &&
    cmp -s '$WORK/tooldir-before-clean' '$WORK/tooldir-after-clean'"
snapshot "$SRC" "$WORK/src-after-clean"
snapshot "$CS" "$WORK/copy-after-clean"
check "rt-clean-trees-kept" "LLVM trees unchanged by the clean" \
    sh -c "cmp -s '$WORK/src-before-clean' '$WORK/src-after-clean' &&
    cmp -s '$WORK/copy-before-clean' '$WORK/copy-after-clean'"
clean_controls rt-clean "" "object directory" "$B" "$WORK/b-products" \
    bin/llvm-tblgen "$LOG/clean-unreadable.log"
mk "$B" clean2.log clean
check "rt-clean-is-repeatable" "clean is repeatable" test $? -eq 0
rm -f "$B/config/vars"
mk "$B" clean-unconfigured.log clean
check "rt-clean-refuses-an-unconfigured-object" \
    "clean refuses an unconfigured object directory" test $? -ne 0
snapshot "$CS" "$WORK/copy-after-clean2"
check "rt-clean-never-touches-the-source-tree" \
    "clean never touches the source tree" \
    cmp -s "$WORK/copy-after-clean" "$WORK/copy-after-clean2"

# -- the maintained trees were only read ------------------------------------
snapshot "$SRC" "$WORK/src-after"
snapshot "$TOOLS" "$WORK/tools-after"
snapshot "$TOOLSMK" "$WORK/toolsmk-after"
snapshot "$BMSRC" "$WORK/bmsrc-after"
snapshot "$BMTOOLS" "$WORK/bmtools-after"
check "rt-maintained-llvm-tree-unchanged" "maintained LLVM tree unchanged" \
    cmp -s "$WORK/src-before" "$WORK/src-after"
check "rt-maintained-tool-sources-unchanged" \
    "maintained tool sources unchanged" \
    sh -c "cmp -s '$WORK/tools-before' '$WORK/tools-after' &&
    cmp -s '$WORK/toolsmk-before' '$WORK/toolsmk-after'"
check "rt-maintained-bmake-trees-unchanged" \
    "maintained bmake source and tools unchanged" \
    sh -c "cmp -s '$WORK/bmsrc-before' '$WORK/bmsrc-after' &&
    cmp -s '$WORK/bmtools-before' '$WORK/bmtools-after'"

. "$TESTS/policy.sh"

summary
