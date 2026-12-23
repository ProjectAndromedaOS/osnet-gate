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
# Andromeda LLVM host toolchain: functional checks of the built products.
#
# Usage:
#   sh usr/src/tools/llvm/tests/toolchain-functional.sh BINDIR WORKDIR
#
# BINDIR is the LLVM_BINDIR of a built object directory (nbmake toolchain);
# WORKDIR must be a safe location (see workdir in lib.sh: empty or not
# yet existing, outside the checkout and the build's object, tool and
# cache directories).  Every fixture is written by this script into
# WORKDIR/fx (no external or upstream test input is used); the products
# only read and write files below WORKDIR.
# No produced object is executed: linked outputs are inspected as files.
# Inspection uses the built utilities, whose own behaviour is checked
# first on objects whose content the fixtures fix.
#
# Each check prints PASS, FAIL or NOT_RUN with a stable identity (tf-*);
# the exit status is the number of failures.
#

set -u
LC_ALL=C
TZ=UTC0
export LC_ALL TZ

[ $# -eq 2 ] || { echo "usage: $0 BINDIR WORKDIR" >&2; exit 2; }
B=$(cd "$1" && pwd -P) || exit 2
# WORKDIR is validated (lib.sh workdir; the directory that holds BINDIR,
# an object or tool directory, is protected) before anything is created.
. "$(cd "$(dirname "$0")" && pwd -P)/lib.sh"
W=$(workdir "$2" "$B/..") || exit 2
mkdir -p "$W" || exit 2
F=$W/fx
O=$W/out
mkdir -p "$F" "$O" || exit 2

fails=0
notrun=0
n=0
result() {	# STATUS ID NAME
	n=$((n + 1))
	printf '%s T%02d %s %s\n' "$1" "$n" "$2" "$3"
	case $1 in
	PASS) ;;
	NOT_RUN) notrun=$((notrun + 1)) ;;
	*) fails=$((fails + 1)) ;;
	esac
}
check() {	# ID NAME COMMAND...: PASS when COMMAND succeeds
	id=$1 name=$2
	shift 2
	if "$@"; then result PASS "$id" "$name"
	else result FAIL "$id" "$name"; fi
}
# run TAG COMMAND...: stdout to $O/TAG.out, stderr to $O/TAG.err; the
# exit status is kept in $rc and recorded in $O/TAG.rc.
run() {
	t=$1
	shift
	"$@" > "$O/$t.out" 2> "$O/$t.err"
	rc=$?
	echo "$rc" > "$O/$t.rc"
}
ok() { [ "$(cat "$O/$1.rc")" -eq 0 ]; }		# TAG: exit status 0
bad() { [ "$(cat "$O/$1.rc")" -ne 0 ]; }	# TAG: nonzero status
has() { grep -q -e "$2" "$1"; }			# FILE PATTERN
hasnt() { ! grep -q -e "$2" "$1"; }		# FILE PATTERN
same() { [ "$1" = "$2" ]; }
# okhas TAG PATTERN: status 0 and PATTERN in the standard output.
okhas() { ok "$1" && has "$O/$1.out" "$2"; }
# fails_with TAG PATTERN: nonzero status and PATTERN in the standard error.
fails_with() { bad "$1" && has "$O/$1.err" "$2"; }

CLANG=$B/clang
LLD=$B/ld.lld
RE=$B/llvm-readelf
NM=$B/llvm-nm
X64=--target=x86_64-pc-solaris2.11
A64=--target=aarch64-unknown-linux-gnu
CFLAGS="-O1 -fno-asynchronous-unwind-tables"
# cc TRIPLEFLAG OUT SRC [FLAGS...]: compile a fixture (never executed).
cc() {
	cc_t=$1 cc_o=$2 cc_s=$3
	shift 3
	# shellcheck disable=SC2086
	"$CLANG" $cc_t $CFLAGS "$@" -c "$F/$cc_s" -o "$F/$cc_o"
}
# field FILE AWK: the awk program's output on FILE.
field() { awk "$2" "$1"; }
# sect FILE NAME FIELD: a field of section NAME in llvm-readelf -S -W
# (2 type, 3 address, 4 offset, 5 size, NF alignment; the "[Nr]" column
# is removed first).
sect() {
	"$RE" -S -W "$1" | sed 's/^ *\[ *[0-9]*\] //' |
	    awk -v s="$2" -v f="$3" '$1 == s { print (f == "NF" ? $NF : $f) }'
}
# seg FILE TYPE: the flags of the first program header of TYPE.
seg() {
	"$RE" -l -W "$1" | awk -v t="$2" '$1 == t {
	    f = ""; for (i = 7; i < NF; i++) f = f $i; print f; exit }'
}
segs() { "$RE" -l -W "$1" | awk -v t="$2" '$1 == t' | wc -l | tr -d ' '; }

for p in clang ld.lld lld llvm-ar llvm-ranlib llvm-nm llvm-objdump \
    llvm-objcopy llvm-strip llvm-readelf llvm-readobj llvm-size \
    llvm-strings llvm-symbolizer llvm-addr2line llvm-dwarfdump llvm-cxxfilt \
    llvm-profdata llvm-cov llvm-as llvm-dis llvm-link llc opt llvm-mc; do
	[ -x "$B/$p" ] || missing="${missing:-} $p"
done
check "tf-products-present" "every toolchain product is present" \
    same "${missing:-}" ""
for p in clang-format clang-tidy clang-apply-replacements clang-query \
    clang-include-cleaner scan-build scan-view; do
	[ -e "$B/$p" ] || [ -h "$B/$p" ] && present="${present:-} $p"
done
check "tf-removed-products-absent" "no removed development tool is present" \
    same "${present:-}" ""

# --- fixtures --------------------------------------------------------------

cat > "$F/a.c" <<'EOF'
extern int f(int);
extern int wu(void) __attribute__((weak));
int w(void) __attribute__((weak));
int w(void) { return 1; }
int g = 1;
int bss_buf[1024];
const char banner[] = "ANDROMEDA_FIXTURE_STRING";
_Static_assert(sizeof(long) == 8 && sizeof(void *) == 8 &&
    sizeof(int) == 4, "LP64");
