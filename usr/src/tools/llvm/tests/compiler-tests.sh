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
# Andromeda LLVM host compiler: qualification and incremental tests on a
# built object directory.
#
# Usage, with the configuration that build.sh exports in the environment:
#   sh usr/src/tools/llvm/tests/compiler-tests.sh [-j N] OBJDIR WORKDIR
#
# OBJDIR is an object directory of the maintained tree (the one
# "nbmake print-objdir" prints) in which "nbmake toolchain" has completed
# (the primary build); it is not rebuilt.  Every build runs with
# TOOLDIR/bin/nbmake (tests/lib.sh: nbm).
# WORKDIR must be new or empty, in a safe location (lib.sh workdir); the
# test inputs, outputs and logs are written there.  The tests check the
# products, run the compiler on small inputs (host-side compilation only:
# no target object is executed), then check the incremental behaviour:
#   - touched sources and headers: dry runs (make -n), which must list
#     exactly the dependent objects, archives and programs; the times of
#     the touched files are put back, so nothing is rebuilt;
#   - a changed backend .td file, removed objects, archives, executables
#     and generated tables, a changed component description: real builds
#     in OBJDIR.  The compiler launcher of OBJDIR (ccache) may serve the
#     recompilations from its cache: the checks compare the actions make
#     runs (its "--- target ---" lines), not the compiler's work.
# Every maintained file a test changes is saved first and put back, with
# its content and modification time, when the test is done (and, after an
# interruption, by the exit trap); the final checks require the products
# and the maintained trees to be as they were at the start.
#
# Each test prints PASS, FAIL or NOT_RUN; the exit status is the number of
# failures.  WORKDIR is left in place for inspection.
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
TRIPLE=$(sed -n 's/^LLVM_DEFAULT_TARGET_TRIPLE=//p' "$A/config/vars")
MAJOR=$(sed -n 's/^CLANG_VERSION_MAJOR=//p' "$A/config/vars")
# The suite checks a built toolchain; it never builds one.
[ -x "$A/bin/clang-$MAJOR" ] && [ -x "$A/bin/lld" ] || {
	echo "$A: the toolchain is not built (nbmake toolchain)" >&2
	exit 2
}
CLANG_VERSION=$(sed -n 's/^CLANG_VERSION=//p' "$A/config/vars")
CLANG=$A/bin/clang-$MAJOR
DESC=$WORK/desc
GOAL=toolchain
describe "$A" "$DESC" 2> "$LOG/describe.log"
check "ct-description" "the build description of OBJDIR is read" \
    test $? -eq 0 -a -n "$(awk '$1 == "C"' "$DESC")"

# -- the build is complete -------------------------------------------------
mark
mk "$A" noop.log toolchain
r=$?
check "ct-no-change-rebuild-does-nothing" \
    "no-change rebuild does nothing (no action, no file written)" \
    test $r -eq 0 -a -z "$(newer "$A")" -a -z "$(actions "$LOG/noop.log")"
dry "$A" noop-dry.log toolchain
check "ct-no-change-dry-run-is-empty" "no-change dry run lists no action" \
    test $? -eq 0 -a -z "$(actions "$LOG/noop-dry.log")"
