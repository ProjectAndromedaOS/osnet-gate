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
# llvm.config.mk: host checks and configuration files of the LLVM host
# build, as BSD make rules.
#
# The values are those LLVM's CMake (llvm/cmake/config-ix.cmake,
# llvm/CMakeLists.txt, clang/CMakeLists.txt, lld/CMakeLists.txt) derives
# for this configuration.  Only host properties are checked; target
# properties are set in llvm.defs.mk.
#
# Files, below OBJDIR/config (CFG):
#   inputs        the input record: every option and host value the
#                 checks and the build record depend on (_CONFIG_INPUTS),
#                 one line.  It is compared with the current values when
#                 the description is read and rewritten only when they
#                 differ, so a changed input is seen at the next run, and
#                 an unchanged one costs nothing.
#   probe/NAME    the result of check NAME (NAME=VALUE lines, or a value);
#                 probe/NAME.t.c, NAME.t.log: its program and log.  Every
#                 check depends on the input record and on this file.
#   vars          NAME=VALUE lines: the results in a fixed order, then the
#                 build policy (_VARS); rewritten only when it changes
#                 (by vars.chk, which runs again when a check or an input
#                 is newer; the record itself is marked .MAKE, as the
#                 build record is, so an unchanged record keeps its time
#                 and its consumers stay up to date), and written again
#                 when it is missing.  It is the input of the
#                 configuration files below.
#   build         the build record: the compilers, the global compilation,
#                 archive and link flags and the libraries found by the
#                 checks (SYSLIBS, ARFLAGS, RANLIBFLAGS).  Every object
#                 and every TableGen rule depends on it, so a change of
#                 any of them rebuilds what it affects; it is rewritten
#                 only when it changes (by build.chk; the record itself is
#                 marked .MAKE, so make -n reads its time instead of taking
#                 it as new).  The per-component flags are recorded apart
#                 (config/flags, llvm.compile.mk).
#   headers.stamp the configuration files (LLVM_CONFIG_FILES, below
#                 GENDIR), written from vars and the templates of
#                 LLVM_SRC by configure-file.awk, each rewritten only when
#                 it changes; the files are outputs of the stamp, as
#                 TableGen outputs are (llvm.tablegen.mk), and a missing
#                 one makes the stamp run again.
#
# A check of a required facility (working C and C++17 compilers that meet
# LLVM's minimums, dependency output, an archiver that keeps same-named
# members, std::atomic, a requested zlib or zstd) stops the build with a
# message that names its log.
#

_CFG=		${OBJDIR}/config
_PROBE=		${_CFG}/probe

_CONFIG_INPUTS=	HOST_OSTYPE HOST_CC HOST_CXX HOST_CPPFLAGS HOST_CFLAGS \
		HOST_CXXFLAGS HOST_LDFLAGS HOST_LIBS HOST_AR HOST_RANLIB \
		PROBE_DEFS LLVM_BUILD_TYPE LLVM_TARGETS \
		LLVM_DEFAULT_TARGET_TRIPLE LLVM_ZLIB LLVM_ZSTD
# On Linux hosts PROBE_DEFS is the result of a check, not an input.
.if !empty(HOST_OSTYPE:MLinux-*)
_CONFIG_INPUTS:=	${_CONFIG_INPUTS:NPROBE_DEFS}
.endif
_INPUTREC=	${_CONFIG_INPUTS:@v@${v}=${${v}}@}
_INPUTREC_OLD!=	cat ${_CFG}/inputs 2>/dev/null || true
.if ${_INPUTREC:hash} != ${_INPUTREC_OLD:hash}
${_CFG}/inputs: _CONFIG_CHANGED
.endif
_CONFIG_CHANGED: .PHONY
${_CFG}/inputs:
	@mkdir -p ${.TARGET:H}
	@printf '%s\n' ${_INPUTREC:Q} > ${.TARGET}.tmp
	@mv ${.TARGET}.tmp ${.TARGET}

# --- host checks -------------------------------------------------------

_PRE=		${_CFG}/inputs ${LLVM_TOOLS}/llvm.config.mk
# glibc is told apart by its own macro, with the preprocessor: the
# result is PROBE_DEFS (llvm.defs.mk) on Linux hosts, which every other
# check uses.
.if !empty(HOST_OSTYPE:MLinux-*)
${_PROBE}/glibc: ${_PRE}
	@mkdir -p ${_PROBE}; \
	r=`{ printf '\043include <stdio.h>\n\043ifdef __GLIBC__\n'; \
	    printf 'IS_GLIBC\n\043endif\n'; \
	    printf '\043if defined(__LP64__) || defined(_LP64)\n'; \
	    printf 'IS_LP64\n\043endif\n'; } | \
	    ${HOST_CC} ${HOST_CPPFLAGS} -E - 2>/dev/null | \
	    grep '^IS_' || true`; \
	r=" "`echo $$r`" "; d=; \
	case $$r in \
	*" IS_GLIBC "*) \
		d=-D_GNU_SOURCE; \
		case $$r in \
		*" IS_LP64 "*) ;; \
		*) d="$$d -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64";; \
		esac;; \
	esac; \
	printf '%s\n' "$$d" > ${.TARGET}.tmp; \
	mv ${.TARGET}.tmp ${.TARGET}
_PRE+=		${_PROBE}/glibc
.endif

# Shell functions of the check commands: try_cc and try_cxx compile and
# link $t.c or $t.cpp ($t: the check's program) with the given extra
# arguments into $t, the log in $t.log; put writes the result lines.
_SH=		set -e; mkdir -p ${_PROBE}; t=${.TARGET}.t; \
		try_cc() { \
			echo "${HOST_CC} ${HOST_CPPFLAGS} ${PROBE_DEFS}" \
			    "${HOST_CFLAGS} -o $$t $$t.c $$* ${HOST_LDFLAGS}" \
			    > $$t.log; \
			cat $$t.c >> $$t.log; \
			${HOST_CC} ${HOST_CPPFLAGS} ${PROBE_DEFS} \
			    ${HOST_CFLAGS} -o $$t $$t.c "$$@" \
			    ${HOST_LDFLAGS} >> $$t.log 2>&1; \
		}; \
		try_cxx() { \
			echo "${HOST_CXX} -std=c++17 ${HOST_CPPFLAGS}" \
			    "${PROBE_DEFS} ${HOST_CXXFLAGS} -o $$t $$t.cpp" \
			    "$$* ${HOST_LDFLAGS}" > $$t.log; \
			cat $$t.cpp >> $$t.log; \
			${HOST_CXX} -std=c++17 ${HOST_CPPFLAGS} ${PROBE_DEFS} \
			    ${HOST_CXXFLAGS} -o $$t $$t.cpp "$$@" \
			    ${HOST_LDFLAGS} >> $$t.log 2>&1; \
		}; \
		put() { \
			printf '%s\n' "$$@" > ${.TARGET}.tmp; \
			mv ${.TARGET}.tmp ${.TARGET}; \
		}; \
		fail() { \
			echo "make: $$* (see $$t.log)" >&2; exit 1; \
		}; \
		have() { grep -q "^$$1=1\$$" ${_PROBE}/$$1; }

