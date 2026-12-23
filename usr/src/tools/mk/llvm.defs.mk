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
# llvm.defs.mk: owner options and common definitions of the LLVM host
# build.
#
# Included first by llvm.build.mk.  The shared configuration is read
# before it, by the Makefile of this directory: sunos.own.mk (MAKECONF,
# _SRC_TOP_, TOOLDIR), sunos.host.mk (the HOST_ toolchain, HOST_LAUNCHER
# from MKCCACHE, CCACHE_DIR, HOST_OSTYPE) and sunos.obj.mk (.OBJDIR).
#
# LLVM policy (maintained here; not public configuration: mk.conf does
# not set them and build.sh -V does not accept them; the make command line
# of a qualification run may still give them):
#   LLVM_BUILD_TYPE   release (-O2 -DNDEBUG); debug (assertions, -O0 -g)
#                     exists for qualification
#   LLVM_TARGETS      the retained code-generation targets, "X86 AArch64
#                     AMDGPU"; each must exist in llvm/lib/Target
#   LLVM_DEFAULT_TARGET_TRIPLE  the compiler's default target,
#                     x86_64-pc-solaris2.11, until LLVM recognises the
#                     Andromeda triple (TARGET_TRIPLE, sunos.own.mk), which
#                     is work of the target toolchain
#   LLVM_ZLIB LLVM_ZSTD  no: no compression support
# They are global assignments, so the environment never changes them.
# LLVM_HOST_TRIPLE, the build host's triple, is a public host variable
# (mk.conf; default empty: derived from uname(1) by llvm.config.mk).
# Target properties are never derived from the host.
#
# Directories, derived from the shared configuration (no option sets
# them, so no second object or tool directory variable exists):
#   LLVM_SRC      ${_SRC_TOP_}/contrib/llvm, the LLVM source tree
#   LLVM_TOOLS    usr/src/tools/llvm (set by its Makefile): the entry
#                 point and the component descriptions
#   TOOLS_MK      usr/src/tools/mk (set by the same Makefile): the
#                 host-tool rules files, these files and their awk
#                 helpers
#   OBJDIR        ${.OBJDIR}, physical path: the object directory
#   GENDIR        ${OBJDIR}/gen: generated sources and headers, in the
#                 layout of LLVM's CMake binary directory
#   LLVM_BINDIR   ${OBJDIR}/bin: the executables built here (TableGen
#                 generators, clang, lld, the utilities); the install
#                 target copies the toolchain into TOOLDIR
#                 (llvm.install.mk)
#   RESDIR        ${OBJDIR}/lib/clang/MAJOR/include: clang's resource
#                 headers (clang looks for ../lib/clang/MAJOR from its
#                 executable)
# Every rule names absolute paths below OBJDIR, GENDIR and LLVM_BINDIR,
# so the build never writes below LLVM_SRC, LLVM_TOOLS or TOOLS_MK.
#
# Policy (maintained here):
#   LLVM_VERSION_MAJOR, _MINOR, _PATCH  the imported release; must equal
#                 Version in usr/src/contrib/CONTRIB ([llvm]) and is
#                 updated with every import
#   OPTFLAGS DAGISEL_FLAGS  from LLVM_BUILD_TYPE
#   PROBE_DEFS    -D_GNU_SOURCE on glibc hosts (and a 64-bit off_t on
#                 32-bit ones), -D_FILE_OFFSET_BITS=64 on SunOS hosts, as
#                 LLVM's CMake sets them; used by the host checks too
#   DEFS CSTD CXXSTD WARNFLAGS   the LLVM compilation policy
#   SUNOS_LIBS    -lkstat -lsocket on SunOS hosts (llvm.config.mk)
#   AWK           awk(1)
# Outputs (variables for the other rules files):
#   CPPFLAGS_BASE CXXFLAGS_ALL CFLAGS_ALL DEPFLAGS   compilation flags,
#                 as the CMake reference build composes them
#   LAUNCH        ${HOST_LAUNCHER}, empty without a launcher
#   LLVM_RULES    the rules files, a prerequisite of the records
#
# The launcher is configuration of the build host, not of the products:
# it is not part of the build record (llvm.config.mk), on which every
# object depends, so enabling or disabling ccache never invalidates an
# object.  A launcher must run the command it is given unchanged; ccache
# does, and its cache key holds the compiler identity, the arguments and
# the preprocessed input.
#

.MAIN: all
.SUFFIXES:

LLVM_BUILD_TYPE=	release
LLVM_TARGETS=		X86 AArch64 AMDGPU
LLVM_DEFAULT_TARGET_TRIPLE=	x86_64-pc-solaris2.11
LLVM_ZLIB=		no
LLVM_ZSTD=		no

LLVM_SRC:=	${_SRC_TOP_}/contrib/llvm
OBJDIR:=	${.OBJDIR:tA}
GENDIR=		${OBJDIR}/gen
LLVM_BINDIR=	${OBJDIR}/bin