cksum "$A"/bin/* "$A"/lib/*.a > "$WORK/first-build"

# -- products ----------------------------------------------------------------
check "ct-one-compiler-executable-clang" \
    "one compiler executable, clang-$MAJOR" \
    test -x "$CLANG" -a -f "$CLANG" -a ! -h "$CLANG"
bad=$(for l in clang clang++ clang-cl clang-cpp; do
	[ -h "$A/bin/$l" ] && [ "$(readlink "$A/bin/$l")" = "clang-$MAJOR" ] ||
	    echo "$l"
done)
check "ct-driver-links-to-clang" \
    "clang, clang++, clang-cl, clang-cpp link to clang-$MAJOR" none "$bad"
RES=$A/lib/clang/$MAJOR/include
RC=clang-resource-headers
nbm "$A" -V "\${DIR.$RC}" -V "\${HDRS.$RC}" -V "\${GHDRS.$RC}" \
    -V '${LLVM_SRC}' -V '${GENDIR}' > "$WORK/resource-vars"
rdir=$(sed -n 1p "$WORK/resource-vars")
lsrc=$(sed -n 4p "$WORK/resource-vars")
lgen=$(sed -n 5p "$WORK/resource-vars")
bad=$(for f in $(sed -n 2p "$WORK/resource-vars"); do
	cmp -s "$lsrc/$rdir/$f" "$RES/$f" || echo "$f"
done
for f in $(sed -n 3p "$WORK/resource-vars"); do
	cmp -s "$lgen/$f" "$RES/${f#tools/clang/lib/Headers/}" || echo "$f"
done)
nres=$(find "$RES" -type f | wc -l | tr -d ' ')
nlst=$(sed -n 2,3p "$WORK/resource-vars" | wc -w | tr -d ' ')
check "ct-resource-headers-files-each-a-copy-of-its" \
    "resource headers: $nres files, each a copy of its source" \
    test -z "$bad" -a "$nres" = "$nlst"
# Libraries keep objects of the same name (ar q): members match sources.
bad=$(awk '$1 == "O" && NF == 3 { n[$2]++ }
    $1 == "A" && NF == 3 { a[$2] = $3 }
    END { for (c in a) print a[c], n[c] + 0 }' "$DESC" |
    while read -r lib k; do
	m=$(ar t "$lib" 2>/dev/null | grep -c '\.o$')
	[ "$m" = "$k" ] || echo "$lib: $m members, $k sources"
done)
check "ct-every-library-holds-one-member-per-source" \
    "every library holds one member per source" none "$bad"
arm=$(ar t "$A/lib/libclangCodeGen.a" | grep -c '^ARM\.o$')
check "ct-clangcodegen-keeps-both-arm-o-members" \
    "clangCodeGen keeps both ARM.o members ($arm)" test "$arm" = 2
awk -f "$TESTS/ordercheck.awk" "$DESC" > "$LOG/ordercheck.log" 2>&1
check "ct-every-included-table-is-ordered-before-its" \
    "every included table is ordered before its object (every object)" \
    test $? -eq 0
for t in llvm-min-tblgen llvm-tblgen clang-tblgen; do
	"$A/bin/$t" --version > "$LOG/$t-version.log" 2>&1
	check "ct-generator-version-$t" "$t --version" \
	    grep -q 'LLVM version' "$LOG/$t-version.log"
done

# -- execution ---------------------------------------------------------------
X=$WORK/exec
mkdir -p "$X"
"$A/bin/clang" --version > "$X/version" 2>&1 &&
    grep -q "^clang version $CLANG_VERSION" "$X/version" &&
    grep -q "^Target: $TRIPLE\$" "$X/version" &&
    grep -q "^InstalledDir: $A/bin\$" "$X/version"
check "ct-clang-version-triple" \
    "clang --version: $CLANG_VERSION, $TRIPLE, in $A/bin" test $? -eq 0
"$A/bin/clang++" --version > "$X/version++" 2>&1 &&
    grep -q "^clang version $CLANG_VERSION" "$X/version++"
check "ct-clangxx-version" "clang++ --version" test $? -eq 0
rd=$("$A/bin/clang" -print-resource-dir)
check "ct-resource-directory-found-by-the-compiler" \
    "resource directory found by the compiler ($rd)" \
    test "$(cd "$rd" 2>/dev/null && pwd -P)" = \
    "$(cd "$A/lib/clang/$MAJOR" && pwd -P)"
"$A/bin/clang" -print-targets > "$X/targets" 2>&1
bad=$(for t in x86-64 aarch64 amdgcn; do
	grep -q "^ *$t " "$X/targets" || echo "$t"
done)
check "ct-registered-targets-include-x86-64-aarch64" \
    "registered targets include x86-64, aarch64, amdgcn" none "$bad"
other=$(grep -c -E '^ *(arm|mips|ppc32|riscv32|sparc|systemz) ' \
    "$X/targets")
check "ct-no-other-target-registered" "no other target registered" \
    test "$other" = 0
cat > "$X/f.c" <<'EOF'
#include <stddef.h>
#include <stdint.h>
extern uint64_t andromeda_extern(uint64_t);
uint64_t andromeda_sum(const uint32_t *p, size_t n) {
	uint64_t s = 0;
	for (size_t i = 0; i < n; i++)
		s += p[i];
	return andromeda_extern(s);
}
EOF
cat > "$X/f.cc" <<'EOF'
template <typename T> struct Box { T v; T get() const { return v; } };
extern "C" long andromeda_box(long x) { return Box<long>{x}.get() + 1; }
EOF
FS="-ffreestanding -nostdlibinc"
"$A/bin/clang" -target "$TRIPLE" $FS -O2 -c "$X/f.c" -o "$X/f.o" \
    > "$X/f.log" 2>&1
check "ct-c-object-for-freestanding" "C object for $TRIPLE (freestanding)" \
    test $? -eq 0
"$A/bin/clang++" -target "$TRIPLE" $FS -fno-exceptions -fno-rtti -O2 \
    -c "$X/f.cc" -o "$X/fcc.o" > "$X/fcc.log" 2>&1
check "ct-cxx-object-for-freestanding" "C++ object for $TRIPLE (freestanding)" \
    test $? -eq 0
elf() {	# FILE: ELF header fields as hex: magic, class, data; type;
	# machine
	h=$(od -An -tx1 -N20 "$1" | tr -d ' \n')
	echo "$(echo "$h" | cut -c1-12) $(echo "$h" | cut -c33-36)" \
	    "$(echo "$h" | cut -c37-40)"
}
case $TRIPLE in
x86_64-*)
	check "ct-x86-64-objects-elf64-little-endian-et-rel-em" \
	    "x86-64 objects: ELF64, little-endian, ET_REL, EM_X86_64" \
	    same "$(elf "$X/f.o") $(elf "$X/fcc.o")" \
	    "7f454c460201 0100 3e00 7f454c460201 0100 3e00" ;;
*)	result NOT_RUN "ct-x86-64-objects-elf64-little-endian-et-rel-em" \
	    "x86-64 object header (default triple $TRIPLE)" ;;
esac
"$A/bin/clang" -target "$TRIPLE" $FS -E -dM -x c /dev/null \
    > "$X/macros" 2>&1
bad=$(for m in '__LP64__ 1' '_LP64 1' '__SIZEOF_LONG__ 8' \
    '__SIZEOF_POINTER__ 8' '__SIZEOF_INT__ 4' '__x86_64__ 1' '__ELF__ 1'; do
	grep -qx "#define $m" "$X/macros" || echo "$m"
done)
check "ct-lp64-data-model" \
    "preprocessor: LP64 data model, x86-64, ELF ($TRIPLE)" none "$bad"
printf '#define TWICE(x) ((x) + (x))\nint v = TWICE(21);\n' > "$X/pp.c"
"$A/bin/clang" -target "$TRIPLE" $FS -E -P "$X/pp.c" > "$X/pp.i" 2>&1
check "ct-preprocessing" "preprocessing expands macros" \
    grep -q '^int v = ((21) + (21));$' "$X/pp.i"
"$A/bin/clang" -target "$TRIPLE" $FS -E "$X/f.c" > "$X/f.i" 2>&1
check "ct-freestanding-headers-from-the-resource-dir" \
    "freestanding headers come from the resource directory" \
    grep -qF "\"$rd/include/stddef.h\"" "$X/f.i"
"$A/bin/llvm-readelf" -r "$X/f.o" > "$X/f.relocs" 2>&1
check "ct-relocations" "relocation against the external function" \
    grep -q 'R_X86_64_PLT32 .* andromeda_extern' "$X/f.relocs"
"$A/bin/clang" -target "$TRIPLE" $FS -g -O0 -c "$X/f.c" -o "$X/fg.o" \
    > "$X/fg.log" 2>&1 &&
    "$A/bin/llvm-dwarfdump" --debug-info "$X/fg.o" > "$X/fg.dwarf" 2>&1
check "ct-debug-information" "-g: DWARF describes the function" \
    sh -c "grep -q DW_TAG_subprogram '$X/fg.dwarf' &&
    grep -q '\"andromeda_sum\"' '$X/fg.dwarf'"
"$A/bin/clang" -target aarch64-unknown-elf $FS -c "$X/f.c" \
    -o "$X/a64.o" > "$X/a64.log" 2>&1 &&
    "$A/bin/clang" -target amdgcn-amd-amdhsa -mcpu=gfx900 -nogpulib $FS \
    -c "$X/f.c" -o "$X/gcn.o" > "$X/gcn.log" 2>&1
check "ct-aarch64-and-amdgpu-objects-em-aarch64-em" \
    "AArch64 and AMDGPU objects: EM_AARCH64, EM_AMDGPU" \
    same "$(elf "$X/a64.o") $(elf "$X/gcn.o")" \
    "7f454c460201 0100 b700 7f454c460201 0100 e000"
"$A/bin/clang" -target "$TRIPLE" $FS -S -emit-llvm "$X/f.c" \
    -o "$X/f.ll" > "$X/ll.log" 2>&1 &&
    grep -q "^target triple = \"$TRIPLE\"" "$X/f.ll"
check "ct-llvm-ir-output" "LLVM IR output" test $? -eq 0
"$A/bin/clang" -target "$TRIPLE" $FS -S "$X/f.c" -o "$X/f.s" \
    > "$X/s.log" 2>&1 && grep -q 'andromeda_sum:' "$X/f.s"
check "ct-assembly-output" "assembly output" test $? -eq 0
printf 'int f(void) { return undeclared_name; }\n' > "$X/err.c"
"$A/bin/clang" -target "$TRIPLE" $FS -c "$X/err.c" -o "$X/err.o" \
    > "$X/err.log" 2>&1
r=$?
grep -q "err.c:1:[0-9]*: error: use of undeclared identifier" "$X/err.log"
check "ct-diagnostics-error-with-location-failure" \
    "diagnostics: error with location, failure status" \
    test $r -ne 0 -a $? -eq 0 -a ! -f "$X/err.o"
printf 'int g(int *p) { if (p) return 0; return *p; }\n' > "$X/sa.c"
"$A/bin/clang" -target "$TRIPLE" $FS --analyze "$X/sa.c" -o "$X/sa.plist" \
    > "$X/sa.log" 2>&1 && grep -q 'Dereference of null pointer' "$X/sa.log"
check "ct-static-analyzer-reports-the-null-dereference" \
    "static analyzer reports the null dereference" test $? -eq 0

# -- the Andromeda target ------------------------------------------------------
# The Andromeda driver (clang/lib/Driver/ToolChains/Andromeda.cpp): its
# definitions, search paths and jobs (-###, with the SDK root S as
# --sysroot, whose startup objects are empty files: the driver only
# locates them), and real links by LLD of objects that need no target
# file (-nostdlib).  No target library or startup object exists on the
# host.
S=$X/sdkroot
for d in amd64 aarch64; do
	mkdir -p "$S/usr/sdk/lib/$d" &&
	    (cd "$S/usr/sdk/lib/$d" &&
	    : > crt1.o && : > crti.o && : > crtn.o && : > values-Xa.o &&
	    : > values-xpg6.o)
done
job() {	# FILE PROG: the arguments of the job of PROG in -### FILE, one a line
	grep -E "^ *\"[^\"]*/$2\" " "$1" | head -1 | tr ' ' '\n' |
	    sed -e 's/^"//' -e 's/"$//' | sed '/^$/d'
}
for t in x86_64 aarch64; do
	tr=$t-unknown-andromeda
	"$A/bin/clang" --target=$tr -E -dM -x c /dev/null > "$X/$t-m" 2>&1
	"$A/bin/clang" --target=$tr -pthread -E -dM -x c++ /dev/null \
	    > "$X/$t-mxx" 2>&1
	bad=$(for m in '__andromeda__ 1' '__sun 1' '__sun__ 1' '__unix 1' \
	    '__unix__ 1' '__svr4__ 1' '__SVR4 1' '__ELF__ 1' \
	    '__WCHAR_TYPE__ int' '__WINT_TYPE__ int'; do
		grep -qx "#define $m" "$X/$t-m" || echo "$m"
	done
	for m in '_REENTRANT 1' '__C99FEATURES__ 1' '__EXTENSIONS__ 1'; do
		grep -qx "#define $m" "$X/$t-mxx" || echo "c++: $m"
	done
	grep -E '^#define (__linux|__gnu_linux|__FreeBSD|__ANDROID)' "$X/$t-m"
	grep '^#define _REENTRANT' "$X/$t-m")
	check "ct-andromeda-$t-definitions" \
	    "$tr: operating system definitions" none "$bad"
	ad=$t
	[ $t = x86_64 ] && ad=amd64
	"$A/bin/clang" --target=$tr --sysroot="$S" -### -c "$X/f.c" \
	    -o "$X/f-$t.o" > "$X/$t-cc" 2>&1
	"$A/bin/clang++" --target=$tr --sysroot="$S" -### -c "$X/f.cc" \
	    -o "$X/f-$t.o" > "$X/$t-cxx" 2>&1
	job "$X/$t-cc" "clang-$MAJOR" > "$X/$t-cc.args"
	job "$X/$t-cxx" "clang-$MAJOR" > "$X/$t-cxx.args"
	isys='p { print; p = 0 } /^-internal(-externc)?-isystem$/ { p = 1 }'
	inc=$(awk "$isys" "$X/$t-cxx.args" | tr '\n' ' ')
	check "ct-andromeda-$t-header-search" \
	    "$tr: headers of the SDK (c++/v1, resource, include) only" \
	    same "$inc" \
	    "$S/usr/sdk/include/c++/v1 $rd/include $S/usr/sdk/include "
	bad=$(awk "$isys" "$X/$t-cc.args" | tr '\n' ' ')
	check "ct-andromeda-$t-c-header-search" \
	    "$tr: C headers: resource, SDK include" \
	    same "$bad" "$rd/include $S/usr/sdk/include "
	check "ct-andromeda-$t-cc1" "$tr: -cc1 for $tr, no external tool" \
	    sh -c "grep -qx -- '-triple' '$X/$t-cc.args' &&
	    grep -qx '$tr' '$X/$t-cc.args' &&
	    test \$(grep -c '^ *\"' '$X/$t-cc') = 1"
	printf '\t.text\n\t.globl s\ns:\n' > "$X/s.s"
	"$A/bin/clang" --target=$tr -### -c "$X/s.s" -o "$X/s.o" \
	    > "$X/$t-as" 2>&1
	check "ct-andromeda-$t-integrated-assembler" \
	    "$tr: the integrated assembler (-cc1as)" \
	    sh -c "grep -q '\"-cc1as\"' '$X/$t-as' &&
	    test \$(grep -c '^ *\"' '$X/$t-as') = 1"
	L=$S/usr/sdk/lib/$ad
	for k in exe shared static cxx; do
		case $k in
		exe) "$A/bin/clang" --target=$tr --sysroot="$S" -### \
		    "$X/f.o" -o "$X/a.out" > "$X/$t-ld-$k" 2>&1 ;;
		shared) "$A/bin/clang" --target=$tr --sysroot="$S" -### \
		    -shared "$X/f.o" -o "$X/a.so" > "$X/$t-ld-$k" 2>&1 ;;
		static) "$A/bin/clang" --target=$tr --sysroot="$S" -### \
		    -static "$X/f.o" -o "$X/a.out" > "$X/$t-ld-$k" 2>&1 ;;
		cxx) "$A/bin/clang++" --target=$tr --sysroot="$S" -### \
		    "$X/f.o" -o "$X/a.out" > "$X/$t-ld-$k" 2>&1 ;;
		esac
		job "$X/$t-ld-$k" ld.lld | sed -e '1d' -e "s,^$rd/,RES/," |
		    tr '\n' ' ' > "$X/$t-ld-$k.args"
	done
	crt="$L/crti.o $L/values-Xa.o $L/values-xpg6.o"
	rt="RES/lib/$tr/clang_rt.crtbegin.o"
	re="RES/lib/$tr/clang_rt.crtend.o"
	b="RES/lib/$tr/libclang_rt.builtins.a"
	sys="--push-state -Bstatic $b -lc --pop-state"
	xx="--push-state -Bstatic -lc++ -lc++abi -lunwind -lm $b -lc"
	xx="$xx --pop-state"
	same "$(cat "$X/$t-ld-exe.args")" "--sysroot=$S --hash-style=sysv\
 --eh-frame-hdr -dynamic-linker /usr/lib/$ad/ld.so.1 -o $X/a.out $L/crt1.o\
 $crt $rt -L$L $X/f.o $sys $re $L/crtn.o "
	check "ct-andromeda-$t-link-executable" \
	    "$tr: LLD, ld.so.1, startup objects, static system libraries" \
	    test $? -eq 0
	same "$(cat "$X/$t-ld-shared.args")" "--sysroot=$S --hash-style=sysv\
 --eh-frame-hdr -shared -o $X/a.so $crt $rt -L$L $X/f.o $sys $re $L/crtn.o "
	check "ct-andromeda-$t-link-shared" "$tr: -shared, no crt1.o" \
	    test $? -eq 0
	same "$(cat "$X/$t-ld-static.args")" "--sysroot=$S --hash-style=sysv\
 --eh-frame-hdr -static -o $X/a.out $L/crt1.o $crt $rt -L$L $X/f.o $sys\
 $re $L/crtn.o "
	check "ct-andromeda-$t-link-static" "$tr: -static" test $? -eq 0
	same "$(cat "$X/$t-ld-cxx.args")" "--sysroot=$S --hash-style=sysv\
 --eh-frame-hdr -dynamic-linker /usr/lib/$ad/ld.so.1 -o $X/a.out $L/crt1.o\
 $crt $rt -L$L $X/f.o $xx $re $L/crtn.o "
	check "ct-andromeda-$t-link-cxx" \
	    "$tr: C++: libc++, libc++abi, libunwind, libm, statically" \
	    test $? -eq 0
	bad=$(for f in cc cxx ld-exe ld-cxx; do
		sed -e "s,\"$S/[^\"]*\",,g" -e "s,\"/usr/lib/$ad/ld.so.1\",," \
		    "$X/$t-$f" | grep -E -o \
		    '(^|/)(gcc|g\+\+|cc1|collect2|ld)"|"/(usr|opt|lib)/[^"]*"'
	done)
	check "ct-andromeda-$t-no-gcc-no-host-paths" \
	    "$tr: no GCC, no other linker, no host directory" none "$bad"
