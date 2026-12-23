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

# llvm-tblgen: full LLVM TableGen.
# Declared in llvm/utils/TableGen/CMakeLists.txt (add_tablegen, line 31);
# sources in declaration order.
COMPONENTS.bootstrap+=	llvm-tblgen
KIND.llvm-tblgen=	program
DIR.llvm-tblgen=	llvm/utils/TableGen
CPPFLAGS.llvm-tblgen=	-I${LLVM_SRC}/llvm/utils/TableGen
DEFS.llvm-tblgen=	-DLLVM_BUILD_STATIC
NEEDS.llvm-tblgen=	intrinsics_gen
OBJECTS.llvm-tblgen= \
	LLVMTableGenBasic \
	LLVMTableGenCommon
SRCS.llvm-tblgen= \
	AsmMatcherEmitter.cpp \
	AsmWriterEmitter.cpp \
	CallingConvEmitter.cpp \
	CodeEmitterGen.cpp \
	CodeGenMapTable.cpp \
	CompressInstEmitter.cpp \
	CTagsEmitter.cpp \
	DAGISelEmitter.cpp \
	DAGISelMatcher.cpp \
	DAGISelMatcherEmitter.cpp \
	DAGISelMatcherGen.cpp \
	DAGISelMatcherOpt.cpp \
	DecoderEmitter.cpp \
	DecoderTableEmitter.cpp \
	DecoderTree.cpp \
	DFAEmitter.cpp \
	DFAPacketizerEmitter.cpp \
	DisassemblerEmitter.cpp \
	DXILEmitter.cpp \
	ExegesisEmitter.cpp \
	FastISelEmitter.cpp \
	GlobalISelCombinerEmitter.cpp \
	GlobalISelEmitter.cpp \
	InstrDocsEmitter.cpp \
	InstrInfoEmitter.cpp \
	llvm-tblgen.cpp \
	MacroFusionPredicatorEmitter.cpp \
	OptionParserEmitter.cpp \
	OptionRSTEmitter.cpp \
	PseudoLoweringEmitter.cpp \
	RegisterBankEmitter.cpp \
	RegisterInfoEmitter.cpp \
	SDNodeInfoEmitter.cpp \
	SearchableTableEmitter.cpp \
	SubtargetEmitter.cpp \
	WebAssemblyDisassemblerEmitter.cpp \
	X86InstrMappingEmitter.cpp \
	X86DisassemblerTables.cpp \
	X86FoldTablesEmitter.cpp \
	X86MnemonicTables.cpp \
	X86ModRMFilters.cpp \
	X86RecognizableInstr.cpp
LIBS.llvm-tblgen= \
	LLVMCodeGenTypes \
	LLVMTableGen \
	LLVMSupport \
	LLVMDemangle