# Required facilities.
${_PROBE}/cc: ${_PRE}
	@${_SH}; \
	printf '%s\n' '#include <stdio.h>' \
	    'int main(void) { printf("ok\n"); return 0; }' > $$t.c; \
	try_cc && [ "`$$t`" = ok ] || \
	    fail "the host C compiler ${HOST_CC} does not build and run" \
	    "C programs"; \
	put ok
${_PROBE}/cxx17: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	printf '%s\n' '#include <optional>' '#include <string_view>' \
	    '#include <cstdio>' \
	    'static_assert(__cplusplus >= 201703L, "C++17 required");' \
	    'int main() {' \
	    '	std::optional<std::string_view> s("ok");' \
	    '	std::printf("%s\n", s->data());' \
	    '	return 0;' '}' > $$t.cpp; \
	if try_cxx && [ "`$$t`" = ok ]; then put ok; exit 0; fi; \
	if grep -q "'optional' file not found" $$t.log; then \
		echo "make: the C++ standard library headers were not" \
		    "found; point HOST_CXXFLAGS at them in mk.conf, e.g." \
		    "on macOS:" >&2; \
		echo "make:   HOST_CXXFLAGS= -nostdinc++ -isystem" \
		    "SDK/usr/include/c++/v1 (SDK: xcrun --show-sdk-path)" >&2; \
	fi; \
	fail "the host C++ compiler ${HOST_CXX} does not support C++17" \
	    "(LLVM ${LLVM_VERSION_MAJOR} requires C++17)"
# llvm/cmake/modules/CheckCompilerVersion.cmake: the minimum host
# compilers and C++ library of LLVM 23 (GCC 7.4, Clang 5.0, Apple Clang
# 10.0, libstdc++ 7), checked on the compiler's own predefined macros.
${_PROBE}/cxxmin: ${_PRE} ${_PROBE}/cxx17
	@${_SH}; \
	printf '%s\n' '#include <cstddef>' '#include <cstdio>' \
	    '#if defined(__apple_build_version__)' \
	    '# if __clang_major__ < 10' \
	    '#  error "Apple Clang 10.0 or later is required"' '# endif' \
	    '#elif defined(__clang__)' '# if __clang_major__ < 5' \
	    '#  error "Clang 5.0 or later is required"' '# endif' \
	    '#elif defined(__GNUC__)' \
	    '# if __GNUC__ < 7 || (__GNUC__ == 7 && __GNUC_MINOR__ < 4)' \
	    '#  error "GCC 7.4 or later is required"' '# endif' '#else' \
	    '# error "unknown host compiler: LLVM 23 needs GCC or Clang"' \
	    '#endif' \
	    '#if defined(_GLIBCXX_RELEASE) && _GLIBCXX_RELEASE < 7' \
	    '# error "libstdc++ 7 or later is required"' '#endif' \
	    'int main() {' '#if defined(__apple_build_version__)' \
	    '	std::printf("Apple Clang %d.%d\n",' \
	    '	    __clang_major__, __clang_minor__);' \
	    '#elif defined(__clang__)' \
	    '	std::printf("Clang %d.%d\n",' \
	    '	    __clang_major__, __clang_minor__);' \
	    '#else' '	std::printf("GCC %d.%d\n", __GNUC__, __GNUC_MINOR__);' \
	    '#endif' '	return 0;' '}' > $$t.cpp; \
	try_cxx && id=`$$t` || \
	    fail "the host C++ compiler ${HOST_CXX} is older than LLVM" \
	    "${LLVM_VERSION_MAJOR} requires"; \
	put "$$id"