done
# Real links without target files: an executable and a shared object.
printf 'int x = 1;\nint f(void) { return x; }\nvoid _start(void) { f(); }\n' \
    > "$X/n.c"
T=x86_64-unknown-andromeda
"$A/bin/clang" --target=$T -fPIC -c "$X/n.c" -o "$X/n.o" > "$X/n.log" 2>&1 &&
    "$A/bin/clang" --target=$T -nostdlib "$X/n.o" -o "$X/n.exe" \
    >> "$X/n.log" 2>&1 &&
    "$A/bin/clang" --target=$T -nostdlib -shared -Wl,-soname,libn.so.1 \
    "$X/n.o" -o "$X/libn.so.1" >> "$X/n.log" 2>&1 &&
    "$A/bin/llvm-readelf" -h -l -S -d "$X/n.exe" > "$X/n.exe.elf" 2>&1 &&
    "$A/bin/llvm-readelf" -h -S -d "$X/libn.so.1" > "$X/n.so.elf" 2>&1
check "ct-andromeda-lld-links" "LLD links an executable and a shared object" \
    test $? -eq 0
bad=$(grep -q 'Requesting program interpreter: /usr/lib/amd64/ld.so.1' \
    "$X/n.exe.elf" || echo interpreter
grep -q 'Type: *EXEC' "$X/n.exe.elf" || echo "not ET_EXEC"
grep -q 'Type: *DYN' "$X/n.so.elf" || echo "not ET_DYN"
grep -q 'Library soname: \[libn.so.1\]' "$X/n.so.elf" || echo soname
grep -q ' \.hash ' "$X/n.so.elf" || echo "shared object: no .hash"
! grep -q '\.gnu\.hash' "$X/n.exe.elf" "$X/n.so.elf" || echo .gnu.hash
! grep -q '(NEEDED)' "$X/n.exe.elf" "$X/n.so.elf" || echo NEEDED)
check "ct-andromeda-elf" \
    "ELF: interpreter ld.so.1, SysV hash only, SONAME, no NEEDED" \
    none "$bad"

