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
# usr/src/tools/llvm/Makefile: the LLVM host toolchain (LLVM, Clang, LLD
# and the LLVM utilities for the build host).  README.md describes the
# build.
#

.include <sunos.obj.mk>

# A make whose system directory is not usr/src/share/mk reads other
# shared makefiles, and the checks of sunos.own.mk do not run.
.if ${_SRC_TOP_:U} != ${.PARSEDIR:tA:H:H}
.error the shared makefiles were not read from\
    ${.PARSEDIR:tA:H:H}/share/mk: run TOOLDIR/bin/nbmake\
    (usr/src/tools/make)
.endif

LLVM_TOOLS:=	${.PARSEDIR:tA}
TOOLS_MK:=	${_SRC_TOP_}/tools/mk

.include "${LLVM_TOOLS}/llvm.build.mk"