${_PROBE}/depflags: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	printf '#include "%s.h"\nint x;\n' $${t##*/} > $$t.c; \
	printf '/* */\n' > $$t.h; \
	${HOST_CC} -MD -MP -MF $$t.d -MT $$t.o -c -o $$t.o $$t.c \
	    > $$t.log 2>&1 && grep -q '\.t\.h' $$t.d || \
	    fail "the host compiler must support -MD -MP -MF -MT" \
	    "(header dependency tracking)"; \
	put ok
# Archives are created with "q" (append) into a new file, because a
# library may hold two objects of the same name (clangCodeGen has two
# ARM.o) and "r" would let one replace the other.  An archive of two
# same-named objects is built twice, with different object times, for
# each candidate set of options: the first that keeps both members and
# gives identical archives is used; without one, archives are not
# deterministic, and the first that keeps both members is used.
${_PROBE}/ar: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	mkdir -p $$t.1 $$t.2; \
	printf 'int probe_ar1(void) { return 1; }\n' > $$t.1/m.c; \
	printf 'int probe_ar2(void) { return 2; }\n' > $$t.2/m.c; \
	: > $$t.log; \
	${HOST_CC} -c -o $$t.1/m.o $$t.1/m.c >> $$t.log 2>&1 && \
	    ${HOST_CC} -c -o $$t.2/m.o $$t.2/m.c >> $$t.log 2>&1 || \
	    fail "cannot compile the archiver check"; \
	ar_try() { \
		rm -f $$t.$$3.a; \
		${HOST_AR} $$1 $$t.$$3.a $$t.1/m.o $$t.2/m.o \
		    >> $$t.log 2>&1 && \
		    ${HOST_RANLIB} $$2 $$t.$$3.a >> $$t.log 2>&1; \
	}; \
	af= rf= det=; \
	for c in "qcD:" "qcD:-D" "qc:-D" "qc:"; do \
		a=$${c%%:*} r=$${c#*:}; \
		echo "### archiver candidate: ar $$a / ranlib $$r" >> $$t.log; \
		touch -t 200001010000 $$t.1/m.o $$t.2/m.o; \
		ar_try "$$a" "$$r" a || continue; \
		n=`${HOST_AR} t $$t.a.a | grep -c '^m\.o$$' || :`; \
		[ "$$n" = 2 ] || continue; \
		touch -t 201001010000 $$t.1/m.o $$t.2/m.o; \
		ar_try "$$a" "$$r" b || continue; \
		if cmp -s $$t.a.a $$t.b.a; then \
			af=$$a rf=$$r det=yes; break; \
		fi; \
		[ -n "$$af" ] || af=$$a rf=$$r; \
	done; \
	[ -n "$$af" ] || fail "the host archiver ${HOST_AR} cannot append" \
	    "same-named members (ar qc)"; \
	put "ARFLAGS=$$af" "RANLIBFLAGS=$$rf" "AR_DETERMINISTIC=$$det"
${_PROBE}/atomic: ${_PRE} ${_PROBE}/cxx17
	@${_SH}; \
	printf '%s\n' '#include <atomic>' '#include <cstdint>' \
	    'std::atomic<int> x;' 'std::atomic<short> y;' \
	    'std::atomic<char> z;' 'std::atomic<uint64_t> w(0);' \
	    'int main() {' '  ++z;' '  ++y;' \
	    '  uint64_t i = w.load(std::memory_order_relaxed);' \
	    '  (void)i;' '  return ++x;' '}' > $$t.cpp; \
	if try_cxx; then put ""; \
	elif try_cxx -latomic; then put -latomic; \
	else fail "the host C++ compiler must support std::atomic"; fi

# The host triple, as llvm/cmake/config.guess prints it for the hosts
# below (config.guess itself, part of GNU config, is not run).  Another
# host is not supported.  Where config.guess reads the
# processor (uname -p: Darwin, FreeBSD), HOST_MACHINE_ARCH (sunos.host.mk)
# stands for it: its NetBSD names are FreeBSD's, and on Darwin the
# compiler decides the 64-bit name as config.guess has it decide.
${_PROBE}/LLVM_HOST_TRIPLE: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	pp() { \
		printf '%s\n' "#ifdef $$1" ANDROMEDA_DEFINED '#endif' | \
		    ${HOST_CC} -E - 2>/dev/null | \
		    grep -q '^ANDROMEDA_DEFINED'; \
	}; \
	m=`uname -m`; s=`uname -s`; r=`uname -r`; \
	case $$m:$$s:$$r in \
	*:Darwin:*) \
		case ${HOST_MACHINE_ARCH} in \
		x86_64|i386) p=i386;; \
		aarch64|arm*) p=arm;; \
		*) p=${HOST_MACHINE_ARCH};; \
		esac; \
		case $$p in \
		i386) ! pp __LP64__ || p=x86_64;; \
		arm) if pp __LP64__; then \
			p=arm64; \
			! pp __PTRAUTH_INTRINSICS__ || p=arm64e; \
		     fi;; \
		esac; \
		tr=$$p-apple-darwin$$r;; \
	sun4*:SunOS:5.*|tadpole*:SunOS:5.*) \
		tr=sparc-sun-solaris2`echo $$r | sed 's/[^.]*//'`;; \
	i86pc:SunOS:5.*|i86xen:SunOS:5.*) \
		a=i386; ! pp __amd64 || a=x86_64; \
		tr=$$a-pc-solaris2`echo $$r | sed 's/[^.]*//'`;; \
	*:FreeBSD:*) \
		p=${HOST_MACHINE_ARCH}; \
		tr=$$p-unknown-freebsd`echo $$r | sed 's/[-(].*//'`;; \
	x86_64:Linux:*|aarch64*:Linux:*) \
		tr=$$m-unknown-linux-gnu;; \
	*) echo "make: the build host $$m $$s $$r is not supported:" \
	    "no LLVM host triple is known for it" >&2; exit 1;; \
	esac; \
	put "LLVM_HOST_TRIPLE=$$tr"

# Headers (llvm/cmake/config-ix.cmake, clang/CMakeLists.txt).
_HEADER_CHECKS=	HAVE_MACH_MACH_H|mach/mach.h \
		HAVE_MALLOC_MALLOC_H|malloc/malloc.h \
		HAVE_PTHREAD_H|pthread.h HAVE_SYS_MMAN_H|sys/mman.h \
		HAVE_SYSEXITS_H|sysexits.h HAVE_UNISTD_H|unistd.h \
		HAVE_SYS_IOCTL_H|sys/ioctl.h \
		HAVE_VALGRIND_VALGRIND_H|valgrind/valgrind.h \
		HAVE_CRASHREPORTERCLIENT_H|CrashReporterClient.h \
		CLANG_HAVE_RLIMITS|sys/resource.h CLANG_HAVE_DLFCN_H|dlfcn.h