# -- incremental: touched files, dry runs --------------------------------------
touched ct-touched-llvm-source "touched LLVM source" \
    "$SRC/llvm/lib/Target/X86/X86AsmPrinter.cpp" \
    "$A/obj/llvm/lib/Target/X86/X86AsmPrinter.o"
touched ct-touched-clang-source "touched Clang source" \
    "$SRC/clang/lib/Basic/Version.cpp" "$A/obj/clang/lib/Basic/Version.o"
F=$SRC/clang/lib/Basic/Targets/X86.h
# shellcheck disable=SC2046
touched ct-touched-shared-header "touched shared header" "$F" \
    $(users "$A" "$F")
F=$SRC/llvm/include/llvm/ADT/StringRef.h
# shellcheck disable=SC2046
touched ct-touched-widely-shared-header "touched widely shared header" \
    "$F" $(users "$A" "$F")
mark
mk "$A" touched-noop.log toolchain
check "ct-touched-times-restored" \
    "after the touched files' times are put back, nothing to do" \
    test -z "$(newer "$A")" -a -z "$(actions "$LOG/touched-noop.log")"

# -- incremental: real changes -------------------------------------------------
# A backend .td change that changes generated tables: a new X86 subtarget
# feature.  Only the objects that include a changed table are rebuilt;
# tables whose content is unchanged keep their time stamps.
F=$SRC/llvm/lib/Target/X86/X86.td
G=$A/gen/lib/Target/X86
cksum "$G"/*.inc > "$WORK/x86-tables-before"
st=$(stamps_of "$F")
save "$F"
printf '%s\n' 'def FeatureAndromedaTest : SubtargetFeature<"andromeda-test",' \
    '    "HasAndromedaTest", "true", "compiler-tests feature">;' >> "$F"
mk "$A" td-change.log toolchain
r=$?
cksum "$G"/*.inc > "$WORK/x86-tables-after"
ch=$(diff "$WORK/x86-tables-before" "$WORK/x86-tables-after" |
    awk '$1 == ">" { print $4 }')
# shellcheck disable=SC2086
want=$(users "$A" $ch)
check "ct-changed-td-tables-changed" \
    "changed .td: $(echo "$ch" | grep -c .) tables changed, others kept" \
    test $r -eq 0 -a -n "$ch" -a \
    "$(echo "$ch" | wc -l)" -lt "$(wc -l < "$WORK/x86-tables-before")"
# shellcheck disable=SC2086
check "ct-changed-td" "changed .td: exactly its rules and the includers" \
    expect_actions "$LOG/td-change.log" "$DESC" $st $want
restore "$F"
# shellcheck disable=SC2086
real ct-restored-td "restored .td: the same rules and includers" $st $want
restore_time "$F"
cksum "$G"/*.inc > "$WORK/x86-tables-restored"
check "ct-restored-td-tables-as-before" "restored .td: tables as before" \
    cmp -s "$WORK/x86-tables-before" "$WORK/x86-tables-restored"

# A removed generated table.
F=$G/X86GenFoldTables.inc
cksum < "$F" > "$WORK/table-before"
# shellcheck disable=SC2046
set -- $(awk -v f="$F" '$1 == "R" && $3 == f { print $4 }' "$DESC") \
    $(users "$A" "$F")
rm -f "$F"
real ct-removed-table "removed table: its rule, the includers" "$@"
cksum < "$F" > "$WORK/table-after" 2>/dev/null
check "ct-removed-table-restored-identically" \
    "removed table restored identically" \
    cmp -s "$WORK/table-before" "$WORK/table-after"

# Every output of one multi-output rule removed at once: one generator run.
RI=$G/X86GenRegisterInfo
RIO="$RI.inc ${RI}Enums.inc ${RI}Header.inc ${RI}MCDesc.inc ${RI}TargetDesc.inc"
# shellcheck disable=SC2086
cksum $RIO > "$WORK/ri-before"
# shellcheck disable=SC2046,SC2086
set -- $(awk -v f="$RI.inc" '$1 == "R" && $3 == f { print $4 }' \
    "$DESC") $(users "$A" $RIO)
# shellcheck disable=SC2086
rm -f $RIO
real ct-removed-multi-output-set \
    "removed multi-output set: its rule, the includers" "$@"
runs=$(grep -c -- '-gen-register-info .*/X86/X86\.td ' \
    "$LOG/ct-removed-multi-output-set.log")
