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

# LLVMTableGenCommon: shared TableGen backend code
# (CMake STATIC OBJECT library).
# Declared in llvm/utils/TableGen/Common/CMakeLists.txt
# (add_llvm_library, line 13);
# sources in declaration order.
COMPONENTS.bootstrap+=	LLVMTableGenCommon
KIND.LLVMTableGenCommon=	objects
DIR.LLVMTableGenCommon=	llvm/utils/TableGen/Common
CPPFLAGS.LLVMTableGenCommon=	-I${LLVM_SRC}/llvm/utils/TableGen
DEFS.LLVMTableGenCommon=	-DLLVM_BUILD_STATIC
NEEDS.LLVMTableGenCommon= \
	vt_gen \
	intrinsics_gen
SRCS.LLVMTableGenCommon= \
	GlobalISel/MatchTable/MatchTable.cpp \
	GlobalISel/MatchTable/Matchers.cpp \
	GlobalISel/MatchTable/Types.cpp \
	GlobalISel/CodeExpander.cpp \
	GlobalISel/CombinerUtils.cpp \
	GlobalISel/CXXPredicates.cpp \
	GlobalISel/GlobalISelMatchTableExecutorEmitter.cpp \
	GlobalISel/PatternParser.cpp \
	GlobalISel/Patterns.cpp \
	AsmWriterInst.cpp \
	CodeGenDAGPatterns.cpp \
	CodeGenHwModes.cpp \
	CodeGenInstAlias.cpp \
	CodeGenInstruction.cpp \
	CodeGenRegisters.cpp \
	CodeGenSchedule.cpp \
	CodeGenTarget.cpp \
	InfoByHwMode.cpp \
	InstructionEncoding.cpp \
	OptEmitter.cpp \
	PredicateExpander.cpp \
	SubtargetFeatureInfo.cpp \
	Types.cpp \
	Utils.cpp \
	VarLenCodeEmitterGen.cpp