.for e in ${_HEADER_CHECKS}
${_PROBE}/${e:C/\|.*//}: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	printf '%s\n' '#include <${e:C/^[^|]*\|//}>' \
	    'int main(void) { return 0; }' > $$t.c; \
	if try_cc; then v=1; else v=; fi; \
	put "${e:C/\|.*//}=$$v"
.endfor

# Symbols: CMake check_symbol_exists().  NAME|SYMBOL|HEADERS|ARGS, the
# headers and the extra arguments separated by commas, "-" for none; in
# ARGS, @dl and @pthread stand for -ldl and -lpthread when those
# libraries exist.  Long header lists are named below, to keep the table
# within 80 columns.
_UNWIND_H=	${LLVM_SRC}/llvm/cmake/unwind.h
_MH=		malloc/malloc.h
_PNP=		pthread.h,pthread_np.h
_SYMBOL_CHECKS=	HAVE_DECL_FE_ALL_EXCEPT|FE_ALL_EXCEPT|fenv.h|- \
		HAVE_DECL_FE_INEXACT|FE_INEXACT|fenv.h|- \
		HAVE_DECL_ARC4RANDOM|arc4random|stdlib.h|- \
		HAVE_REGISTER_FRAME|__register_frame|${_UNWIND_H}|- \
		HAVE_DEREGISTER_FRAME|__deregister_frame|${_UNWIND_H}|- \
		HAVE_UNW_ADD_DYNAMIC_FDE|__unw_add_dynamic_fde|${_UNWIND_H}|- \
		HAVE__UNWIND_BACKTRACE|_Unwind_Backtrace|unwind.h|- \
		HAVE_GETPAGESIZE|getpagesize|unistd.h|- \
		HAVE_SYSCONF|sysconf|unistd.h|- \
		HAVE_GETRUSAGE|getrusage|sys/resource.h|- \
		HAVE_ISATTY|isatty|unistd.h|- \
		HAVE_FUTIMENS|futimens|sys/stat.h|- \
		HAVE_FUTIMES|futimes|sys/time.h|- \
		HAVE_GETAUXVAL|getauxval|sys/auxv.h|- \
		HAVE_MALLCTL|mallctl|malloc_np.h|- \
		HAVE_MALLINFO|mallinfo|malloc.h|- \
		HAVE_MALLINFO2|mallinfo2|malloc.h|- \
		HAVE_MALLOC_ZONE_STATISTICS|malloc_zone_statistics|${_MH}|- \
		HAVE_POSIX_SPAWN|posix_spawn|spawn.h|- \
		HAVE_PREAD|pread|unistd.h|- \
		HAVE_SBRK|sbrk|unistd.h|- \
		HAVE_STRERROR_R|strerror_r|string.h|- \
		HAVE_DECL_STRERROR_S|strerror_s|string.h|- \
		HAVE_SETENV|setenv|stdlib.h|- \
		HAVE_PTHREAD_GETNAME_NP|pthread_getname_np|pthread.h|@pthread \
		HAVE_PTHREAD_SETNAME_NP|pthread_setname_np|pthread.h|@pthread \
		HAVE_PTHREAD_GET_NAME_NP|pthread_get_name_np|${_PNP}|@pthread \
		HAVE_PTHREAD_SET_NAME_NP|pthread_set_name_np|${_PNP}|@pthread \
		HAVE_DLOPEN|dlopen|dlfcn.h|@dl \
		HAVE_PROC_PID_RUSAGE|proc_pid_rusage|libproc.h|- \
		HAVE_FLOCK|flock|sys/file.h|- \
		CLANG_HAVE_DLADDR|dladdr|dlfcn.h|-D_GNU_SOURCE,@dl
# llvm/cmake/config-ix.cmake does not use sigaltstack on Apple hosts.
.if empty(HOST_OSTYPE:MDarwin-*)
_SYMBOL_CHECKS+=	HAVE_SIGALTSTACK|sigaltstack|signal.h|-
.else
${_PROBE}/HAVE_SIGALTSTACK: ${_PRE}
	@${_SH}; put HAVE_SIGALTSTACK=
.endif
.for e in ${_SYMBOL_CHECKS}
${_PROBE}/${e:S/|/ /g:[1]}: ${_PRE} ${_PROBE}/cc ${_PROBE}/HAVE_LIBDL \
    ${_PROBE}/HAVE_LIBPTHREAD
	@${_SH}; \
	printf '%s\n' ${e:S/|/ /g:[3]:S/,/ /g:@h@'#include <${h}>'@} '' \
	    'int main(int argc, char **argv) {' '  (void)argv;' \
	    '#ifndef ${e:S/|/ /g:[2]}' \
	    '  return ((int *)(&${e:S/|/ /g:[2]}))[argc];' '#else' \
	    '  (void)argc;' '  return 0;' '#endif' '}' > $$t.c; \
	set --; \
	for a in ${e:S/|/ /g:[4]:S/,/ /g:N-}; do \
		case $$a in \
		@dl) ! have HAVE_LIBDL || set -- "$$@" -ldl;; \
		@pthread) ! have HAVE_LIBPTHREAD || set -- "$$@" -lpthread;; \
		*) set -- "$$@" $$a;; \
		esac; \
	done; \
	if try_cc "$$@"; then v=1; else v=; fi; \
	put "${e:S/|/ /g:[1]}=$$v"
.endfor
# clang checks dladdr only when it has <dlfcn.h>.
${_PROBE}/CLANG_HAVE_DLADDR: ${_PROBE}/CLANG_HAVE_DLFCN_H

# Libraries: CMake check_library_exists().  NAME|LIBRARY|FUNCTION.
_LIB_CHECKS=	HAVE_LIBPTHREAD|pthread|pthread_create \
		HAVE_LIBDL|dl|dlopen HAVE_LIBRT|rt|shm_open
.for e in ${_LIB_CHECKS}
${_PROBE}/${e:S/|/ /g:[1]}: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	printf '%s\n' 'char ${e:S/|/ /g:[3]}(void);' \
	    'int main(void) { ${e:S/|/ /g:[3]}(); return 0; }' > $$t.c; \
	if try_cc -l${e:S/|/ /g:[2]}; then v=1; else v=; fi; \
	put "${e:S/|/ /g:[1]}=$$v"
.endfor
# The rwlock and mutex functions, in libpthread when it exists, else in
# the C library (then PTHREAD_IN_LIBC records pthread_create there).
${_PROBE}/pthread: ${_PRE} ${_PROBE}/HAVE_LIBPTHREAD
	@${_SH}; \
	libcheck() { \
		printf '%s\n' "char $$3(void);" \
		    "int main(void) { $$3(); return 0; }" > $$t.c; \
		if try_cc -l$$2; then echo "$$1=1"; else echo "$$1="; fi; \
	}; \
	if have HAVE_LIBPTHREAD; then l=pthread; r=; \
	else l=c; r=`libcheck PTHREAD_IN_LIBC c pthread_create`; fi; \
	put $$r `libcheck HAVE_PTHREAD_RWLOCK_INIT $$l pthread_rwlock_init` \
	    `libcheck HAVE_PTHREAD_MUTEX_LOCK $$l pthread_mutex_lock`

# struct stat members.
.for m in st_mtimespec.tv_nsec st_mtim.tv_nsec
${_PROBE}/HAVE_STRUCT_STAT_${m:tu:S/./_/g}: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	printf '%s\n' '#include <sys/types.h>' '#include <sys/stat.h>' \
	    'int main(void) { struct stat s;' \
	    '    (void)sizeof(s.${m}); return 0; }' \
	    > $$t.c; \
	if try_cc; then v=1; else v=; fi; \
	put "HAVE_STRUCT_STAT_${m:tu:S/./_/g}=$$v"
.endfor

${_PROBE}/HAVE_BUILTIN_THREAD_POINTER: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	printf '%s\n' '#if __has_attribute(used)' \
	    '#define LLVM_ATTRIBUTE_USED __attribute__((__used__))' '#else' \
	    '#define LLVM_ATTRIBUTE_USED' '#endif' \
	    'LLVM_ATTRIBUTE_USED void *foo() {' \
	    '  return __builtin_thread_pointer();' '}' \
	    'int main(void) { return 0; }' > $$t.c; \
	if try_cc; then v=1; else v=; fi; \
	put "HAVE_BUILTIN_THREAD_POINTER=$$v"
${_PROBE}/HAVE_CRASHREPORTER_INFO: ${_PRE} ${_PROBE}/cc
.if !empty(HOST_OSTYPE:MDarwin-*)
	@${_SH}; \
	printf '%s\n' 'static const char *__crashreporter_info__ = 0;' \
	    'asm(".desc ___crashreporter_info__, 0x10");' \
	    'int main(void) { return 0; }' > $$t.c; \
	if try_cc; then v=1; else v=0; fi; \
	put "HAVE_CRASHREPORTER_INFO=$$v"
