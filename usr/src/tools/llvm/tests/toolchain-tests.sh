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
# Andromeda LLVM host toolchain: inventory, functional and incremental
# tests of the products beyond the compiler (LLD and the LLVM utilities)
# on a built object directory.
#
# Usage, with the configuration that build.sh exports in the environment:
#   sh usr/src/tools/llvm/tests/toolchain-tests.sh [-j N] OBJDIR WORKDIR
#
# OBJDIR is an object directory of the maintained tree (the one
# "nbmake print-objdir" prints) in which "nbmake toolchain" and
# "nbmake install" have completed (the primary build); it is not rebuilt.
# Every build runs with TOOLDIR/bin/nbmake (tests/lib.sh: nbm).
# WORKDIR must be new or empty, in a safe location (lib.sh workdir).  The
# tests check the targets and the product inventory, run
# tests/toolchain-functional.sh on OBJDIR/bin, check what single targets
# would build in a second, empty
# object directory configured like OBJDIR (dry runs only: nothing is
# built there), then the incremental behaviour in OBJDIR as
# compiler-tests.sh does: touched files with dry runs, real builds for
# changed TableGen inputs, removed products and a changed component
# description.  Every maintained file a test changes is put back with its
# content and modification time; the products and the maintained trees
# must end as they started.
#
# Each test prints PASS, FAIL or NOT_RUN with a stable identity (tt-*); the
# exit status is the number of failures.  WORKDIR is left in place.
#

set -u
LC_ALL=C
export LC_ALL

JOBS=8
usage() {
	echo "usage: $0 [-j N] OBJDIR WORKDIR" >&2
	exit 2
}
while [ $# -gt 0 ]; do
	case $1 in
	-j) JOBS=$2; shift 2 ;;
	-*) usage ;;
	*) break ;;
	esac