# shellcheck disable=SC2086
cksum $RIO > "$WORK/ri-after" 2>/dev/null
check "ct-removed-multi-output-set-generator-run-once" \
    "removed multi-output set: generator run once ($runs)" \
    test "$runs" -eq 1
check "ct-removed-multi-output-set-restored" \
    "removed multi-output set: restored identically" \
    cmp -s "$WORK/ri-before" "$WORK/ri-after"

# A removed object, archive and executable.
O=$A/obj/clang/lib/Basic/Version.o
rm -f "$O"
real ct-removed-object "removed object" "$O"
rm -f "$A/lib/libclangBasic.a"
real ct-removed-archive "removed archive: recreated, nothing recompiled" \
    "$A/lib/libclangBasic.a"
rm -f "$CLANG"
real ct-removed-executable "removed executable: relinked only" "$CLANG"
check "ct-removed-executable-links-kept" \
    "removed executable: its links are kept" \
    same "$(readlink "$A/bin/clang")" "clang-$MAJOR"

# The flags of one component: a compile definition added to its
# description rebuilds the objects of that component alone.  The
# component is the smallest library linked by clang alone.
FC=$(awk -v clang="$CLANG" '
	$1 == "O" && NF == 3 { n[$2]++ }
	$1 == "A" && NF == 3 { lib[$2] = 1 }
	$1 == "N" && NF == 3 { users[$3] = users[$3] " " $2 }
	$1 == "P" && NF == 3 && !($2 in exe) { exe[$2] = $3 }
	END {
		for (c in lib) {
			k = split(users[c], u, " ")
			if (k != 1 || exe[u[1]] != clang)
				continue
			if (best == "" || n[c] < n[best] ||
			    (n[c] == n[best] && c < best))
				best = c
		}
		print best
	}' "$DESC")
FD=$(grep -l "^KIND\\.$FC=" "$TOOLS"/components/*.mk)
chk=$(find "$A/config/flags" -name '*.chk' | sort)
# A description change reruns every flag check and the configuration
# headers (their driver sources come from the descriptions); records and
# headers whose content does not change are kept.
# shellcheck disable=SC2046
set -- $chk "$A/config/headers.stamp" \
    $(awk -v c="$FC" '$1 == "O" && $2 == c { print $3 }' "$DESC")
if [ -n "$FC" ] && [ -f "$FD" ]; then
	save "$FD"
	printf 'CPPFLAGS.%s+=\t-DANDROMEDA_COMPILER_TESTS=1\n' "$FC" >> "$FD"
	real ct-changed-component-flags \
	    "changed flags of $FC: its objects alone" "$@"
	check "ct-changed-component-flags-in-the-command" \
	    "changed component flags: in the command, build record unchanged" \
	    test -z "$(newer "$A/config" -name build)" -a -n "$(grep -- \
	    '-DANDROMEDA_COMPILER_TESTS=1' \
	    "$LOG/ct-changed-component-flags.log")"
	restore "$FD"
	real ct-restored-component-flags \
	    "restored flags of $FC: its objects alone" "$@"
	restore_time "$FD"
else
	result FAIL ct-changed-component-flags \
	    "changed component flags: no component selected"
fi

# -- every change undone: the first build is reproduced ----------------------
mark
mk "$A" final.log toolchain
check "ct-final-no-op" "after every change is undone, nothing to do" \
    test $? -eq 0 -a -z "$(actions "$LOG/final.log")"
cksum "$A"/bin/* "$A"/lib/*.a > "$WORK/final-build"
check "ct-after-every-change-is-undone-products-as" \
    "after every change is undone, programs and archives as built first" \
    cmp -s "$WORK/first-build" "$WORK/final-build"
snapshot "$SRC" "$WORK/src-after"
snapshot "$TOOLS" "$WORK/tools-after"
snapshot "$TOOLSMK" "$WORK/toolsmk-after"
check "ct-maintained-llvm-tree-restored" "maintained LLVM tree restored" \
    cmp -s "$WORK/src-before" "$WORK/src-after"
check "ct-maintained-tool-sources-restored" \
    "maintained tool sources restored" \
    sh -c "cmp -s '$WORK/tools-before' '$WORK/tools-after' &&
    cmp -s '$WORK/toolsmk-before' '$WORK/toolsmk-after'"
times=$(while read -r f; do
	[ "$f" -nt "$(_saved "$f")" ] || [ "$f" -ot "$(_saved "$f")" ] &&
	    echo "$f"
done < "$WORK/saved.list")
check "ct-modification-times-restored" \
    "modification times of the changed files restored" none "$times"

summary