void _start(void)
{
	g = f(g) + w() + (wu ? wu() : 0) + banner[0] + bss_buf[g];
	for (;;)
		;
}
EOF
printf 'int f(int x) { return x + 1; }\n' > "$F/b.c"
printf 'int w(void) { return 2; }\n' > "$F/c.c"
printf 'int unused_member(void) { return 3; }\n' > "$F/u.c"
cat > "$F/sec.c" <<'EOF'
__attribute__((section(".andromeda"), aligned(64))) int sx[4] = { 1, 2 };
void _start(void) { for (;;) sx[1]++; }
EOF
cat > "$F/gc.c" <<'EOF'
int sink;
__attribute__((noinline)) void live(void) { sink++; }
__attribute__((noinline)) void dead(void) { sink--; }
void _start(void) { for (;;) live(); }
EOF
cat > "$F/vis.c" <<'EOF'
__attribute__((visibility("hidden"))) int hid(void) { return 1; }
__attribute__((visibility("protected"))) int prot(void) { return 2; }
int f(int x) { return x + hid() + prot(); }
int g2(void) { return 4; }
EOF
cat > "$F/dyn.c" <<'EOF'
extern int f(int);
extern int g2(void);
void _start(void) { for (;;) f(g2()); }
EOF
cat > "$F/tls.c" <<'EOF'
__thread int tv = 5;
__thread int tz;
int gett(void) { return tv + tz; }
void _start(void) { for (;;) tz = gett(); }
EOF
# Line numbers matter: dbg_add's return statement is on line 3.
printf 'int dbg_add(int a, int b)\n{\n\treturn a + b;\n}\n' > "$F/dbg.c"
printf 'void _start(void) { for (;;) ; }\n' > "$F/entry.c"
printf 'namespace foo { int bar(int x) { return x; } }\n' > "$F/cxx.cpp"
cat > "$F/ls.lds" <<'EOF'
SECTIONS
{
	. = 0x200000;
	.text : { *(.text*) }
	.rodata : { *(.rodata*) }
	.data : { *(.data*) }
	.bss : { *(.bss*) }
}
EOF
printf 'V1 {\n\tglobal: f;\n\tlocal: *;\n};\n' > "$F/vs.map"

cc "$X64" a.o a.c -fno-pic &&
    cc "$X64" b.o b.c -fno-pic &&
    cc "$X64" c.o c.c -fno-pic &&
    cc "$X64" u.o u.c -fno-pic &&
    cc "$X64" sec.o sec.c -fno-pic &&
    cc "$X64" gc.o gc.c -fno-pic -ffunction-sections &&
    cc "$X64" vis.o vis.c -fPIC &&
    cc "$X64" dyn.o dyn.c -fPIE &&
    cc "$X64" apie.o a.c -fPIE &&
    cc "$X64" bpie.o b.c -fPIE &&
    cc "$X64" tls.o tls.c -fno-pic &&
    cc "$X64" dbg.o dbg.c -fno-pic -g -O0 &&
    cc "$X64" entry.o entry.c -fno-pic &&
    cc "$X64" cxx.o cxx.cpp -fno-pic &&
    cc "$A64" a64.o a.c -fno-pic &&
    cc "$A64" b64.o b.c -fno-pic
r=$?
check "tf-fixtures-compile" "fixtures compile for x86_64 and AArch64" \
    test $r -eq 0

# --- LLD: driver -----------------------------------------------------------

run lld-version "$LLD" --version
check "tf-lld-version" "ld.lld --version reports LLD 23.1.8 (GNU-compatible)" \
    okhas lld-version '^LLD 23\.1\.8 .*compatible with GNU linkers'
run lld-help "$LLD" --help
check "tf-lld-help" "ld.lld --help lists the ELF options" \
    eval 'okhas lld-help "--gc-sections" && has "$O/lld-help.out" "--build-id"'
run lld-flavor-gnu "$B/lld" -flavor gnu --version
check "tf-lld-flavor-gnu" "lld -flavor gnu is the ELF linker" \
    cmp -s "$O/lld-version.out" "$O/lld-flavor-gnu.out"
mkdir -p "$W/flavors"
for fl in ld64.lld lld-link wasm-ld; do
	ln -s "$B/lld" "$W/flavors/$fl"
done
run fl-macho "$W/flavors/ld64.lld" --version
check "tf-lld-no-macho" "ld64.lld fails: Mach-O linker not available" \
    fails_with fl-macho 'the Mach-O (ld64.lld) linker is not available'
run fl-coff "$W/flavors/lld-link" /version
check "tf-lld-no-coff" "lld-link fails: COFF linker not available" \
    fails_with fl-coff 'the COFF (lld-link) linker is not available'
run fl-wasm "$W/flavors/wasm-ld" --version
check "tf-lld-no-wasm" "wasm-ld fails: WebAssembly linker not available" \
    fails_with fl-wasm 'the WebAssembly (wasm-ld) linker is not available'
run fl-darwin "$B/lld" -flavor darwin --version
check "tf-lld-flavor-darwin" "lld -flavor darwin fails with the diagnostic" \
    fails_with fl-darwin 'Mach-O (ld64.lld) linker is not available'
run fl-mingw "$LLD" -m i386pep --version
check "tf-lld-no-mingw" "ld.lld -m i386pep fails: MinGW linker not available" \
    fails_with fl-mingw 'the MinGW .* linker is not available'
run fl-generic "$B/lld" --version
check "tf-lld-generic-name-fails" "lld under its own name fails" bad fl-generic
run fl-bogus "$B/lld" -flavor bogus --version
check "tf-lld-invalid-flavor" "lld -flavor bogus fails" bad fl-bogus
# No permissive stub: only the ELF driver is linked in.
"$NM" -C "$B/lld" > "$O/lld-syms.out" 2>&1
check "tf-lld-elf-driver-only" "lld links lld::elf::link and no other driver" \
    eval 'has "$O/lld-syms.out" " lld::elf::link(" &&
    hasnt "$O/lld-syms.out" " lld::\(coff\|macho\|mingw\|wasm\)::link("'

# --- LLD: links ------------------------------------------------------------

run l-rel "$LLD" -r "$F/a.o" "$F/b.o" -o "$W/r.o"
"$RE" -h "$W/r.o" > "$O/r-h.out" 2>&1
check "tf-lld-relocatable" "-r gives a relocatable object" \
    eval 'ok l-rel && has "$O/r-h.out" "Type:  *REL (Relocatable file)"'
run l-static "$LLD" -static -e _start "$F/a.o" "$F/b.o" -o "$W/s.out"
"$RE" -h -l -d "$W/s.out" > "$O/s-hld.out" 2>&1
check "tf-lld-static" "static link: EXEC, no interpreter, no dynamic section" \
    eval 'ok l-static && has "$O/s-hld.out" "Type:  *EXEC (Executable file)" &&
    hasnt "$O/s-hld.out" "INTERP" && hasnt "$O/s-hld.out" "DYNAMIC" &&
    hasnt "$O/s-hld.out" "Dynamic section"'
check "tf-lld-amd64-class" "amd64: ELFCLASS64, EM_X86_64, little endian" \
    eval 'has "$O/s-hld.out" "Class:  *ELF64" &&
    has "$O/s-hld.out" "Machine:  *Advanced Micro Devices X86-64" &&
    has "$O/s-hld.out" "little endian"'
check "tf-lld-amd64-page-align" "amd64: PT_LOAD aligned to 4 KiB pages" \
    same "$("$RE" -l -W "$W/s.out" | awk '$1 == "LOAD" { print $NF }' |
    sort -u)" 0x1000