LLVM_VERSION_MAJOR=	23
LLVM_VERSION_MINOR=	1
LLVM_VERSION_PATCH=	8
CLANG_VERSION_MAJOR=	${LLVM_VERSION_MAJOR}
RESDIR=		${OBJDIR}/lib/clang/${LLVM_VERSION_MAJOR}/include
AWK=		awk

.if ${LLVM_BUILD_TYPE} != "release" && ${LLVM_BUILD_TYPE} != "debug"
.error LLVM_BUILD_TYPE must be release or debug, not "${LLVM_BUILD_TYPE}"
.endif
.for v in LLVM_ZLIB LLVM_ZSTD
.if ${${v}} != "yes" && ${${v}} != "no"
.error ${v} must be yes or no, not "${${v}}"
.endif
.endfor
.if empty(LLVM_TARGETS)
.error LLVM_TARGETS is empty
.endif
.for t in ${LLVM_TARGETS}
.if !exists(${LLVM_SRC}/llvm/lib/Target/${t}/)
.error code-generation target ${t} is not present in ${LLVM_SRC}
.endif
.endfor
.if !exists(${LLVM_SRC}/llvm/include/llvm/Config/)
.error ${LLVM_SRC} is not an LLVM source tree
.endif
# The paths are written into make(1) command lines unquoted.
.for d in ${LLVM_SRC} ${LLVM_TOOLS} ${OBJDIR}
.if !empty(d:C/[-A-Za-z0-9_.\/+]//g)
.error unsupported character in path ${d} (letters, digits and _ . / + -)
.endif
.endfor

# Host-dependent compilation definitions (llvm/CMakeLists.txt,
# llvm/cmake/config-ix.cmake).  glibc is told apart by its own macro; the
# preprocessor runs only on Linux hosts.
PROBE_DEFS=
SUNOS_INCS=
SUNOS_LIBS=
.if !empty(HOST_OSTYPE:MLinux-*)
_LLVM_GLIBC!=	{ printf '\043include <stdio.h>\n\043ifdef __GLIBC__\n'; \
		printf 'IS_GLIBC\n\043endif\n'; \
		printf '\043if defined(__LP64__) || defined(_LP64)\n'; \
		printf 'IS_LP64\n\043endif\n'; } | \
		${HOST_CC} ${HOST_CPPFLAGS} -E - 2>/dev/null | \
		grep '^IS_' || true
.if !empty(_LLVM_GLIBC:MIS_GLIBC)
PROBE_DEFS=	-D_GNU_SOURCE
.if empty(_LLVM_GLIBC:MIS_LP64)
PROBE_DEFS+=	-D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64
.endif
.endif
.elif !empty(HOST_OSTYPE:MSunOS-*)
PROBE_DEFS=	-D_FILE_OFFSET_BITS=64
SUNOS_INCS=	-I${LLVM_SRC}/llvm/include/llvm/Support/Solaris
SUNOS_LIBS=	-lkstat -lsocket
.endif

.if ${LLVM_BUILD_TYPE} == "release"
OPTFLAGS=	-O2 -DNDEBUG
DAGISEL_FLAGS=	-omit-comments
.else
OPTFLAGS=	-O0 -g -D_DEBUG
DAGISEL_FLAGS=
.endif
# llvm/cmake/modules/HandleLLVMOptions.cmake: -O on SunOS SPARC hosts,
# whose -O2/-O3 TLS sequences break executables (GCC PR target/96607).
.if !empty(HOST_OSTYPE:MSunOS-*-sparc*) && ${LLVM_BUILD_TYPE} == "release"
OPTFLAGS=	-O -DNDEBUG
.endif
_STDC_DEFS=	CONSTANT FORMAT LIMIT
DEFS=		${_STDC_DEFS:@m@-D__STDC_${m}_MACROS@}
.if !empty(PROBE_DEFS)
DEFS:=		${PROBE_DEFS} ${DEFS}
.endif
.if !empty(SUNOS_INCS)
DEFS+=		${SUNOS_INCS}
.endif
CSTD=		-std=gnu11
CXXSTD=		-std=c++17 -fno-exceptions -fno-rtti
WARNFLAGS=	-Wall -Wno-unused-parameter

CPPFLAGS_BASE=	-I${GENDIR}/include -I${LLVM_SRC}/llvm/include ${DEFS} \
		${HOST_CPPFLAGS}
CXXFLAGS_ALL=	${CXXSTD} ${OPTFLAGS} ${WARNFLAGS} ${HOST_CXXFLAGS}
CFLAGS_ALL=	${CSTD} ${OPTFLAGS} ${WARNFLAGS} ${HOST_CFLAGS}
DEPFLAGS=	-MD -MP

LAUNCH=		${HOST_LAUNCHER}

_RULES=		build defs config tablegen compile lib prog headers install \
		targets
LLVM_RULES=	${_RULES:@r@${TOOLS_MK}/llvm.${r}.mk@}
