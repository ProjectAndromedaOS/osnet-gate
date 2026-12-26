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
# llvm.defs.mk: options and common definitions of the LLVM host build.
#
# LLVM_BUILD_TYPE, LLVM_TARGETS, LLVM_DEFAULT_TARGET_TRIPLE, LLVM_ZLIB and
# LLVM_ZSTD are not public configuration.  They are global assignments,
# so the environment never changes them.  LLVM_HOST_TRIPLE is derived
# from the build host by llvm.config.mk and cannot be set.  Target
# properties are never derived from the host.
#
# The launcher is not part of the build record (llvm.config.mk), on which
# every object depends, so enabling or disabling ccache never invalidates
# an object.  A launcher must run the command it is given unchanged;
# ccache does, and its cache key holds the compiler identity, the
# arguments and the preprocessed input.
#

.MAIN: all
.SUFFIXES:

LLVM_BUILD_TYPE=	release
LLVM_TARGETS=		X86 AArch64 AMDGPU
LLVM_DEFAULT_TARGET_TRIPLE=	x86_64-unknown-andromeda
LLVM_ZLIB=		no
LLVM_ZSTD=		no

LLVM_SRC:=	${_SRC_TOP_}/contrib/llvm
OBJDIR:=	${.OBJDIR:tA}
GENDIR=		${OBJDIR}/gen
LLVM_BINDIR=	${OBJDIR}/bin

# The imported release: Version of [llvm] in usr/src/contrib/CONTRIB.
LLVM_VERSION_MAJOR=	23
LLVM_VERSION_MINOR=	1
LLVM_VERSION_PATCH=	8
CLANG_VERSION_MAJOR=	${LLVM_VERSION_MAJOR}
# clang finds its resource headers in ../lib/clang/MAJOR of its executable.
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
# llvm/cmake/config-ix.cmake).  On Linux hosts they are the result of the
# glibc check of llvm.config.mk, read when a command uses them.
PROBE_DEFS=
SUNOS_INCS=
SUNOS_LIBS=
.if !empty(HOST_OSTYPE:MLinux-*)
PROBE_DEFS=	${:!cat ${OBJDIR}/config/probe/glibc 2>/dev/null || :!}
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
DEFS=		${:U${PROBE_DEFS} ${_STDC_DEFS:@m@-D__STDC_${m}_MACROS@} \
		${SUNOS_INCS}:M*}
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
LLVM_RULES=	${_RULES:@r@${LLVM_TOOLS}/llvm.${r}.mk@}