"$RE" -r "$F/a.o" > "$O/a-r.out" 2>&1
check "tf-lld-amd64-relocs" "amd64 object: R_X86_64_PLT32 and R_X86_64_PC32" \
    eval 'has "$O/a-r.out" "R_X86_64_PLT32 .* f - 4" &&
    has "$O/a-r.out" "R_X86_64_PC32 .* g - 4"'
# Every relocation of a.o is resolved in s.out: the call of f targets f.
"$B/llvm-objdump" -d --no-show-raw-insn "$W/s.out" > "$O/s-d.out" 2>&1
fa=$("$NM" "$W/s.out" | awk '$3 == "f" { sub(/^0+/, "", $1); print $1 }')
check "tf-lld-call-resolved" "the call of f in _start targets f" \
    has "$O/s-d.out" "call.*0x$fa <f>"

run l-pie "$LLD" -pie --dynamic-linker=/usr/lib/amd64/ld.so.1 -e _start \
    "$F/apie.o" "$F/bpie.o" -o "$W/p.out"
"$RE" -h -l -d "$W/p.out" > "$O/p-hld.out" 2>&1
check "tf-lld-pie" "PIE: DYN with interpreter and DF_1_PIE" \
    eval 'ok l-pie && has "$O/p-hld.out" "Type:  *DYN (Shared object file)" &&
    has "$O/p-hld.out" "program interpreter: /usr/lib/amd64/ld.so.1" &&
    has "$O/p-hld.out" "(FLAGS_1) .*PIE"'

run l-shared "$LLD" -shared -soname libx.so.1 "$F/vis.o" -o "$W/libx.so"
"$RE" -h -d --dyn-syms "$W/libx.so" > "$O/x-hd.out" 2>&1
check "tf-lld-shared" "shared object: DYN with SONAME" \
    eval 'ok l-shared && has "$O/x-hd.out" "Type:  *DYN (Shared object file)" &&
    has "$O/x-hd.out" "(SONAME) .*Library soname: \[libx.so.1\]"'
check "tf-lld-visibility" "hidden is local, protected and default exported" \
    eval 'has "$O/x-hd.out" "PROTECTED .* prot$" &&
    has "$O/x-hd.out" "DEFAULT .* f$" && hasnt "$O/x-hd.out" " hid$"'

run l-dyn "$LLD" -pie --dynamic-linker=/usr/lib/amd64/ld.so.1 -e _start \
    -z relro -z now "$F/dyn.o" "$W/libx.so" -o "$W/d.out"
"$RE" -d -r -l -W --dyn-syms "$W/d.out" > "$O/d-all.out" 2>&1
check "tf-lld-dynamic-link" "dynamic link: NEEDED libx.so.1, undefined f, g2" \
    eval 'ok l-dyn && has "$O/d-all.out" "(NEEDED) .*\[libx.so.1\]" &&
    has "$O/d-all.out" "UND f$" && has "$O/d-all.out" "UND g2$"'
check "tf-lld-dynamic-relocs" "dynamic relocations: R_X86_64_JUMP_SLOT for f" \
    has "$O/d-all.out" "R_X86_64_JUMP_SLOT .* f + 0"
check "tf-lld-relro-now" "-z relro -z now: PT_GNU_RELRO and BIND_NOW" \
    eval 'same "$(segs "$W/d.out" GNU_RELRO)" 1 &&
    has "$O/d-all.out" "(FLAGS) .*BIND_NOW"'
run l-norelro "$LLD" -pie --dynamic-linker=/usr/lib/amd64/ld.so.1 \
    -e _start -z norelro "$F/dyn.o" "$W/libx.so" -o "$W/d2.out"
check "tf-lld-norelro" "-z norelro: no PT_GNU_RELRO" \
    eval 'ok l-norelro && same "$(segs "$W/d2.out" GNU_RELRO)" 0'

"$B/llvm-ar" rcs "$W/libb.a" "$F/b.o" &&
    "$B/llvm-ar" rcs "$W/libu.a" "$F/u.o"
run l-ar "$LLD" -static -e _start "$F/a.o" "$W/libb.a" "$W/libu.a" \
    -o "$W/ar.out"
"$NM" "$W/ar.out" > "$O/ar-nm.out" 2>&1
check "tf-lld-archives" "archives: needed member linked, unneeded member not" \
    eval 'ok l-ar && has "$O/ar-nm.out" " T f$" &&
    hasnt "$O/ar-nm.out" "unused_member"'

"$NM" "$W/s.out" > "$O/s-nm.out" 2>&1
run l-strong "$LLD" -static -e _start "$F/a.o" "$F/b.o" "$F/c.o" \
    -o "$W/strong.out"
"$NM" "$W/strong.out" > "$O/strong-nm.out" 2>&1
check "tf-lld-weak-strong" "a strong definition overrides a weak one" \
    eval 'has "$O/s-nm.out" " W w$" && ok l-strong &&
    has "$O/strong-nm.out" " T w$"'
check "tf-lld-weak-undefined" "an undefined weak symbol stays undefined" \
    has "$O/s-nm.out" " w wu$"
run l-undef "$LLD" -static -e _start "$F/a.o" -o "$W/undef.out"
check "tf-lld-undefined" "an undefined symbol is diagnosed, status nonzero" \
    eval 'fails_with l-undef "undefined symbol: f" && test ! -e "$W/undef.out"'
run l-dup "$LLD" -static -e _start "$F/a.o" "$F/b.o" "$F/b.o" -o "$W/dup.out"
check "tf-lld-duplicate" "a duplicate symbol is diagnosed, status nonzero" \
    fails_with l-dup "duplicate symbol: f"

run l-sec "$LLD" -static -e _start "$F/sec.o" -o "$W/sec.out"
sa=$(sect "$W/sec.out" .andromeda 3)
check "tf-lld-section-alignment" "custom section kept with 64-byte alignment" \
    eval 'ok l-sec && same "$(sect "$W/sec.out" .andromeda NF)" 64 &&
    test -n "$sa" && test $((0x$sa % 64)) -eq 0'
run l-gc "$LLD" -static -e _start --gc-sections "$F/gc.o" -o "$W/gc.out"
run l-nogc "$LLD" -static -e _start "$F/gc.o" -o "$W/nogc.out"
"$NM" "$W/gc.out" > "$O/gc-nm.out" 2>&1
"$NM" "$W/nogc.out" > "$O/nogc-nm.out" 2>&1
check "tf-lld-gc-sections" "--gc-sections removes an unreferenced function" \
    eval 'ok l-gc && ok l-nogc && has "$O/gc-nm.out" " T live$" &&
    hasnt "$O/gc-nm.out" " dead$" && has "$O/nogc-nm.out" " T dead$"'

run l-vs "$LLD" -shared --version-script="$F/vs.map" "$F/vis.o" \
    -o "$W/libv.so"
