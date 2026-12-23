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

# llvm-min-tblgen: minimal TableGen for llvm/include (LLVM_HEADERS).
# Declared in llvm/utils/TableGen/CMakeLists.txt (add_tablegen, line 19);
# sources in declaration order.
COMPONENTS.bootstrap+=	llvm-min-tblgen
KIND.llvm-min-tblgen=	program
DIR.llvm-min-tblgen=	llvm/utils/TableGen
CPPFLAGS.llvm-min-tblgen=	-I${LLVM_SRC}/llvm/utils/TableGen
DEFS.llvm-min-tblgen=	-DLLVM_BUILD_STATIC
OBJECTS.llvm-min-tblgen=	LLVMTableGenBasic
SRCS.llvm-min-tblgen=	llvm-min-tblgen.cpp
LIBS.llvm-min-tblgen= \
	LLVMTableGen \
	LLVMSupport \
	LLVMDemangle
