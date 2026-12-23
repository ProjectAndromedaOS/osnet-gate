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
# sunos.target.mk: the Andromeda target toolchain, for the programs,
# libraries and data that a component builds for the target (MACHINE,
# MACHINE_ARCH, TARGET_TRIPLE of sunos.own.mk) and installs into DESTDIR.
# Host tools never include it: they use sunos.host.mk.
#
# Defined here (internal; mk.conf configures none of them):
#   TARGET_CC TARGET_CXX TARGET_AR TARGET_RANLIB
#                  the integrated LLVM toolchain of TOOLDIR: clang,
#                  clang++, llvm-ar and llvm-ranlib, invoked directly
#   TARGET_FLAGS   --target=${TARGET_TRIPLE}
#   TARGET_OPTFLAGS  -O2
#   TARGET_DBGFLAGS  -g when MKDEBUG=yes
#   TARGET_UNAVAILABLE  empty when target code can be built; otherwise
#                  why it cannot.  build.sh refuses build=DIR and
#                  install=DIR of a component that includes this file
#                  while it is set, before a build number is taken, and
#                  target-check (below) fails with it.
#   target-check   a target that every rule producing target code
#                  depends on.
#
# Target code needs what is not implemented yet: LLVM recognising the
# Andromeda triple as its own operating system, the target sysroot (its
# relation to DESTDIR is decided with that work, see mk.conf), and the
# C runtime and libraries of the target.  Until then TARGET_UNAVAILABLE
# is set unconditionally; the work that provides them replaces it with
# the checks of what it provides.  Nothing is built for the target with
# the host toolchain or with a Solaris triple in the meantime.
#

.if !defined(_SUNOS_TARGET_MK_)
_SUNOS_TARGET_MK_=	1

.include <sunos.own.mk>

TARGET_CC=	${TOOLDIR}/bin/clang
TARGET_CXX=	${TOOLDIR}/bin/clang++
TARGET_AR=	${TOOLDIR}/bin/llvm-ar
TARGET_RANLIB=	${TOOLDIR}/bin/llvm-ranlib
TARGET_FLAGS=	--target=${TARGET_TRIPLE}
TARGET_OPTFLAGS=	-O2
.if ${MKDEBUG} == "yes"
TARGET_DBGFLAGS=	-g
.else
TARGET_DBGFLAGS=
.endif

TARGET_UNAVAILABLE=	the Andromeda target toolchain is not implemented\
    yet: LLVM does not recognise ${TARGET_TRIPLE}, and the target\
    sysroot and runtime do not exist

target-check: .PHONY
.if !empty(TARGET_UNAVAILABLE)
	@echo "${.CURDIR:S,^${_SRC_TOP_}/,,}: target construction is not" \
	    "available: "${TARGET_UNAVAILABLE:Q} >&2; exit 1
.endif

.endif	# !defined(_SUNOS_TARGET_MK_)