"$RE" --dyn-syms -V "$W/libv.so" > "$O/v-sym.out" 2>&1
check "tf-lld-version-script" "version script: f@@V1 exported, g2 local" \
    eval 'ok l-vs && has "$O/v-sym.out" " f@@V1$" &&
    hasnt "$O/v-sym.out" " g2\(@\|$\)" && has "$O/v-sym.out" "Name: V1$"'
run l-ls "$LLD" -static -e _start -T "$F/ls.lds" "$F/a.o" "$F/b.o" \
    -o "$W/ls.out"
check "tf-lld-linker-script" "linker script places .text at 0x200000" \
    eval 'ok l-ls && same "$(sect "$W/ls.out" .text 3)" 0000000000200000'

run l-tls "$LLD" -static -e _start "$F/tls.o" -o "$W/tls.out"
"$RE" -r "$F/tls.o" > "$O/tls-r.out" 2>&1
check "tf-lld-tls" "TLS: R_X86_64_TPOFF32 resolved, PT_TLS and .tdata/.tbss" \
    eval 'ok l-tls && has "$O/tls-r.out" "R_X86_64_TPOFF32" &&
    same "$(segs "$W/tls.out" TLS)" 1 &&
    test -n "$(sect "$W/tls.out" .tdata 3)" &&
    test -n "$(sect "$W/tls.out" .tbss 3)"'
check "tf-lld-program-headers" "program headers: PHDR, LOAD and GNU_STACK" \
    eval 'test "$(segs "$W/p.out" PHDR)" -eq 1 &&
    test "$(segs "$W/p.out" LOAD)" -ge 2 &&
    test "$(segs "$W/p.out" GNU_STACK)" -eq 1'
run l-noexec "$LLD" -static -e _start -z noexecstack "$F/a.o" "$F/b.o" \
    -o "$W/nx.out"
run l-exec "$LLD" -static -e _start -z execstack "$F/a.o" "$F/b.o" \
    -o "$W/x.out"
check "tf-lld-noexec-stack" "GNU_STACK is RW by default and with noexecstack" \
    eval 'ok l-noexec && same "$(seg "$W/nx.out" GNU_STACK)" RW &&
    same "$(seg "$W/s.out" GNU_STACK)" RW'
check "tf-lld-execstack" "-z execstack makes GNU_STACK RWE" \
    eval 'ok l-exec && same "$(seg "$W/x.out" GNU_STACK)" RWE'
run l-bid "$LLD" -static -e _start --build-id=sha1 "$F/a.o" "$F/b.o" \
    -o "$W/bid.out"
"$RE" -n "$W/bid.out" > "$O/bid-n.out" 2>&1
check "tf-lld-build-id" "--build-id=sha1: a 20-byte NT_GNU_BUILD_ID note" \
    eval 'ok l-bid && has "$O/bid-n.out" "Build ID: [0-9a-f]\{40\}$"'
"$RE" -n "$W/s.out" > "$O/s-n.out" 2>&1
check "tf-lld-no-build-id" "no build-id note unless requested" \
    hasnt "$O/s-n.out" "Build ID"
run l-dbg "$LLD" -static -e _start "$F/entry.o" "$F/dbg.o" -o "$W/dbg.out"
run l-dbgv "$B/llvm-dwarfdump" --verify "$W/dbg.out"
run l-sdbg "$LLD" -static -e _start --strip-debug "$F/entry.o" "$F/dbg.o" \
    -o "$W/dbgs.out"
check "tf-lld-debug-info" "debug info kept and valid; --strip-debug drops it" \
    eval 'ok l-dbg && test -n "$(sect "$W/dbg.out" .debug_info 3)" &&
    ok l-dbgv && ok l-sdbg && test -z "$(sect "$W/dbgs.out" .debug_info 3)"'

# AArch64 and AMDGPU: the ELF linker for the other retained targets.
run l-a64 "$LLD" -static -e _start "$F/a64.o" "$F/b64.o" -o "$W/a64.out"
"$RE" -h "$W/a64.out" > "$O/a64-h.out" 2>&1
"$RE" -r "$F/a64.o" > "$O/a64-r.out" 2>&1
check "tf-lld-aarch64" "AArch64: ELF64 EM_AARCH64 executable from CALL26" \
    eval 'ok l-a64 && has "$O/a64-h.out" "Machine:  *AArch64" &&
    has "$O/a64-h.out" "Class:  *ELF64" &&
    has "$O/a64-r.out" "R_AARCH64_CALL26 .* f + 0"'
printf 'int amd_f(int x) { return x * 2; }\n' > "$F/amd.c"
"$CLANG" --target=amdgcn-amd-amdhsa -mcpu=gfx900 -O1 -c "$F/amd.c" \
    -o "$F/amd.o" > "$O/amd-cc.out" 2>&1
run l-amd "$LLD" -shared "$F/amd.o" -o "$W/amd.so"
"$RE" -h "$W/amd.so" > "$O/amd-h.out" 2>&1
check "tf-lld-amdgpu" "AMDGPU: ELF64 EM_AMDGPU HSA shared code object" \
    eval 'ok l-amd && has "$O/amd-h.out" "Machine:  *EM_AMDGPU" &&
    has "$O/amd-h.out" "OS/ABI:  *AMDGPU - HSA" &&
    has "$O/amd-h.out" "Type:  *DYN"'

# --- archive and object utilities ------------------------------------------

AR=$B/llvm-ar
mkdir -p "$W/ar"
run ar-c "$AR" rc "$W/ar/t.a" "$F/b.o" "$F/c.o" "$F/u.o"
run ar-t "$AR" t "$W/ar/t.a"
check "tf-ar-create-list" "llvm-ar rc creates; t lists members in order" \
    eval 'ok ar-c && ok ar-t && same "$(tr "\n" " " < "$O/ar-t.out")" \
    "b.o c.o u.o "'
(cd "$W/ar" && "$AR" x t.a c.o) > "$O/ar-x.out" 2>&1
check "tf-ar-extract" "llvm-ar x extracts a member byte for byte" \
    cmp -s "$W/ar/c.o" "$F/c.o"
cp "$F/a.o" "$W/ar/b.o"
(cd "$W/ar" && "$AR" r t.a b.o && "$AR" x t.a b.o && mv b.o b2.o) \
    > "$O/ar-r.out" 2>&1
check "tf-ar-replace" "llvm-ar r replaces a member in place" \
    eval 'cmp -s "$W/ar/b2.o" "$F/a.o" &&
    same "$("$AR" t "$W/ar/t.a" | tr "\n" " ")" "b.o c.o u.o "'
run ar-d "$AR" d "$W/ar/t.a" u.o
check "tf-ar-delete" "llvm-ar d deletes a member" \
    eval 'ok ar-d && same "$("$AR" t "$W/ar/t.a" | tr "\n" " ")" "b.o c.o "'