.else
	@${_SH}; put HAVE_CRASHREPORTER_INFO=0
.endif
# backtrace(), in the C library or in libexecinfo; the library goes to
# backtrace.lib.
${_PROBE}/HAVE_BACKTRACE: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	printf '%s\n' '#include <execinfo.h>' \
	    'int main(void) { void *b[4]; return backtrace(b, 4) < 0; }' \
	    > $$t.c; \
	if try_cc; then v=1 l=; \
	elif try_cc -lexecinfo; then v=1 l=-lexecinfo; \
	else v= l=; fi; \
	printf '%s\n' "$$l" > ${_PROBE}/backtrace.lib; \
	put "HAVE_BACKTRACE=$$v"
${_PROBE}/LLVM_HAS_ATOMICS: ${_PRE} ${_PROBE}/cxx17
	@${_SH}; \
	printf '%s\n' 'int main() {' \
	    '  volatile unsigned long val = 1;' '  __sync_synchronize();' \
	    '  __sync_val_compare_and_swap(&val, 1, 0);' \
	    '  __sync_add_and_fetch(&val, 1);' \
	    '  __sync_sub_and_fetch(&val, 1);' '  return 0;' '}' > $$t.cpp; \
	if try_cxx; then v=1; else v=0; fi; \
	put "LLVM_HAS_ATOMICS=$$v"
# Optional libraries, checked only when requested (LLVM_ZLIB,
# LLVM_ZSTD); the library goes to NAME.lib.
.for l in zlib|ZLIB|compress2|zlib.h|z zstd|ZSTD|ZSTD_compress|zstd.h|zstd
${_PROBE}/${l:S/|/ /g:[1]}: ${_PRE} ${_PROBE}/cc
	@${_SH}; \
	if [ ${LLVM_${l:S/|/ /g:[2]}} = no ]; then \
		: > ${.TARGET}.lib; \
		put LLVM_ENABLE_${l:S/|/ /g:[2]}=0; exit 0; \
	fi; \
	printf '%s\n' '#include <${l:S/|/ /g:[4]}>' '' \
	    'int main(int argc, char **argv) {' '  (void)argv;' \
	    '#ifndef ${l:S/|/ /g:[3]}' \
	    '  return ((int *)(&${l:S/|/ /g:[3]}))[argc];' '#else' \
	    '  (void)argc;' '  return 0;' '#endif' '}' > $$t.c; \
	try_cc -l${l:S/|/ /g:[5]} || fail "LLVM_${l:S/|/ /g:[2]}=yes but" \
	    "${l:S/|/ /g:[1]} was not found"; \
	echo -l${l:S/|/ /g:[5]} > ${.TARGET}.lib; \
	put LLVM_ENABLE_${l:S/|/ /g:[2]}=0 HAVE_${l:S/|/ /g:[2]}=1 \
	    LLVM_ENABLE_${l:S/|/ /g:[2]}=1
.endfor

# The results, in the order of the configuration variables.
_VARS_CHECKS=	HAVE_MACH_MACH_H HAVE_MALLOC_MALLOC_H HAVE_PTHREAD_H \
		HAVE_SYS_MMAN_H HAVE_SYSEXITS_H HAVE_UNISTD_H HAVE_SYS_IOCTL_H \
		HAVE_VALGRIND_VALGRIND_H HAVE_CRASHREPORTERCLIENT_H \
		HAVE_DECL_FE_ALL_EXCEPT HAVE_DECL_FE_INEXACT \
		HAVE_BUILTIN_THREAD_POINTER HAVE_CRASHREPORTER_INFO \
		HAVE_LIBPTHREAD pthread HAVE_LIBDL HAVE_LIBRT \
		HAVE_DECL_ARC4RANDOM HAVE_BACKTRACE HAVE_REGISTER_FRAME \
		HAVE_DEREGISTER_FRAME HAVE_UNW_ADD_DYNAMIC_FDE \
		HAVE__UNWIND_BACKTRACE HAVE_GETPAGESIZE HAVE_SYSCONF \
		HAVE_GETRUSAGE HAVE_ISATTY HAVE_FUTIMENS HAVE_FUTIMES \
		HAVE_GETAUXVAL HAVE_SIGALTSTACK HAVE_MALLCTL HAVE_MALLINFO \
		HAVE_MALLINFO2 HAVE_MALLOC_ZONE_STATISTICS HAVE_POSIX_SPAWN \
		HAVE_PREAD HAVE_SBRK HAVE_STRERROR_R HAVE_DECL_STRERROR_S \
		HAVE_SETENV HAVE_STRUCT_STAT_ST_MTIMESPEC_TV_NSEC \
		HAVE_STRUCT_STAT_ST_MTIM_TV_NSEC HAVE_PTHREAD_GETNAME_NP \
		HAVE_PTHREAD_SETNAME_NP HAVE_PTHREAD_GET_NAME_NP \
		HAVE_PTHREAD_SET_NAME_NP HAVE_DLOPEN HAVE_PROC_PID_RUSAGE \
		HAVE_FLOCK LLVM_HAS_ATOMICS zlib zstd CLANG_HAVE_RLIMITS \
		CLANG_HAVE_DLFCN_H CLANG_HAVE_DLADDR
_REQUIRED=	cxxmin depflags ar atomic

# --- build policy -----------------------------------------------------

# The values LLVM's CMake uses by default for this configuration (static
# libraries, no optional dependencies).  LLVM_ENABLE_LLVM_EXPORT_ANNOTATIONS
# follows LLVM_ENABLE_PLUGINS as in llvm/CMakeLists.txt.  The CLANG_
# values are the cache defaults of clang/CMakeLists.txt, with the static
# analyzer on and the Objective-C rewriter and CIR off.  HOST_LINK_VERSION,
# which clang reads from the Darwin ld(1) only for Darwin targets, is left
# undefined: no Darwin target is supported here, and a value would tie the
# compiler to the build host's linker.  TOOL_NAME and INITLLVM_ARGS are the
# values llvm/cmake/modules/AddLLVM.cmake uses for the clang driver.
_VMM=		${LLVM_VERSION_MAJOR}.${LLVM_VERSION_MINOR}
_V=		${_VMM}.${LLVM_VERSION_PATCH}
_INITLLVM_ARGS=	, /*InstallPipeSignalExitHandler=*/true,\
		/*NeedsPOSIXUtilitySignalHandling=*/true
