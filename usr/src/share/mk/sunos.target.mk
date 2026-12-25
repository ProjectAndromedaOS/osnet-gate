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
# sunos.target.mk: target toolchain, for code built for MACHINE_ARCH and
# installed into DESTDIR.  Host tools use sunos.host.mk instead.
#
# Defined here:
#   TARGET_CC, TARGET_CXX, TARGET_AR, TARGET_RANLIB
#                       clang, clang++, llvm-ar and llvm-ranlib: those of
#                       the installed SDK in a native build, those of
#                       TOOLDIR in a cross-build.
#   TARGET_FLAGS        --target=${TARGET_TRIPLE}
#   TARGET_OPTFLAGS     -O2
#   TARGET_DBGFLAGS     -g when MKDEBUG=yes
#   TARGET_UNAVAILABLE  why target code cannot be built, or empty.  While
#                       it is set, build.sh refuses build=DIR and
#                       install=DIR of a component that includes this file
#                       before it takes a build number.
#   target-check        prerequisite of every rule that produces target
#                       code; fails while TARGET_UNAVAILABLE is set.
#
# A native build requires the SDK toolchain.  A cross-build has no target
# sysroot with the C runtime and libraries of the target, so
# TARGET_UNAVAILABLE is always set for it: target code is never built
# against the host headers and libraries.
#

.if !defined(_SUNOS_TARGET_MK_)
_SUNOS_TARGET_MK_=	1

.include <sunos.own.mk>

.if ${NATIVE_BUILD} == "yes"
_TARGET_BINDIR=	${_SDK_BINDIR_}
.else
_TARGET_BINDIR=	${TOOLDIR}/bin
.endif
TARGET_CC=	${_TARGET_BINDIR}/clang
TARGET_CXX=	${_TARGET_BINDIR}/clang++
TARGET_AR=	${_TARGET_BINDIR}/llvm-ar
TARGET_RANLIB=	${_TARGET_BINDIR}/llvm-ranlib
TARGET_FLAGS=	--target=${TARGET_TRIPLE}
TARGET_OPTFLAGS=	-O2
.if ${MKDEBUG} == "yes"
TARGET_DBGFLAGS=	-g
.else
TARGET_DBGFLAGS=
.endif

.if ${NATIVE_BUILD} == "yes"
TARGET_UNAVAILABLE=
.for t in TARGET_CC TARGET_CXX TARGET_AR TARGET_RANLIB
.if empty(TARGET_UNAVAILABLE) && !exists(${${t}})
TARGET_UNAVAILABLE=	${${t}} is not installed: a native build needs\
    the toolchain of the Andromeda SDK (developer/llvm,\
    developer/llvm/clang, developer/llvm/lld)
.endif
.endfor
.else
TARGET_UNAVAILABLE=	a cross-build for ${TARGET_TRIPLE} needs the\
    target sysroot and runtime, which do not exist yet
.endif

target-check: .PHONY
.if !empty(TARGET_UNAVAILABLE)
	@echo "${.CURDIR:S,^${_SRC_TOP_}/,,}: target construction is not" \
	    "available: "${TARGET_UNAVAILABLE:Q} >&2; exit 1
.endif

.endif	# !defined(_SUNOS_TARGET_MK_)