"$AR" rcS "$W/ar/noidx.a" "$F/b.o"
"$NM" --print-armap "$W/ar/noidx.a" > "$O/armap0.out" 2>&1
run ranlib "$B/llvm-ranlib" "$W/ar/noidx.a"
"$NM" --print-armap "$W/ar/noidx.a" > "$O/armap1.out" 2>&1
check "tf-ranlib-index" "llvm-ranlib adds the symbol index" \
    eval 'hasnt "$O/armap0.out" "^f in b.o" && ok ranlib &&
    has "$O/armap1.out" "^f in b.o"'
"$AR" rcD "$W/ar/d1.a" "$F/b.o" "$F/c.o"
sleep 1
touch "$F/b.o"
"$AR" rcD "$W/ar/d2.a" "$F/b.o" "$F/c.o"
"$AR" tv "$W/ar/d1.a" > "$O/ar-tv.out" 2>&1
check "tf-ar-deterministic" "llvm-ar D: identical archives, zero dates" \
    eval 'cmp -s "$W/ar/d1.a" "$W/ar/d2.a" &&
    has "$O/ar-tv.out" " 0/0 .* Jan  1 00:00 1970 b.o$"'
# Two different members with the same base name (x.o from two directories).
mkdir -p "$F/d1" "$F/d2" "$W/ar/n1" "$W/ar/n2"
printf 'int dup_one(void) { return 1; }\n' > "$F/d1/x.c"
printf 'int dup_two(void) { return 2; }\n' > "$F/d2/x.c"
printf 'extern int dup_one(void), dup_two(void);\n%s\n' \
    'void _start(void) { for (;;) (void)(dup_one() + dup_two()); }' \
    > "$F/dupuse.c"
cc "$X64" d1/x.o d1/x.c -fno-pic && cc "$X64" d2/x.o d2/x.c -fno-pic &&
    cc "$X64" dupuse.o dupuse.c -fno-pic
run ar-dup "$AR" rcs "$W/ar/dup.a" "$F/d1/x.o" "$F/d2/x.o"
run ar-dup-t "$AR" t "$W/ar/dup.a"
(cd "$W/ar/n1" && "$AR" xN 1 ../dup.a x.o) > "$O/ar-n1.out" 2>&1
(cd "$W/ar/n2" && "$AR" xN 2 ../dup.a x.o) > "$O/ar-n2.out" 2>&1
check "tf-ar-duplicate-basename" \
    "same-name members are both kept and extracted by instance (N)" \
    eval 'ok ar-dup && ok ar-dup-t &&
    same "$(tr "\n" " " < "$O/ar-dup-t.out")" "x.o x.o " &&
    cmp -s "$W/ar/n1/x.o" "$F/d1/x.o" && cmp -s "$W/ar/n2/x.o" "$F/d2/x.o"'
"$NM" --print-armap "$W/ar/dup.a" > "$O/dup-armap.out" 2>&1
run l-dupar "$LLD" -static -e _start "$F/dupuse.o" "$W/ar/dup.a" \
    -o "$W/dupar.out"
"$NM" "$W/dupar.out" > "$O/dupar-nm.out" 2>&1
check "tf-ar-duplicate-basename-lld" \
    "LLD links both same-name members through the index" \
    eval 'has "$O/dup-armap.out" "^dup_one in x.o" &&
    has "$O/dup-armap.out" "^dup_two in x.o" && ok l-dupar &&
    has "$O/dupar-nm.out" " T dup_one$" &&
    has "$O/dupar-nm.out" " T dup_two$"'

run nm-a "$NM" "$F/a.o"
check "tf-nm-types" "llvm-nm symbol types: T D B R U W w" \
    eval 'okhas nm-a " T _start$" && has "$O/nm-a.out" " D g$" &&
    has "$O/nm-a.out" " B bss_buf$" && has "$O/nm-a.out" " R banner$" &&
    has "$O/nm-a.out" " U f$" && has "$O/nm-a.out" " W w$" &&
    has "$O/nm-a.out" " w wu$"'
run nm-u "$NM" -u "$F/a.o"
check "tf-nm-undefined" "llvm-nm -u lists only undefined symbols" \
    same "$(awk "{ print \$NF }" "$O/nm-u.out" | tr "\n" " ")" "f wu "
run nm-c "$NM" -C "$F/cxx.o"
check "tf-nm-demangle" "llvm-nm -C demangles C++ symbols" \
    okhas nm-c " T foo::bar(int)$"

run od-d "$B/llvm-objdump" -d "$F/b.o"
check "tf-objdump-disassemble" "llvm-objdump -d: f is lea 1(%rdi), ret" \
    eval 'okhas od-d "<f>:" &&
    has "$O/od-d.out" "leal[[:space:]]0x1(%rdi), %eax" &&
    has "$O/od-d.out" "retq"'
run od-r "$B/llvm-objdump" -r "$F/a.o"
check "tf-objdump-relocs" "llvm-objdump -r lists the relocations" \
    eval 'okhas od-r "R_X86_64_PLT32 *f-0x4"'
run od-h "$B/llvm-objdump" -h "$W/sec.out"
check "tf-objdump-headers" "llvm-objdump -h lists the sections" \
    eval 'okhas od-h " \.andromeda "'
run od-a64 "$B/llvm-objdump" -d "$F/b64.o"
check "tf-objdump-aarch64" "llvm-objdump -d disassembles AArch64" \
    eval 'okhas od-a64 "add[[:space:]]w0, w0, #0x1" &&
    has "$O/od-a64.out" "[[:space:]]ret$"'

OC=$B/llvm-objcopy
run oc-sd "$OC" --strip-debug "$F/dbg.o" "$W/dbg-sd.o"
check "tf-objcopy-strip-debug" "llvm-objcopy --strip-debug removes .debug_*" \
    eval 'ok oc-sd && test -n "$(sect "$F/dbg.o" .debug_info 3)" &&
    test -z "$(sect "$W/dbg-sd.o" .debug_info 3)" &&
    "$NM" "$W/dbg-sd.o" | grep -q " T dbg_add$"'
printf 'ANDROMEDA-SECTION-PAYLOAD\n' > "$W/payload"
run oc-add "$OC" --add-section .apayload="$W/payload" "$F/b.o" "$W/b-add.o"
run oc-dump "$OC" --dump-section .apayload="$W/payload.out" "$W/b-add.o" \
    "$W/b-add2.o"
check "tf-objcopy-add-dump" "llvm-objcopy --add-section/--dump-section" \
    eval 'ok oc-add && ok oc-dump && cmp -s "$W/payload" "$W/payload.out"'
run oc-ren "$OC" --rename-section .andromeda=.renamed "$W/sec.out" \
    "$W/sec-ren.out"