.if ${LLVM_BUILD_TYPE} == "debug"
_ASSERTIONS=	1
.else
_ASSERTIONS=	0
.endif
.if !empty(HOST_OSTYPE:MDarwin-*)
_SHLIB_EXT=	.dylib
.elif !empty(HOST_OSTYPE:MCYGWIN*) || !empty(HOST_OSTYPE:MMINGW*) || \
    !empty(HOST_OSTYPE:MMSYS*)
_SHLIB_EXT=	.dll
.else
_SHLIB_EXT=	.so
.endif

${_CFG}/vars.chk: ${_VARS_CHECKS:@p@${_PROBE}/${p}@} \
    ${_REQUIRED:@p@${_PROBE}/${p}@} ${_PROBE}/LLVM_HOST_TRIPLE ${_PRE}
	@set -e; \
	tr=`sed -n 's/^LLVM_HOST_TRIPLE=//p' ${_PROBE}/LLVM_HOST_TRIPLE`; \
	have() { grep -q "^$$1=1\$$" ${_PROBE}/$$1; }; \
	if have HAVE_PTHREAD_H; then thr=1; else thr=0; fi; \
	if have HAVE_FLOCK; then cas=1; else cas=0; fi; \
	case $${tr%%-*} in \
	i[2-6]86|x86|amd64|x86_64) native=X86;; \
	aarch64*|arm64*) native=AArch64;; \
	arm*) native=ARM;; \
	powerpc*|ppc64le) native=PowerPC;; \
	riscv*) native=RISCV;; \
	sparc*) native=Sparc;; \
	s390x) native=SystemZ;; \
	mips*) native=Mips;; \
	loongarch*) native=LoongArch;; \
	*) echo "make: unknown host architecture in $$tr" >&2; exit 1;; \
	esac; \
	enum() { \
		out=; \
		for tg in ${LLVM_TARGETS}; do \
			td=${LLVM_SRC}/llvm/lib/Target/$$tg; \
			case $$2 in \
			asmprinter) ls $$td/*AsmPrinter.cpp \
			    > /dev/null 2>&1 || continue;; \
			target) ;; \
			exegesis) [ -d ${_EXEGESIS}/$$tg ] || continue;; \
			*) [ -d $$td/$$2 ] || continue;; \
			esac; \
			out="$$out$$1($$tg)\\n"; \
		done; \
		printf '%s' "$$out"; \
	}; \
	{ \
	cat ${_VARS_CHECKS:@p@${_PROBE}/${p}@}; \
	printf '%s\n' \
	    BUG_REPORT_URL=https://github.com/llvm/llvm-project/issues/ \
	    PACKAGE_BUGREPORT=https://github.com/llvm/llvm-project/issues/ \
	    PACKAGE_NAME=LLVM PACKAGE_VERSION=${_V} \
	    'PACKAGE_STRING=LLVM ${_V}' \
	    LLVM_VERSION_MAJOR=${LLVM_VERSION_MAJOR} \
	    LLVM_VERSION_MINOR=${LLVM_VERSION_MINOR} \
	    LLVM_VERSION_PATCH=${LLVM_VERSION_PATCH} \
	    ENABLE_BACKTRACES=1 ENABLE_CRASH_OVERRIDES=1 \
	    LLVM_ENABLE_CRASH_DUMPS=0 LLVM_WINDOWS_PREFER_FORWARD_SLASH=0 \
	    BACKTRACE_HEADER=execinfo.h HAVE_ICU=0 HAVE_WINDOWS_ICU=0 \
	    HAVE_ICONV=0 HAVE_LIBEDIT=0 HAVE_LIBPFM=0 \
	    LTDL_SHLIB_EXT=${_SHLIB_EXT} LLVM_PLUGIN_EXT=${_SHLIB_EXT} \
	    LLVM_VERSION_PRINTER_SHOW_HOST_TARGET_INFO=1 \
	    LLVM_VERSION_PRINTER_SHOW_BUILD_CONFIG=1 \
	    LLVM_GISEL_COV_ENABLED=0 LLVM_SUPPORT_XCODE_SIGNPOSTS=0 \
	    LLVM_DEFAULT_TARGET_TRIPLE=${LLVM_DEFAULT_TARGET_TRIPLE} \
	    LLVM_HOST_TRIPLE=$$tr LLVM_ENABLE_THREADS=$$thr LLVM_ON_UNIX=1 \
	    LLVM_USE_INTEL_JITEVENTS=0 LLVM_USE_OPROFILE=0 LLVM_USE_PERF=0 \
	    LLVM_FORCE_ENABLE_STATS=0 LLVM_UNREACHABLE_OPTIMIZE=1 \
	    LLVM_ENABLE_IO_SANDBOX=${_ASSERTIONS} LLVM_ENABLE_DIA_SDK=0 \
	    LLVM_ENABLE_PLUGINS=1 LLVM_ENABLE_LLVM_EXPORT_ANNOTATIONS=1 \
	    LLVM_ENABLE_LLVM_C_EXPORT_ANNOTATIONS=1 LLVM_ENABLE_TELEMETRY=1 \
	    LLVM_ENABLE_DEBUGLOC_TRACKING_COVERAGE=0 \
	    LLVM_ENABLE_DEBUGLOC_TRACKING_ORIGIN=0 \
	    LLVM_ENABLE_ONDISK_CAS=$$cas \
	    LLVM_ENABLE_ABI_BREAKING_CHECKS=${_ASSERTIONS} \
	    LLVM_ENABLE_REVERSE_ITERATION=0 CLANG_VERSION=${_V} \
	    CLANG_VERSION_MAJOR=${LLVM_VERSION_MAJOR} \
	    CLANG_VERSION_MINOR=${LLVM_VERSION_MINOR} \
	    CLANG_VERSION_PATCHLEVEL=${LLVM_VERSION_PATCH} \
	    MAX_CLANG_ABI_COMPAT_VERSION=${LLVM_VERSION_MAJOR} \
	    CLANG_DEFAULT_PIE_ON_LINUX=1 CLANG_DEFAULT_LINKER= \
	    CLANG_DEFAULT_CXX_STDLIB= CLANG_DEFAULT_RTLIB= \
	    CLANG_DEFAULT_UNWINDLIB= CLANG_DEFAULT_OBJCOPY=objcopy \
	    CLANG_DEFAULT_OPENMP_RUNTIME=libomp CLANG_SYSTEMZ_DEFAULT_ARCH=z10 \
	    CLANG_INSTALL_LIBDIR_BASENAME=lib CLANG_RESOURCE_DIR= \
	    C_INCLUDE_DIRS= DEFAULT_SYSROOT= GCC_INSTALL_PREFIX= \
	    CLANG_HAVE_LIBXML= HOST_LINK_VERSION= ENABLE_LINKER_BUILD_ID= \
	    ENABLE_X86_RELAX_RELOCATIONS=1 PPC_LINUX_DEFAULT_IEEELONGDOUBLE=0 \
	    CLANG_ENABLE_OBJC_REWRITER=0 CLANG_ENABLE_STATIC_ANALYZER=1 \
	    LLD_VERSION=${_V} CLANG_SPAWN_CC1=0 CLANG_ENABLE_CIR=0 \
	    CLANG_USE_XCSELECT= CLANG_USE_EXPERIMENTAL_CONST_INTERP=0 \
	    TOOL_NAME=clang \
	    "INITLLVM_ARGS=${_INITLLVM_ARGS}"; \
	case " ${LLVM_TARGETS} " in \
	*" $$native "*) \
		echo "LLVM_NATIVE_ARCH=$$native"; \
		for k in TARGET TARGETINFO TARGETMC ASMPRINTER; do \
			echo "LLVM_NATIVE_$$k=1"; \
		done; \
		ntd=${LLVM_SRC}/llvm/lib/Target/$$native; \
		[ ! -d $$ntd/AsmParser ] || echo "LLVM_NATIVE_ASMPARSER=1"; \
		[ ! -d $$ntd/Disassembler ] || \
		    echo "LLVM_NATIVE_DISASSEMBLER=1";; \
	esac; \
	for tg in ${LLVM_TARGETS}; do \
		u=`echo $$tg | tr '[:lower:]' '[:upper:]'`; \
		echo "LLVM_HAS_$${u}_TARGET=1"; \
	done; \
	printf '%s\n' "LLVM_ENUM_TARGETS=`enum LLVM_TARGET target`" \
	    "LLVM_ENUM_ASM_PRINTERS=`enum LLVM_ASM_PRINTER asmprinter`" \
	    "LLVM_ENUM_ASM_PARSERS=`enum LLVM_ASM_PARSER AsmParser`" \
	    "LLVM_ENUM_DISASSEMBLERS=`enum LLVM_DISASSEMBLER Disassembler`" \
	    "LLVM_ENUM_TARGETMCAS=`enum LLVM_TARGETMCA MCA`" \
	    "LLVM_ENUM_EXEGESIS=`enum LLVM_EXEGESIS exegesis`"; \
	} > ${.TARGET:R}.tmp; \
	if cmp -s ${.TARGET:R}.tmp ${.TARGET:R}; then \
		rm -f ${.TARGET:R}.tmp; \
	else \
		mv ${.TARGET:R}.tmp ${.TARGET:R}; \
	fi; \
	touch ${.TARGET}
${_CFG}/vars: ${_CFG}/vars.chk .MAKE
.if !exists(${_CFG}/vars)
${_CFG}/vars.chk: _CONFIG_MISSING
.endif

# --- build record -------------------------------------------------------

${_CFG}/build.chk: ${_CFG}/inputs ${_PROBE}/ar ${_PROBE}/HAVE_LIBRT \
    ${_PROBE}/HAVE_LIBDL ${_PROBE}/HAVE_BACKTRACE ${_PROBE}/atomic \
    ${_PROBE}/HAVE_LIBPTHREAD ${_PROBE}/zlib ${_PROBE}/zstd ${LLVM_RULES}
	@set -e; \
	have() { grep -q "^$$1=1\$$" ${_PROBE}/$$1; }; \
	libs=; \
	! have HAVE_LIBRT || libs="$$libs -lrt"; \
	! have HAVE_LIBDL || libs="$$libs -ldl"; \
	libs="$$libs `cat ${_PROBE}/backtrace.lib ${_PROBE}/atomic`"; \
	! have HAVE_LIBPTHREAD || libs="$$libs -lpthread"; \
	libs="$$libs `cat ${_PROBE}/zlib.lib ${_PROBE}/zstd.lib`"; \
	libs="$$libs -lm ${SUNOS_LIBS}"; \
	libs=`echo $$libs`; \
	printf '%s\n' HOST_CC=${HOST_CC:Q} HOST_CXX=${HOST_CXX:Q} \
	    CFLAGS_ALL=${CFLAGS_ALL:Q} CXXFLAGS_ALL=${CXXFLAGS_ALL:Q} \
	    DEPFLAGS=${DEPFLAGS:Q} HOST_AR=${HOST_AR:Q} \
	    "`grep '^ARFLAGS=' ${_PROBE}/ar`" HOST_RANLIB=${HOST_RANLIB:Q} \
	    "`grep '^RANLIBFLAGS=' ${_PROBE}/ar`" \
	    HOST_LDFLAGS=${HOST_LDFLAGS:Q} HOST_LIBS=${HOST_LIBS:Q} \
	    "SYSLIBS=$$libs" DAGISEL_FLAGS=${DAGISEL_FLAGS:Q} \
	    > ${.TARGET:R}.tmp; \
	if cmp -s ${.TARGET:R}.tmp ${.TARGET:R}; then \
		rm -f ${.TARGET:R}.tmp; \
	else \
		mv ${.TARGET:R}.tmp ${.TARGET:R}; \
	fi; \
	touch ${.TARGET}
${_CFG}/build: ${_CFG}/build.chk .MAKE

_BUILDREC=	${_CFG}/build
ARFLAGS=	${:!sed -n 's/^ARFLAGS=//p' ${_BUILDREC} 2>/dev/null || :!}
RANLIBFLAGS=	${:!sed -n 's/^RANLIBFLAGS=//p' ${_BUILDREC} 2>/dev/null || :!}
SYSLIBS=	${:!sed -n 's/^SYSLIBS=//p' ${_BUILDREC} 2>/dev/null || :!}

# --- configuration files ------------------------------------------------

# OUT|TEMPLATE: the configuration headers (configure_file of
# llvm/include/llvm/Config/CMakeLists.txt, clang/, lld/), relative to
# GENDIR and LLVM_SRC.  Each OUT is its template without the .cmake or
# .in suffix, at the CMake binary-tree path of the template's directory.
_LLVM_CONFIG_T=	config.h.cmake llvm-config.h.cmake abi-breaking.h.cmake \
		Targets.h.cmake Targets.def.in AsmPrinters.def.in \
		AsmParsers.def.in Disassemblers.def.in TargetMCAs.def.in \
		TargetExegesis.def.in
_CLANG_CONFIG_T=	Config/config.h.cmake Basic/Version.inc.in
_LLD_CONFIG_T=	Common/Version.inc.in
_CONFIG_TEMPLATES= \
	${_LLVM_CONFIG_T:@t@${_LC}/${t:R}|llvm/${_LC}/${t}@} \
	${_CLANG_CONFIG_T:@t@tools/clang/${_CC}/${t:R}|clang/${_CC}/${t}@} \
	${_LLD_CONFIG_T:@t@tools/lld/${_LL}/${t:R}|lld/${_LL}/${t}@}
_LC=	include/llvm/Config
_CC=	include/clang
_LL=	include/lld
_DRIVER_TEMPLATE=	llvm/cmake/modules/llvm-driver-template.cpp.in
_IPO=		llvm/include/llvm/Transforms/IPO
_INSTRUMENTOR_INC=	${GENDIR}/${_IPO:S,^llvm/,,}/InstrumentorVariables.inc
_EXEGESIS=	${LLVM_SRC}/llvm/tools/llvm-exegesis/lib

# The GENERATE_DRIVER tools of the descriptions: a GSRCS of one source
# NAME-driver.cpp.  AddLLVM.cmake sets TOOL_NAME to NAME with "-" replaced
# by "_" and leaves INITLLVM_ARGS empty for every tool but clang.
_DRIVERS=
.for c in ${LLVM_COMPONENTS}
.if !empty(GSRCS.${c}:U:M*-driver.cpp)
.if ${GSRCS.${c}:[#]} != 1
.error component ${c}: a GSRCS with a driver holds more than one source
.endif
_DRIVERS+=	${GSRCS.${c}}
.endif
.endfor

LLVM_CONFIG_FILES=	${_CONFIG_TEMPLATES:C/\|.*//:@f@${GENDIR}/${f}@} \
			${_DRIVERS:@f@${GENDIR}/${f}@} \
			${GENDIR}/include/llvm/Support/VCSRevision.h \
			${GENDIR}/tools/clang/lib/Basic/VCSVersion.inc \
			${GENDIR}/tools/lld/Common/VCSVersion.inc \
			${GENDIR}/include/llvm/Support/Extension.def \
			${_INSTRUMENTOR_INC}