done
[ $# -eq 2 ] || usage
A=$(cd "$1" && pwd -P) || exit 2
WORK=$2

TESTS=$(cd "$(dirname "$0")" && pwd -P)
TOOLS=$(cd "$TESTS/.." && pwd -P)
USRSRC=$(cd "$TOOLS/../.." && pwd -P)
SRC=$USRSRC/contrib/llvm
TOOLSMK=$USRSRC/tools/mk
. "$TESTS/lib.sh"
contract
# WORKDIR is validated, and created only after every precondition holds.
WORK=$(workdir "$WORK" "$A") || exit 2
configured "$A" ||
    { echo "$A: not a configured object directory" >&2; exit 2; }
mkdir -p "$WORK" || exit 2
LOG=$WORK/log
mkdir -p "$LOG"
trap 'restore_all' EXIT
trap 'restore_all; exit 130' INT TERM

snapshot "$SRC" "$WORK/src-before"
snapshot "$TOOLS" "$WORK/tools-before"
snapshot "$TOOLSMK" "$WORK/toolsmk-before"
MAJOR=$(sed -n 's/^CLANG_VERSION_MAJOR=//p' "$A/config/vars")
# The suite checks a built toolchain; it never builds one.
[ -x "$A/bin/clang-$MAJOR" ] && [ -x "$A/bin/lld" ] || {
	echo "$A: the toolchain is not built (nbmake toolchain)" >&2
	exit 2
}
DESC=$WORK/desc
GOAL=toolchain
describe "$A" "$DESC" 2> "$LOG/describe.log"
check "tt-description" "the build description of OBJDIR is read" \
    test $? -eq 0 -a -n "$(awk '$1 == "C"' "$DESC")"

# -- targets ---------------------------------------------------------------
mark
mk "$A" noop.log toolchain
r=$?
check "tt-noop" "no-change rebuild does nothing (no action, no file written)" \
    test $r -eq 0 -a -z "$(newer "$A")" -a -z "$(actions "$LOG/noop.log")"
cksum "$A"/bin/* "$A"/lib/*.a > "$WORK/first-build"
bad=$(for t in all bootstrap compiler lld utilities toolchain \
    llvm-ar llvm-nm llvm-objdump llvm-objcopy llvm-readobj llvm-size \
    llvm-strings llvm-symbolizer llvm-dwarfdump llvm-cxxfilt llvm-profdata \
    llvm-cov llvm-as llvm-dis llvm-link llc opt llvm-mc; do
	dry "$A" "target-$t.log" "$t" &&
	    [ -z "$(actions "$LOG/target-$t.log")" ] || echo "$t"
done)
check "tt-documented-targets" \
    "the documented targets exist and are up to date" none "$bad"
# Products removed from the import (M01-LLVM-E): no target, no rule.
bad=$(for t in analysis format clang-format clang-tidy \
    clang-apply-replacements clang-tidy-confusable-chars-gen \
    clang-include-cleaner clang-query scan-build scan-view; do
	dry "$A" "excluded-$t.log" "$t" && echo "$t"
done)
check "tt-no-excluded-targets" "no make target for a removed product" \
    none "$bad"
# Files of the source tree are inputs, not rules: once objects exist the
# dependency files add every header they include (retained headers such as
# clang/Analysis/FlowSensitive/DataflowWorklist.h among them).
nbm "$A" -V '${.ALLTARGETS}' | tr ' ' '\n' | grep -v "^$SRC/" \
    > "$WORK/all-targets"
xr=$(cat "$WORK/all-targets" "$A/config/build" "$A/config/vars" | grep -n \
    -e 'clang-tools-extra' -e 'clang-format' -e 'clang-tidy' \
    -e 'scan-build' -e 'scan-view' -e 'HTMLLogger' -e 'Confusables' \
    -e 'libexec' -e 'clangTidy' -e 'clangFormat' \
    -e 'clangTooling[^A-Za-z]' -e 'clangToolingInclusions' \
    -e 'clangToolingRefactoring' -e 'clangTransformer' -e 'clangQuery' \
    -e 'clangIncludeCleaner' -e 'clangApplyReplacements' \
    -e 'clangDynamicASTMatchers' -e 'FlowSensitive' -e 'LineEditor' |
    head -5)
check "tt-no-excluded-rules" "no target or setting names a removed product" \
    none "$xr"

# -- inventory ----------------------------------------------------------------
EXES="lld llvm-ar llvm-nm llvm-objdump llvm-objcopy llvm-readobj llvm-size
llvm-strings llvm-symbolizer llvm-dwarfdump llvm-cxxfilt llvm-profdata
llvm-cov llvm-as llvm-dis llvm-link llc opt llvm-mc"
bad=$(for e in $EXES; do
	[ -f "$A/bin/$e" ] && [ ! -h "$A/bin/$e" ] && [ -x "$A/bin/$e" ] ||
	    echo "$e"
done)
check "tt-executables" "every toolchain executable is built" none "$bad"
LINKS="ld.lld:lld llvm-ranlib:llvm-ar llvm-lib:llvm-ar llvm-dlltool:llvm-ar
llvm-strip:llvm-objcopy llvm-install-name-tool:llvm-objcopy
llvm-bitcode-strip:llvm-objcopy llvm-extract-bundle-entry:llvm-objcopy
llvm-otool:llvm-objdump llvm-readelf:llvm-readobj
llvm-addr2line:llvm-symbolizer"
bad=$(for l in $LINKS; do
	[ "$(readlink "$A/bin/${l%%:*}")" = "${l#*:}" ] || echo "$l"
done)
check "tt-links" "tool links point to their executables" none "$bad"
extra=$(for l in ld64.lld lld-link wasm-ld; do
	[ -e "$A/bin/$l" ] || [ -h "$A/bin/$l" ] && echo "$l"
done)
check "tt-no-other-lld-flavors" "no link for the unavailable LLD flavours" \
    none "$extra"
# Every file of OBJDIR/bin is a product of the description.
awk '$1 == "P" && NF == 3 { print $3 }' "$DESC" | sort > "$WORK/products"
ls "$A/bin" | sed "s|^|$A/bin/|" | sort > "$WORK/bin"
check "tt-bin-holds-the-products-only" \
    "OBJDIR/bin holds the described products only ($(wc -l < \
    "$WORK/bin" | tr -d ' ') files)" cmp -s "$WORK/products" "$WORK/bin"
# Removed products: no executable, archive, generated file or directory.
bad=$(cd "$A" && for f in bin/clang-format bin/clang-tidy \
    bin/clang-apply-replacements bin/clang-tidy-confusable-chars-gen \
    bin/clang-include-cleaner bin/clang-query bin/scan-build bin/scan-view \
    bin/git-clang-format libexec share gen/tools/clang/tools/extra \
    gen/tools/clang/lib/Analysis/FlowSensitive; do
	[ -e "$f" ] || [ -h "$f" ] && echo "$f"
done
ls lib | grep -e '^libclangTidy' -e '^libclangFormat\.a$' \
    -e '^libclangTooling\.a$' -e '^libclangToolingInclusions' \
    -e '^libclangToolingRefactoring\.a$' -e '^libclangTransformer\.a$' \
    -e '^libclangQuery\.a$' -e '^libclangIncludeCleaner\.a$' \
    -e '^libclangApplyReplacements\.a$' -e '^libclangDynamicASTMatchers\.a$' \
    -e '^libclangAnalysisFlowSensitive' -e '^libLLVMLineEditor\.a$')
check "tt-no-excluded-products" \
    "no executable, archive or generated file of a removed product" \
    none "$bad"
# (andromeda/ holds the maintenance files of the import, not build inputs)
outside=$(find "$SRC" -newer "$A/config/inputs" -type f \
    ! -path "$SRC/andromeda/*" |
    head -5)
check "tt-outputs-in-objdir" "no build output below the LLVM tree" \
    none "$outside"

# -- functional checks ------------------------------------------------------
t0=$(date +%s)
sh "$TESTS/toolchain-functional.sh" "$A/bin" "$WORK/functional" \
    > "$LOG/functional.log" 2>&1
fr=$?
echo "functional $(($(date +%s) - t0))s rc=$fr" >> "$LOG/times"
fp=$(grep -c '^PASS ' "$LOG/functional.log")
fn=$(grep -c '^NOT_RUN ' "$LOG/functional.log")
check "tt-functional" \
    "toolchain-functional.sh: $fp passed, $fr failed, $fn not run" \
    test $fr -eq 0 -a "$fp" -gt 0

# -- installation into TOOLDIR (llvm.install.mk) ------------------------------
# The build installed the toolchain (nbmake install): TOOLDIR/bin holds
# every product of OBJDIR/bin but the TableGen generators, as copies and
# the same aliases, and the resource headers are installed beside them.
T=$TOOLDIR
mark
mk "$A" install-noop.log install
r=$?
check "tt-install-noop" "installed toolchain up to date: install does nothing" \
    test $r -eq 0 -a -z "$(newer "$T")" \
    -a -z "$(actions "$LOG/install-noop.log")"
ls "$A/bin" | grep -v -x -e llvm-min-tblgen -e llvm-tblgen -e clang-tblgen \
    > "$WORK/install-expected"
ls "$T/bin" | grep -v -x nbmake > "$WORK/install-bin"
check "tt-install-inventory" \
    "TOOLDIR/bin: the products but the generators ($(wc -l < \
    "$WORK/install-expected" | tr -d ' ') names)" \
    cmp -s "$WORK/install-expected" "$WORK/install-bin"
bad=$(while read -r e; do
	if [ -h "$A/bin/$e" ]; then
		[ -h "$T/bin/$e" ] &&
		    [ "$(readlink "$T/bin/$e")" = "$(readlink "$A/bin/$e")" ] ||
		    echo "$e"
	else
		[ -f "$T/bin/$e" ] && [ ! -h "$T/bin/$e" ] &&
		    [ -x "$T/bin/$e" ] && cmp -s "$A/bin/$e" "$T/bin/$e" ||
		    echo "$e"
	fi
done < "$WORK/install-expected")
check "tt-install-copies-and-links" \
    "installed programs are copies, aliases the same links" none "$bad"
check "tt-install-resource-headers" \
    "installed resource headers equal the built ones" \
    diff -r "$A/lib/clang/$MAJOR/include" "$T/lib/clang/$MAJOR/include"
ird=$("$T/bin/clang" -print-resource-dir 2>/dev/null)
printf '#include <stddef.h>\nsize_t n = sizeof(max_align_t);\n' \
    > "$WORK/inst.c"
"$T/bin/clang" -target x86_64-pc-solaris2.11 -ffreestanding -nostdlibinc \
    -E "$WORK/inst.c" > "$WORK/inst.i" 2> "$LOG/inst.log"
check "tt-installed-clang-uses-tooldir-resources" \
    "installed clang finds its resource directory in TOOLDIR" \
    test "$(cd "$ird" 2>/dev/null && pwd -P)" = \
    "$(cd "$T/lib/clang/$MAJOR" && pwd -P)" -a -n "$(grep -F \
    "\"$ird/include/stddef.h\"" "$WORK/inst.i")"

# -- single targets: dry runs in an empty object directory --------------------
# (The configuration is the environment's: the second directory has
# OBJDIR's.)
B=$WORK/obj-b
nbm "$B" obj > "$LOG/obj-b.log" 2>&1
check "tt-second-object-directory" \
    "a second, empty object directory with OBJDIR's configuration" \
    test $? -eq 0 -a -d "$B" -a -z "$(ls -A "$B")"
progs() {	# LOG: the programs and links a dry run lists, by name
	actions "$1" | sed -n "s|^$B/bin/||p" | tr '\n' ' '
}
dry "$B" b-cxxfilt.log llvm-cxxfilt
r=$?
check "tt-single-product" \
    "make llvm-cxxfilt: llvm-cxxfilt and the generators it needs alone" \
    test $r -eq 0 -a "$(progs "$LOG/b-cxxfilt.log")" = \
    "llvm-cxxfilt llvm-min-tblgen llvm-tblgen "
dry "$B" b-lld.log lld
r=$?
check "tt-single-group" "make lld: lld, ld.lld and the generators alone" \
    test $r -eq 0 -a "$(progs "$LOG/b-lld.log")" = \
    "ld.lld lld llvm-min-tblgen llvm-tblgen "
check "tt-single-group-no-compiler" "make lld builds no Clang archive" \
    test -z "$(actions "$LOG/b-lld.log" | grep '/lib/libclang')"
check "tt-second-object-directory-not-built" \
    "the dry runs wrote nothing in the second object directory" \
    test -z "$(ls -A "$B")"

# -- incremental: touched files, dry runs --------------------------------------
touched tt-touched-utility-source "touched utility source" \
    "$SRC/llvm/tools/llvm-nm/llvm-nm.cpp" "$A/obj/llvm/tools/llvm-nm/llvm-nm.o"
touched tt-touched-lld-source "touched LLD source" \
    "$SRC/lld/ELF/Writer.cpp" "$A/obj/lld/ELF/Writer.o"
touched tt-touched-shared-component "touched shared component source" \
    "$SRC/llvm/lib/Object/Archive.cpp" "$A/obj/llvm/lib/Object/Archive.o"
actions "$LOG/tt-touched-shared-component.log" > "$WORK/sc"
check "tt-touched-shared-component-many" \
    "touched shared component: compiler, LLD and utilities relinked" \
    sh -c "grep -qx '$A/bin/clang-$MAJOR' '$WORK/sc' &&
    grep -qx '$A/bin/lld' '$WORK/sc' && grep -qx '$A/bin/llvm-ar' '$WORK/sc'"
mark
mk "$A" touched-noop.log toolchain
check "tt-touched-times-restored" \
    "after the touched files' times are put back, nothing to do" \
    test -z "$(newer "$A")" -a -z "$(actions "$LOG/touched-noop.log")"

# -- incremental: real changes -------------------------------------------------
# A TableGen input of LLD: a new option changes the generated table.
F=$SRC/lld/ELF/Options.td
G=$A/gen/tools/lld/ELF/Options.inc
st=$(stamps_of "$F")
want=$(users "$A" "$G")
cksum < "$G" > "$WORK/opts-before"
save "$F"
printf '%s\n' 'def andromeda_toolchain_tests: Flag<["--"],' \
    '    "andromeda-toolchain-tests">, HelpText<"toolchain-tests option">;' \
    >> "$F"
# shellcheck disable=SC2086
real tt-changed-generated-input "changed lld/ELF/Options.td" $st $want
check "tt-changed-generated-input-content" \
    "changed Options.td: the option is in Options.inc" \
    grep -q 'andromeda-toolchain-tests' "$G"
restore "$F"
# shellcheck disable=SC2086
real tt-restored-generated-input "restored lld/ELF/Options.td" $st $want
restore_time "$F"
cksum < "$G" > "$WORK/opts-after"
check "tt-restored-generated-input-table" \
    "restored Options.td: table as before" \
    cmp -s "$WORK/opts-before" "$WORK/opts-after"

# Removed generated files, objects, archives, executables and links.
G=$A/gen/tools/llvm-objdump/ObjdumpOpts.inc
cksum < "$G" > "$WORK/objdump-opts-before"
# shellcheck disable=SC2046
set -- $(awk -v f="$G" '$1 == "R" && $3 == f { print $4 }' "$DESC") \
    $(users "$A" "$G")
rm -f "$G"
real tt-removed-generated "removed ObjdumpOpts.inc: its rule, the includers" \
    "$@"
cksum < "$G" > "$WORK/objdump-opts-after" 2>/dev/null
check "tt-removed-generated-identical" \
    "removed ObjdumpOpts.inc regenerated identically" \
    cmp -s "$WORK/objdump-opts-before" "$WORK/objdump-opts-after"
O=$A/obj/llvm/tools/llvm-objdump/llvm-objdump.o
rm -f "$O"
real tt-removed-object "removed object" "$O"
rm -f "$A/lib/liblldELF.a"
real tt-removed-archive "removed liblldELF.a: recreated, lld relinked" \
    "$A/lib/liblldELF.a"
rm -f "$A/bin/llvm-objcopy"
real tt-removed-executable "removed llvm-objcopy: relinked only" \
    "$A/bin/llvm-objcopy"
check "tt-removed-executable-links-kept" \
    "removed llvm-objcopy: its links are kept" \
    same "$(readlink "$A/bin/llvm-strip")" llvm-objcopy
rm -f "$A/bin/ld.lld" "$A/bin/llvm-ranlib"
mk "$A" tt-removed-links.log toolchain
r=$?
check "tt-removed-links" "removed ld.lld and llvm-ranlib: links recreated" \
    test $r -eq 0 -a "$(actions "$LOG/tt-removed-links.log" | tr '\n' ' ')" \
    = "$A/bin/ld.lld $A/bin/llvm-ranlib " \
    -a "$(readlink "$A/bin/ld.lld")" = lld \
    -a "$(readlink "$A/bin/llvm-ranlib")" = llvm-ar

# The flags of one toolchain component: only its objects are rebuilt.
FC=lldCommon
FD=$(grep -l "^KIND\\.$FC=" "$TOOLS"/components/*.mk)
chk=$(find "$A/config/flags" -name '*.chk' | sort)
# A description change reruns every flag check and the configuration
# headers (their driver sources come from the descriptions); records and
# headers whose content does not change are kept.
# shellcheck disable=SC2046
set -- $chk "$A/config/headers.stamp" \
    $(awk -v c="$FC" '$1 == "O" && $2 == c { print $3 }' "$DESC")
save "$FD"
printf 'CPPFLAGS.%s+=\t-DANDROMEDA_TOOLCHAIN_TESTS=1\n' "$FC" >> "$FD"
real tt-changed-component-flags "changed $FC flags: its objects alone" "$@"
check "tt-changed-component-flags-in-command" \
    "changed $FC flags: in the command" \
    grep -q -- '-DANDROMEDA_TOOLCHAIN_TESTS=1' \
    "$LOG/tt-changed-component-flags.log"
restore "$FD"
real tt-restored-component-flags "restored $FC flags: its objects alone" \
    "$@"
restore_time "$FD"

# -- every change undone: the first build is reproduced ----------------------
mark
mk "$A" final.log toolchain
check "tt-final-no-op" "after every change is undone, nothing to do" \
    test $? -eq 0 -a -z "$(actions "$LOG/final.log")"
cksum "$A"/bin/* "$A"/lib/*.a > "$WORK/final-build"
# The changes relinked programs (with their first content): install
# copies them again, then has nothing to do.
mk "$A" install-final.log install
r=$?
mark
mk "$A" install-final-noop.log install
r2=$?
bad=$(while read -r e; do
	[ -h "$A/bin/$e" ] || cmp -s "$A/bin/$e" "$T/bin/$e" || echo "$e"
done < "$WORK/install-expected")
check "tt-install-after-changes" \
    "install after the changes: copies identical, then nothing to do" \
    test $r -eq 0 -a $r2 -eq 0 -a -z "$bad" -a -z "$(newer "$T")" \
    -a -z "$(actions "$LOG/install-final-noop.log")"
check "tt-reproduced" "after every change is undone, products as built first" \
    cmp -s "$WORK/first-build" "$WORK/final-build"
snapshot "$SRC" "$WORK/src-after"
snapshot "$TOOLS" "$WORK/tools-after"
snapshot "$TOOLSMK" "$WORK/toolsmk-after"
check "tt-maintained-llvm-tree-restored" "maintained LLVM tree restored" \
    cmp -s "$WORK/src-before" "$WORK/src-after"
check "tt-maintained-tool-sources-restored" \
    "maintained tool sources restored" \
    sh -c "cmp -s '$WORK/tools-before' '$WORK/tools-after' &&
    cmp -s '$WORK/toolsmk-before' '$WORK/toolsmk-after'"
times=$(while read -r f; do
	[ "$f" -nt "$(_saved "$f")" ] || [ "$f" -ot "$(_saved "$f")" ] &&
	    echo "$f"
done < "$WORK/saved.list")
check "tt-modification-times-restored" \
    "modification times of the changed files restored" none "$times"

summary