check "tf-objcopy-rename" "llvm-objcopy --rename-section" \
    eval 'ok oc-ren && test -n "$(sect "$W/sec-ren.out" .renamed 3)" &&
    test -z "$(sect "$W/sec-ren.out" .andromeda 3)"'
run oc-bin "$OC" -O binary --only-section=.andromeda "$W/sec.out" \
    "$W/sec.bin"
check "tf-objcopy-binary" "llvm-objcopy -O binary: the section's bytes" \
    eval 'ok oc-bin && same "$(od -An -tx1 "$W/sec.bin" | tr -d " \n")" \
    "01000000020000000000000000000000"'
# Debug information split off and stripped, as a separate debug file.
run oc-okd "$OC" --only-keep-debug "$F/dbg.o" "$W/dbg.debug"
run oc-gdl "$OC" --strip-debug --add-gnu-debuglink="$W/dbg.debug" \
    "$F/dbg.o" "$W/dbg-split.o"
run oc-okd-dd "$B/llvm-dwarfdump" --debug-info "$W/dbg.debug"
check "tf-objcopy-split-debug" \
    "--only-keep-debug keeps the DWARF; --add-gnu-debuglink names it" \
    eval 'ok oc-okd && ok oc-gdl && okhas oc-okd-dd "DW_AT_name.*dbg_add" &&
    test -n "$(sect "$W/dbg-split.o" .gnu_debuglink 3)" &&
    test -z "$(sect "$W/dbg-split.o" .debug_info 3)"'
run oc-rm "$OC" --remove-section=.comment "$F/a.o" "$W/a-rm.o"
check "tf-objcopy-remove-section" "llvm-objcopy --remove-section" \
    eval 'ok oc-rm && test -n "$(sect "$F/a.o" .comment 3)" &&
    test -z "$(sect "$W/a-rm.o" .comment 3)" &&
    test -n "$(sect "$W/a-rm.o" .text 3)"'
# Unneeded-symbol stripping of an object keeps its relocations and its
# global symbols; the result still links.
"$RE" -r -W "$F/a.o" | awk '/R_X86_64/ { print $3, $5 }' > "$O/a-rel0.out"
run oc-su "$OC" --strip-unneeded "$F/a.o" "$W/a-su.o"
"$RE" -r -W "$W/a-su.o" | awk '/R_X86_64/ { print $3, $5 }' \
    > "$O/a-rel1.out"
"$NM" "$W/a-su.o" > "$O/a-su-nm.out" 2>&1
run l-su "$LLD" -static -e _start "$W/a-su.o" "$F/b.o" -o "$W/su.out"
check "tf-objcopy-strip-unneeded" \
    "--strip-unneeded keeps relocations and globals; the object links" \
    eval 'ok oc-su && test -s "$O/a-rel0.out" &&
    cmp -s "$O/a-rel0.out" "$O/a-rel1.out" &&
    has "$O/a-su-nm.out" " T _start$" && has "$O/a-su-nm.out" " U f$" &&
    ok l-su'
run oc-sa "$OC" --strip-all "$W/s.out" "$W/s-sa.out"
"$RE" -l -W "$W/s.out" | awk '$1 == "LOAD"' > "$O/s-load0.out"
"$RE" -l -W "$W/s-sa.out" | awk '$1 == "LOAD"' > "$O/s-load1.out"
check "tf-objcopy-strip-all" \
    "--strip-all on an executable: no .symtab, same PT_LOAD segments" \
    eval 'ok oc-sa && test -z "$(sect "$W/s-sa.out" .symtab 3)" &&
    test -s "$O/s-load0.out" && cmp -s "$O/s-load0.out" "$O/s-load1.out"'
cp "$W/s.out" "$W/s-strip.out"
run strip "$B/llvm-strip" "$W/s-strip.out"
"$NM" "$W/s-strip.out" > "$O/strip-nm.out" 2>&1
check "tf-strip" "llvm-strip removes the symbol table" \
    eval 'ok strip && test -z "$(sect "$W/s-strip.out" .symtab 3)" &&
    has "$O/strip-nm.out" "no symbols"'

run re-h "$RE" -h "$F/a.o"
run ro-h "$B/llvm-readobj" --file-headers "$F/a.o"
check "tf-readelf-readobj" "llvm-readelf and llvm-readobj file headers" \
    eval 'okhas re-h "Type:  *REL (Relocatable file)" &&
    okhas ro-h "Machine: EM_X86_64 (0x3E)" &&
    has "$O/ro-h.out" "Class: 64-bit (0x2)"'
# Cross-check against the host's objdump (a different LLVM release):
# the same section names, in the same order.
if /usr/bin/objdump -h "$W/sec.out" > "$O/hostod.out" 2>&1 ||
    objdump -h "$W/sec.out" > "$O/hostod.out" 2>&1; then
	check "tf-readelf-host-crosscheck" \
	    "section list agrees with the host objdump" \
	    same "$(awk '$1 ~ /^[0-9]+$/ && $2 != "" { print $2 }' \
	    "$O/hostod.out" | tr "\n" " ")" \
	    "$(awk '$1 ~ /^[0-9]+$/ && $2 != "" { print $2 }' \
	    "$O/od-h.out" | tr "\n" " ")"
else
	result NOT_RUN "tf-readelf-host-crosscheck" \
	    "section list agrees with the host objdump (no host objdump)"
fi
run size "$B/llvm-size" "$W/s.out"
run size-a "$B/llvm-size" -A "$W/s.out"
check "tf-size" "llvm-size: bss holds the 4 KiB buffer" \
    eval 'ok size && test "$(awk "NR == 2 { print \$3 }" "$O/size.out")" \
    -ge 4096 && okhas size-a "^\.bss *4096 "'
run strings "$B/llvm-strings" "$W/s.out"
run strings-n "$B/llvm-strings" -n 30 "$W/s.out"
check "tf-strings" "llvm-strings finds the fixture string; -n filters" \
    eval 'okhas strings "^ANDROMEDA_FIXTURE_STRING$" &&
    ok strings-n && hasnt "$O/strings-n.out" "ANDROMEDA_FIXTURE_STRING"'

# --- symbolization and debug information -----------------------------------

da=$("$NM" "$W/dbg.out" | awk '$3 == "dbg_add" { print $1 }')
run sym "$B/llvm-symbolizer" --obj="$W/dbg.out" "0x$da"
# The line of dbg_add's first address in the line table (llvm-dwarfdump).
dl=$("$B/llvm-dwarfdump" --debug-line "$W/dbg.out" |
    awk -v a="$da" '$1 ~ /^0x/ { x = $1; sub(/^0x/, "", x)
    if (x == a) { print $2; exit } }')
check "tf-symbolizer" "llvm-symbolizer: dbg_add at its line-table line" \
    eval 'test -n "$dl" && okhas sym "^dbg_add$" &&
    has "$O/sym.out" "/dbg.c:$dl:0$"'
