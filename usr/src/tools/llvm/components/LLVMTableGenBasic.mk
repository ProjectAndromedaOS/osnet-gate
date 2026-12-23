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

# LLVMTableGenBasic: TableGen backends needed by llvm-min-tblgen
# (CMake OBJECT library).
# Declared in llvm/utils/TableGen/Basic/CMakeLists.txt
# (add_llvm_library, line 11);
# sources in declaration order.
COMPONENTS.bootstrap+=	LLVMTableGenBasic
KIND.LLVMTableGenBasic=	objects
DIR.LLVMTableGenBasic=	llvm/utils/TableGen/Basic
CPPFLAGS.LLVMTableGenBasic=	-I${LLVM_SRC}/llvm/utils/TableGen
DEFS.LLVMTableGenBasic=	-DLLVM_BUILD_STATIC
SRCS.LLVMTableGenBasic= \
	ARMTargetDefEmitter.cpp \
	Attributes.cpp \
	CodeGenIntrinsics.cpp \
	DirectiveEmitter.cpp \
	IntrinsicEmitter.cpp \
	RISCVTargetDefEmitter.cpp \
	RuntimeLibcallsEmitter.cpp \
	RuntimeLibcalls.cpp \
	SDNodeProperties.cpp \
	TableGen.cpp \
	TargetFeaturesEmitter.cpp \
	TargetLibraryInfoEmitter.cpp \
	VTEmitter.cpp