# VCSRevision.h and VCSVersion.inc are those of a build without
# version-control information (LLVM_APPEND_VC_REV=OFF): the import is not
# an LLVM checkout, and the fork's own revision must not appear as an LLVM
# one.  Extension.def is the empty list of statically linked pass
# plugins.  InstrumentorVariables.inc embeds InstrumentorRuntimeHelper.h
# verbatim (file(READ) and configure_file(@ONLY) in
# llvm/include/llvm/CMakeLists.txt).
_AWKCF=		${AWK} -f ${TOOLS_MK}/configure-file.awk
${_CFG}/headers.stamp: ${_CFG}/vars ${TOOLS_MK}/configure-file.awk \
    ${_CONFIG_TEMPLATES:C/^[^|]*\|//:@f@${LLVM_SRC}/${f}@} \
    ${LLVM_SRC}/${_DRIVER_TEMPLATE} \
    ${LLVM_SRC}/${_IPO}/InstrumentorRuntimeHelper.h \
    ${LLVM_SRC}/${_IPO}/InstrumentorVariables.inc.in \
    ${_PRE} ${LLVM_DESCRIPTIONS}
	@set -e; \
	keep() { \
		if cmp -s $$1.tmp $$1; then rm -f $$1.tmp; \
		else mv $$1.tmp $$1; fi; \
	}; \
	for e in ${_CONFIG_TEMPLATES:@e@'${e}'@}; do \
		o=${GENDIR}/$${e%%|*}; mkdir -p `dirname $$o`; \
		${_AWKCF} ${_CFG}/vars ${LLVM_SRC}/$${e#*|} > $$o.tmp; \
		keep $$o; \
	done; \
	for f in ${_DRIVERS}; do \
		o=${GENDIR}/$$f; mkdir -p `dirname $$o`; \
		t=$${f##*/}; t=$${t%-driver.cpp}; \
		if [ $$t = clang ]; then \
			${_AWKCF} -v ONLY=1 ${_CFG}/vars \
			    ${LLVM_SRC}/${_DRIVER_TEMPLATE} > $$o.tmp; \
		else \
			{ cat ${_CFG}/vars; \
			  printf 'TOOL_NAME=%s\nINITLLVM_ARGS=\n' \
			      `echo $$t | tr - _`; } > ${_CFG}/driver-vars; \
			${_AWKCF} -v ONLY=1 ${_CFG}/driver-vars \
			    ${LLVM_SRC}/${_DRIVER_TEMPLATE} > $$o.tmp; \
		fi; \
		keep $$o; \
	done; \
	put() { mkdir -p `dirname $$1`; cat > $$1.tmp; keep $$1; }; \
	printf '%s\n' '#undef LLVM_REVISION' '#undef LLVM_REPOSITORY' | \
	    put ${GENDIR}/include/llvm/Support/VCSRevision.h; \
	printf '%s\n' '#undef LLVM_REVISION' '#undef LLVM_REPOSITORY' \
	    '#undef CLANG_REVISION' '#undef CLANG_REPOSITORY' | \
	    put ${GENDIR}/tools/clang/lib/Basic/VCSVersion.inc; \
	printf '%s\n' '#undef LLD_REVISION' '#undef LLD_REPOSITORY' | \
	    put ${GENDIR}/tools/lld/Common/VCSVersion.inc; \
	printf '%s\n' '//extension handlers' '#undef HANDLE_EXTENSION' | \
	    put ${GENDIR}/include/llvm/Support/Extension.def; \
	${AWK} -v TOKEN=@LLVM_INSTRUMENTOR_RUNTIME_HELPER@ ' \
	    FNR == NR { h = h $$0 "\n"; next }; \
	    (i = index($$0, TOKEN)) { \
		printf "%s%s%s\n", substr($$0, 1, i - 1), h, \
		    substr($$0, i + length(TOKEN)); next }; \
	    { print }' ${LLVM_SRC}/${_IPO}/InstrumentorRuntimeHelper.h \
	    ${LLVM_SRC}/${_IPO}/InstrumentorVariables.inc.in | \
	    put ${_INSTRUMENTOR_INC}; \
	touch ${.TARGET}

# The files are outputs of the stamp, without commands of their own;
# marked .MAKE so that make -n reads their time (as llvm.tablegen.mk).
.for f in ${LLVM_CONFIG_FILES}
${f}: ${_CFG}/headers.stamp .MAKE
.if !exists(${f})
${_CFG}/headers.stamp: _CONFIG_MISSING
.endif
.endfor
_CONFIG_MISSING: .PHONY

# Every host check, with the configuration files: the "config" target.
LLVM_CONFIG_PRODUCTS=	${_CFG}/vars ${_CFG}/build ${LLVM_CONFIG_FILES}