ret=$("$B/llvm-dwarfdump" --debug-line "$W/dbg.out" |
    awk '$2 == 3 && $1 ~ /^0x/ { print $1; exit }')
run a2l "$B/llvm-addr2line" -f -e "$W/dbg.out" "$ret"
check "tf-addr2line" "llvm-addr2line: the return statement is dbg.c:3" \
    eval 'test -n "$ret" && okhas a2l "^dbg_add$" &&
    has "$O/a2l.out" "/dbg.c:3"'
run dwd "$B/llvm-dwarfdump" --debug-info "$F/dbg.o"
check "tf-dwarfdump" "llvm-dwarfdump: subprogram dbg_add with parameters" \
    eval 'okhas dwd "DW_TAG_subprogram" &&
    has "$O/dwd.out" "DW_AT_name	(\"dbg_add\")" &&
    test "$(grep -c DW_TAG_formal_parameter "$O/dwd.out")" -eq 2'
run dwv "$B/llvm-dwarfdump" --verify "$F/dbg.o"
check "tf-dwarfdump-verify" "llvm-dwarfdump --verify accepts the object" \
    okhas dwv "No errors."
run cxf "$B/llvm-cxxfilt" _ZN3foo3barEi not_mangled
check "tf-cxxfilt" "llvm-cxxfilt demangles, passes other names through" \
    same "$(cat "$O/cxf.out" | tr "\n" "|")" "foo::bar(int)|not_mangled|"

# --- IR and machine code ---------------------------------------------------

cat > "$F/m.ll" <<'EOF'
define i32 @addz(i32 %x) {
  %r = add i32 %x, 0
  ret i32 %r
}

define i32 @k() {
  %a = mul i32 6, 7
  ret i32 %a
}
EOF
cat > "$F/n.ll" <<'EOF'
declare i32 @addz(i32)

define i32 @user(i32 %y) {
  %r = call i32 @addz(i32 %y)
  ret i32 %r
}
EOF
printf 'define i32 @bad() {\n  ret i64 0\n}\n' > "$F/bad.ll"
run as "$B/llvm-as" "$F/m.ll" -o "$W/m.bc"
run dis "$B/llvm-dis" "$W/m.bc" -o "$W/m2.ll"
run as2 "$B/llvm-as" "$W/m2.ll" -o "$W/m2.bc"
check "tf-as-dis-roundtrip" "llvm-as/llvm-dis round trip is stable" \
    eval 'ok as && ok dis && ok as2 && cmp -s "$W/m.bc" "$W/m2.bc" &&
    has "$W/m2.ll" "define i32 @addz(i32 %x)"'
run as-bad "$B/llvm-as" "$F/bad.ll" -o "$W/bad.bc"
check "tf-as-invalid" "llvm-as rejects invalid IR" \
    fails_with as-bad "error:"
"$B/llvm-as" "$F/n.ll" -o "$W/n.bc"
run link "$B/llvm-link" "$W/m.bc" "$W/n.bc" -o "$W/mn.bc"
"$B/llvm-dis" "$W/mn.bc" -o "$W/mn.ll" 2>/dev/null
check "tf-llvm-link" "llvm-link resolves the declaration" \
    eval 'ok link && has "$W/mn.ll" "^define i32 @user" &&
    has "$W/mn.ll" "^define i32 @addz" && hasnt "$W/mn.ll" "^declare"'
run link-dup "$B/llvm-link" "$W/m.bc" "$W/m.bc" -o "$W/mm.bc"
check "tf-llvm-link-duplicate" "llvm-link rejects a duplicate definition" \
    fails_with link-dup "symbol multiply defined"
run opt "$B/opt" -S -passes=instcombine "$F/m.ll" -o "$W/m-opt.ll"
check "tf-opt-instcombine" "opt instcombine folds add 0 and mul 6, 7" \
    eval 'ok opt && hasnt "$W/m-opt.ll" "add i32" &&
    has "$W/m-opt.ll" "ret i32 %x" && has "$W/m-opt.ll" "ret i32 42"'
run opt-bad "$B/opt" -passes=verify "$F/bad.ll" -o /dev/null
check "tf-opt-invalid" "opt rejects invalid IR" bad opt-bad
run llc-x "$B/llc" -mtriple=x86_64-pc-solaris2.11 -O2 "$F/m.ll" \
    -o "$W/m.s"
check "tf-llc-x86" "llc x86-64: addz is a movl/retq" \
    eval 'ok llc-x && has "$W/m.s" "^addz:" &&
    has "$W/m.s" "movl	\$42, %eax"'
run llc-o "$B/llc" -mtriple=aarch64-unknown-linux-gnu -filetype=obj \
    "$F/m.ll" -o "$W/m64.o"
"$RE" -h "$W/m64.o" > "$O/m64-h.out" 2>&1
check "tf-llc-aarch64-obj" "llc AArch64 -filetype=obj writes an ELF object" \
    eval 'ok llc-o && has "$O/m64-h.out" "Machine:  *AArch64"'
run llc-amd "$B/llc" -mtriple=amdgcn-amd-amdhsa -mcpu=gfx900 "$F/m.ll" \
    -o "$W/mamd.s"
check "tf-llc-amdgpu" "llc AMDGPU emits GCN assembly" \
    eval 'ok llc-amd && has "$W/mamd.s" "s_setpc_b64"'
printf 'movl $1, %%eax\nret\n' > "$F/x.s"
run mc-enc "$B/llvm-mc" -triple=x86_64-pc-solaris2.11 --show-encoding \
    "$F/x.s"
check "tf-mc-encode" "llvm-mc encodes movl \$1, %eax and ret" \
    eval 'okhas mc-enc "encoding: \[0xb8,0x01,0x00,0x00,0x00\]" &&
    has "$O/mc-enc.out" "encoding: \[0xc3\]"'
run mc-obj "$B/llvm-mc" -triple=x86_64-pc-solaris2.11 -filetype=obj \
    "$F/x.s" -o "$W/x.o"
run mc-od "$B/llvm-objdump" -d "$W/x.o"
check "tf-mc-object" "llvm-mc -filetype=obj: an object llvm-objdump reads" \
    eval 'ok mc-obj &&
    okhas mc-od "b8 01 00 00 00[[:space:]]*movl[[:space:]]*\$0x1, %eax"'
echo '0xc0 0x03 0x5f 0xd6' > "$F/a64.txt"
run mc-dis "$B/llvm-mc" -triple=aarch64 --disassemble "$F/a64.txt"
check "tf-mc-disassemble" "llvm-mc --disassemble: AArch64 ret" \
    okhas mc-dis "	ret$"
printf 'bogus_instruction %%eax\n' > "$F/bad.s"
run mc-bad "$B/llvm-mc" -triple=x86_64-pc-solaris2.11 -filetype=obj \
    "$F/bad.s" -o "$W/bad.o"
check "tf-mc-invalid" "llvm-mc rejects an invalid instruction" \
    fails_with mc-bad "error: invalid instruction mnemonic"

# --- profiling and coverage (no profiling runtime) -------------------------

cat > "$W/p1.proftext" <<'EOF'
# IR level Instrumentation Flag
:ir
foo
# Func Hash:
1111
# Num Counters:
2
# Counter Values:
10
3
EOF
sed 's/^10$/5/' "$W/p1.proftext" > "$W/p2.proftext"
run pd-m "$B/llvm-profdata" merge "$W/p1.proftext" "$W/p2.proftext" \
    -o "$W/p.profdata"
run pd-s "$B/llvm-profdata" show --all-functions --counts "$W/p.profdata"
check "tf-profdata-merge-show" "llvm-profdata merge sums counters (10+5, 3+3)" \
    eval 'ok pd-m && okhas pd-s "Block counts: \[15, 6\]" &&
    has "$O/pd-s.out" "Total functions: 1"'
run pd-t "$B/llvm-profdata" merge --text "$W/p.profdata" -o "$W/p.text"
check "tf-profdata-text" "llvm-profdata --text writes the merged profile" \
    eval 'ok pd-t && has "$W/p.text" "^foo$" && has "$W/p.text" "^15$"'
printf 'not a profile\n' > "$W/bad.proftext"
run pd-bad "$B/llvm-profdata" merge "$W/bad.proftext" -o "$W/bad.profdata"
check "tf-profdata-invalid" "llvm-profdata rejects malformed input" \
    bad pd-bad

# Coverage: the counters of a frontend-instrumented object.  The profile
# is written as text with the function hash taken from the object's
# __llvm_prf_data record (NameRef, then FuncHash, both 64-bit little
# endian), so no instrumented program is run.
cat > "$F/cov.c" <<'EOF'
int covf(int x)
{
	if (x > 0)
		return 1;
	return 0;
}
EOF
"$CLANG" "$X64" -O0 -fprofile-instr-generate -fcoverage-mapping \
    -c "$F/cov.c" -o "$F/cov.o" > "$O/cov-cc.out" 2>&1
hash=$("$B/llvm-objcopy" --dump-section __llvm_prf_data="$W/prfdata" \
    "$F/cov.o" "$W/cov-tmp.o" 2>/dev/null &&
    od -An -tx1 -j 8 -N 8 "$W/prfdata" |
    awk '{ for (i = NF; i >= 1; i--) h = h $i } END { print h }')
if [ -n "$hash" ]; then
	{
		echo covf
		printf '0x%s\n' "$hash"
		echo 2
		echo 7
		echo 4
	} > "$W/cov.proftext"
	run cov-pd "$B/llvm-profdata" merge "$W/cov.proftext" \
	    -o "$W/cov.profdata"
	run cov-show "$B/llvm-cov" show "$F/cov.o" \
	    -instr-profile="$W/cov.profdata"
	run cov-rep "$B/llvm-cov" report "$F/cov.o" \
	    -instr-profile="$W/cov.profdata"
	check "tf-cov-show" "llvm-cov show: counts 7 (entry), 4 (then)" \
	    eval 'ok cov-pd && ok cov-show &&
	    has "$O/cov-show.out" "^ *2| *7|{$" &&
	    has "$O/cov-show.out" "^ *4| *4|[[:space:]]*return 1;$" &&
	    has "$O/cov-show.out" "^ *5| *3|[[:space:]]*return 0;$"'
	check "tf-cov-report" "llvm-cov report: one function, 100% covered" \
	    eval 'ok cov-rep && has "$O/cov-rep.out" "^TOTAL .* 100\.00%"'
else
	result FAIL "tf-cov-show" "llvm-cov show (no function hash found)"
	result FAIL "tf-cov-report" "llvm-cov report (no function hash found)"
fi

# --- Static Analyzer (clang --analyze) ------------------------------------

mkdir -p "$W/sa"
cat > "$W/sa/null.c" <<'EOF'
int deref(void)
{
	int *p = 0;
	return *p;
}
EOF
cat > "$W/sa/uaf.cpp" <<'EOF'
int use_after_delete(void)
{
	int *p = new int(1);
	delete p;
	return *p;
}
EOF
printf 'int clean(int x) { return x + 1; }\n' > "$W/sa/clean.c"
run sa-c "$CLANG" "$X64" --analyze -Xclang -analyzer-output=text \
    "$W/sa/null.c" -o "$W/sa/null.txt"
check "tf-analyze-c" "clang --analyze reports the null dereference (C)" \
    eval 'ok sa-c &&
    has "$O/sa-c.err" "warning: Dereference of null pointer" &&
    has "$O/sa-c.err" "core.NullDereference"'
run sa-plist "$CLANG" "$X64" --analyze "$W/sa/null.c" -o "$W/sa/null.plist"
check "tf-analyze-plist" "clang --analyze writes the plist report" \
    eval 'ok sa-plist && has "$W/sa/null.plist" "Dereference of null pointer"'
run sa-cxx "$CLANG" "$X64" --analyze -Xclang -analyzer-output=text \
    "$W/sa/uaf.cpp" -o "$W/sa/uaf.plist"
check "tf-analyze-cxx" "clang --analyze reports use after delete (C++)" \
    eval 'ok sa-cxx &&
    has "$O/sa-cxx.err" "warning: Use of memory after it is released" &&
    has "$O/sa-cxx.err" "cplusplus.NewDelete"'
run sa-clean "$CLANG" "$X64" --analyze "$W/sa/clean.c" -o "$W/sa/clean.plist"
check "tf-analyze-clean" "clang --analyze: status 0, no warning on clean code" \
    eval 'ok sa-clean && hasnt "$O/sa-clean.err" "warning:"'
run sa-werr "$CLANG" "$X64" --analyze -Xclang -analyzer-werror \
    "$W/sa/null.c" -o "$W/sa/werr.plist"
check "tf-analyze-werror" "-analyzer-werror makes the finding an error" \
    fails_with sa-werr "error: Dereference of null pointer"
run sa-help "$CLANG" -cc1 -analyzer-checker-help
check "tf-analyze-checkers" "the core, C++, Unix and dead-code checkers exist" \
    eval 'okhas sa-help "^  core.NullDereference" &&
    has "$O/sa-help.out" "^  cplusplus.NewDelete" &&
    has "$O/sa-help.out" "^  unix.Malloc" &&
    has "$O/sa-help.out" "^  deadcode.DeadStores"'
run sa-nochk "$CLANG" "$X64" --analyze -Xclang -analyzer-checker=no.such \
    "$W/sa/null.c" -o "$W/sa/nochk.plist"
check "tf-analyze-unknown-checker" "an unknown checker is diagnosed" \
    fails_with sa-nochk "no analyzer checkers or packages"

echo "$((n - fails - notrun))/$n passed, $notrun not run; output in $O"
exit $fails
