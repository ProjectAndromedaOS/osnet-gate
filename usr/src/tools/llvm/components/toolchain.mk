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

# Components of the host LLVM toolchain beyond the compiler: the link
# closure of the roots
# lld llvm-ar llvm-nm llvm-objdump llvm-objcopy llvm-readobj llvm-size
# llvm-strings llvm-symbolizer llvm-dwarfdump llvm-cxxfilt llvm-profdata
# llvm-cov llvm-as llvm-dis llvm-link llc opt llvm-mc
# for the code-generation targets X86 AArch64 AMDGPU,
# derived from the CMake declarations of usr/src/contrib/llvm by
# usr/src/contrib/llvm/andromeda/scripts/components.py -o toolchain.
# Regenerate and review on every LLVM upgrade.  Components that another
# description (components/compiler.mk or a hand-written bootstrap
# description) holds are not repeated here; the generator checks that
# their sources match the CMake declaration.  GROUP names the make target
# that builds a product (see the tools README); the variables are
# documented in the rules files of usr/src/tools/llvm: llvm.compile.mk and
# llvm.prog.mk.  Paths: ${LLVM_SRC} is the LLVM source tree, ${GENDIR}
# the generated directory.

# lldCommon: add_lld_library,
# lld/Common/CMakeLists.txt line 25.
COMPONENTS.toolchain+=	lldCommon
KIND.lldCommon=	library
DIR.lldCommon=	lld/Common
INCLUDES.lldCommon= \
	${GENDIR}/tools/lld/Common \
	${LLVM_SRC}/lld/Common \
	${LLVM_SRC}/lld/include \
	${GENDIR}/tools/lld/include \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.lldCommon= \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen \
	vt_gen
SRCS.lldCommon= \
	Args.cpp \
	CommonLinkerContext.cpp \
	DriverDispatcher.cpp \
	DWARF.cpp \
	ErrorHandler.cpp \
	Filesystem.cpp \
	Memory.cpp \
	Reproduce.cpp \
	Strings.cpp \
	TargetOptionsCommandFlags.cpp \
	Timer.cpp \
	Utils.cpp \
	Version.cpp

# LLVMDTLTO: add_llvm_component_library,
# llvm/lib/DTLTO/CMakeLists.txt line 1.
COMPONENTS.toolchain+=	LLVMDTLTO
KIND.LLVMDTLTO=	library
DIR.LLVMDTLTO=	llvm/lib/DTLTO
INCLUDES.LLVMDTLTO= \
	${GENDIR}/lib/DTLTO \
	${LLVM_SRC}/llvm/lib/DTLTO \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.LLVMDTLTO= \
	analysis_gen \
	intrinsics_gen \
	omp_gen \
	target_parser_gen \
	vt_gen
SRCS.LLVMDTLTO= \
	DTLTOInputFiles.cpp \
	DTLTO.cpp \
	DTLTODistributionDriver.cpp

# lldELF: add_lld_library,
# lld/ELF/CMakeLists.txt line 21.
COMPONENTS.toolchain+=	lldELF
KIND.lldELF=	library
DIR.lldELF=	lld/ELF
INCLUDES.lldELF= \
	${GENDIR}/tools/lld/ELF \
	${LLVM_SRC}/lld/ELF \
	${LLVM_SRC}/lld/include \
	${GENDIR}/tools/lld/include \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.lldELF= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	ELFOptionsTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	omp_gen \
	target_parser_gen \
	vt_gen
SRCS.lldELF= \
	AArch64ErrataFix.cpp \
	Arch/AArch64.cpp \
	Arch/AMDGPU.cpp \
	Arch/ARM.cpp \
	Arch/AVR.cpp \
	Arch/Hexagon.cpp \
	Arch/LoongArch.cpp \
	Arch/Mips.cpp \
	Arch/MipsArchTree.cpp \
	Arch/MSP430.cpp \
	Arch/PPC.cpp \
	Arch/PPC64.cpp \
	Arch/RISCV.cpp \
	Arch/SPARCV9.cpp \
	Arch/SystemZ.cpp \
	Arch/X86.cpp \
	Arch/X86_64.cpp \
	ARMErrataFix.cpp \
	BPSectionOrderer.cpp \
	CallGraphSort.cpp \
	DWARF.cpp \
	Driver.cpp \
	DriverUtils.cpp \
	EhFrame.cpp \
	ICF.cpp \
	InputFiles.cpp \
	InputSection.cpp \
	LTO.cpp \
	LinkerScript.cpp \
	MapFile.cpp \
	MarkLive.cpp \
	OutputSections.cpp \
	Relocations.cpp \
	ScriptLexer.cpp \
	ScriptParser.cpp \
	SymbolTable.cpp \
	Symbols.cpp \
	SyntheticSections.cpp \
	Target.cpp \
	Thunks.cpp \
	Writer.cpp

# lld: add_lld_tool,
# lld/tools/lld/CMakeLists.txt line 6.
COMPONENTS.toolchain+=	lld
KIND.lld=	program
DIR.lld=	lld/tools/lld
INCLUDES.lld= \
	${GENDIR}/tools/lld/tools/lld \
	${LLVM_SRC}/lld/tools/lld \
	${LLVM_SRC}/lld/include \
	${GENDIR}/tools/lld/include \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.lld=	-DLLVM_BUILD_STATIC
NEEDS.lld= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	ELFOptionsTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	omp_gen \
	target_parser_gen \
	vt_gen
SRCS.lld=	lld.cpp
GSRCS.lld=	tools/lld/tools/lld/lld-driver.cpp
LINKS.lld=	ld.lld
LIBS.lld= \
	lldELF \
	LLVMDTLTO \
	LLVMLTO \
	LLVMPlugins \
	LLVMExtensions \
	LLVMAMDGPUDisassembler \
	LLVMAMDGPUAsmParser \
	LLVMAMDGPUCodeGen \
	LLVMMIRParser \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAMDGPUInfo \
	LLVMAArch64Disassembler \
	LLVMAArch64AsmParser \
	LLVMAArch64CodeGen \
	LLVMPasses \
	LLVMHipStdPar \
	LLVMCoroutines \
	LLVMipo \
	LLVMVectorize \
	LLVMSandboxIR \
	LLVMLinker \
	LLVMFrontendOpenMP \
	LLVMFrontendDirective \
	LLVMFrontendAtomic \
	LLVMFrontendOffloading \
	LLVMObjectYAML \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86Disassembler \
	LLVMX86AsmParser \
	LLVMX86CodeGen \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMInstrumentation \
	LLVMIRPrinter \
	LLVMGlobalISel \
	LLVMSelectionDAG \
	LLVMCFGuard \
	LLVMAsmPrinter \
	lldCommon \
	LLVMOption \
	LLVMCodeGen \
	LLVMTarget \
	LLVMScalarOpts \
	LLVMInstCombine \
	LLVMAggressiveInstCombine \
	LLVMObjCARCOpts \
	LLVMTransformUtils \
	LLVMCodeGenTypes \
	LLVMCGData \
	LLVMBitWriter \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.lld=	lld

# LLVMDlltoolDriver: add_llvm_component_library,
# llvm/lib/ToolDrivers/llvm-dlltool/CMakeLists.txt line 5.
COMPONENTS.toolchain+=	LLVMDlltoolDriver
KIND.LLVMDlltoolDriver=	library
DIR.LLVMDlltoolDriver=	llvm/lib/ToolDrivers/llvm-dlltool
INCLUDES.LLVMDlltoolDriver= \
	${GENDIR}/lib/ToolDrivers/llvm-dlltool \
	${LLVM_SRC}/llvm/lib/ToolDrivers/llvm-dlltool \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.LLVMDlltoolDriver= \
	DllOptionsTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.LLVMDlltoolDriver=	DlltoolDriver.cpp

# LLVMLibDriver: add_llvm_component_library,
# llvm/lib/ToolDrivers/llvm-lib/CMakeLists.txt line 13.
COMPONENTS.toolchain+=	LLVMLibDriver
KIND.LLVMLibDriver=	library
DIR.LLVMLibDriver=	llvm/lib/ToolDrivers/llvm-lib
INCLUDES.LLVMLibDriver= \
	${GENDIR}/lib/ToolDrivers/llvm-lib \
	${LLVM_SRC}/llvm/lib/ToolDrivers/llvm-lib \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.LLVMLibDriver= \
	LibOptionsTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.LLVMLibDriver=	LibDriver.cpp

# llvm-ar: add_llvm_tool,
# llvm/tools/llvm-ar/CMakeLists.txt line 14.
COMPONENTS.toolchain+=	llvm-ar
KIND.llvm-ar=	program
DIR.llvm-ar=	llvm/tools/llvm-ar
INCLUDES.llvm-ar= \
	${GENDIR}/tools/llvm-ar \
	${LLVM_SRC}/llvm/tools/llvm-ar \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-ar=	-DLLVM_BUILD_STATIC
NEEDS.llvm-ar= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	DllOptionsTableGen \
	LibOptionsTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen \
	vt_gen
SRCS.llvm-ar=	llvm-ar.cpp
GSRCS.llvm-ar=	tools/llvm-ar/llvm-ar-driver.cpp
LINKS.llvm-ar= \
	llvm-ranlib \
	llvm-lib \
	llvm-dlltool
LIBS.llvm-ar= \
	LLVMLibDriver \
	LLVMDlltoolDriver \
	LLVMOption \
	LLVMAMDGPUAsmParser \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMAMDGPUInfo \
	LLVMAArch64AsmParser \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86AsmParser \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMCodeGenTypes \
	LLVMMCParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-ar=	utilities

# llvm-nm: add_llvm_tool,
# llvm/tools/llvm-nm/CMakeLists.txt line 20.
COMPONENTS.toolchain+=	llvm-nm
KIND.llvm-nm=	program
DIR.llvm-nm=	llvm/tools/llvm-nm
INCLUDES.llvm-nm= \
	${GENDIR}/tools/llvm-nm \
	${LLVM_SRC}/llvm/tools/llvm-nm \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-nm=	-DLLVM_BUILD_STATIC
NEEDS.llvm-nm= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	NmOptsTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen \
	vt_gen
SRCS.llvm-nm=	llvm-nm.cpp
GSRCS.llvm-nm=	tools/llvm-nm/llvm-nm-driver.cpp
LIBS.llvm-nm= \
	LLVMOption \
	LLVMAMDGPUAsmParser \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMAMDGPUInfo \
	LLVMAArch64AsmParser \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86AsmParser \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMCodeGenTypes \
	LLVMMCParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-nm=	utilities

# LLVMHTTP: add_llvm_library,
# llvm/lib/HTTP/CMakeLists.txt line 17.
COMPONENTS.toolchain+=	LLVMHTTP
KIND.LLVMHTTP=	library
DIR.LLVMHTTP=	llvm/lib/HTTP
INCLUDES.LLVMHTTP= \
	${GENDIR}/lib/HTTP \
	${LLVM_SRC}/llvm/lib/HTTP \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
SRCS.LLVMHTTP= \
	HTTPClient.cpp \
	HTTPServer.cpp \
	StreamedHTTPResponseHandler.cpp

# LLVMDebuginfod: add_llvm_library,
# llvm/lib/Debuginfod/CMakeLists.txt line 8.
COMPONENTS.toolchain+=	LLVMDebuginfod
KIND.LLVMDebuginfod=	library
DIR.LLVMDebuginfod=	llvm/lib/Debuginfod
INCLUDES.LLVMDebuginfod= \
	${GENDIR}/lib/Debuginfod \
	${LLVM_SRC}/llvm/lib/Debuginfod \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.LLVMDebuginfod= \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.LLVMDebuginfod= \
	BuildIDFetcher.cpp \
	Debuginfod.cpp

# llvm-objdump: add_llvm_tool,
# llvm/tools/llvm-objdump/CMakeLists.txt line 27.
COMPONENTS.toolchain+=	llvm-objdump
KIND.llvm-objdump=	program
DIR.llvm-objdump=	llvm/tools/llvm-objdump
INCLUDES.llvm-objdump= \
	${GENDIR}/tools/llvm-objdump \
	${LLVM_SRC}/llvm/tools/llvm-objdump \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-objdump=	-DLLVM_BUILD_STATIC
NEEDS.llvm-objdump= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	ObjdumpOptsTableGen \
	OtoolOptsTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen \
	vt_gen
SRCS.llvm-objdump= \
	llvm-objdump.cpp \
	SourcePrinter.cpp \
	COFFDump.cpp \
	DXContainerDump.cpp \
	ELFDump.cpp \
	MachODump.cpp \
	OffloadDump.cpp \
	WasmDump.cpp \
	XCOFFDump.cpp
GSRCS.llvm-objdump=	tools/llvm-objdump/llvm-objdump-driver.cpp
LINKS.llvm-objdump=	llvm-otool
LIBS.llvm-objdump= \
	LLVMDebuginfod \
	LLVMHTTP \
	LLVMOption \
	LLVMAMDGPUDisassembler \
	LLVMAArch64Disassembler \
	LLVMX86Disassembler \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMAMDGPUInfo \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMCodeGenTypes \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-objdump=	utilities

# LLVMObjCopy: add_llvm_component_library,
# llvm/lib/ObjCopy/CMakeLists.txt line 44.
COMPONENTS.toolchain+=	LLVMObjCopy
KIND.LLVMObjCopy=	library
DIR.LLVMObjCopy=	llvm/lib/ObjCopy
INCLUDES.LLVMObjCopy= \
	${GENDIR}/lib/ObjCopy \
	${LLVM_SRC}/llvm/lib/ObjCopy \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.LLVMObjCopy= \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.LLVMObjCopy= \
	Archive.cpp \
	DXContainer/DXContainerObjcopy.cpp \
	DXContainer/DXContainerObject.cpp \
	DXContainer/DXContainerReader.cpp \
	DXContainer/DXContainerWriter.cpp \
	CommonConfig.cpp \
	ObjCopy.cpp \
	ConfigManager.cpp \
	COFF/COFFObjcopy.cpp \
	COFF/COFFObject.cpp \
	COFF/COFFReader.cpp \
	COFF/COFFWriter.cpp \
	ELF/ELFObjcopy.cpp \
	ELF/ELFObject.cpp \
	MachO/MachOObjcopy.cpp \
	MachO/MachOReader.cpp \
	MachO/MachOWriter.cpp \
	MachO/MachOLayoutBuilder.cpp \
	MachO/MachOObject.cpp \
	wasm/WasmObject.cpp \
	wasm/WasmReader.cpp \
	wasm/WasmWriter.cpp \
	wasm/WasmObjcopy.cpp \
	XCOFF/XCOFFObjcopy.cpp \
	XCOFF/XCOFFReader.cpp \
	XCOFF/XCOFFWriter.cpp

# llvm-objcopy: add_llvm_tool,
# llvm/tools/llvm-objcopy/CMakeLists.txt line 31.
COMPONENTS.toolchain+=	llvm-objcopy
KIND.llvm-objcopy=	program
DIR.llvm-objcopy=	llvm/tools/llvm-objcopy
INCLUDES.llvm-objcopy= \
	${GENDIR}/tools/llvm-objcopy \
	${LLVM_SRC}/llvm/tools/llvm-objcopy \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-objcopy=	-DLLVM_BUILD_STATIC
NEEDS.llvm-objcopy= \
	BitcodeStripOptsTableGen \
	ExtractBundleEntryOptsTableGen \
	InstallNameToolOptsTableGen \
	ObjcopyOptsTableGen \
	StripOptsTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-objcopy= \
	ObjcopyOptions.cpp \
	llvm-objcopy.cpp
GSRCS.llvm-objcopy=	tools/llvm-objcopy/llvm-objcopy-driver.cpp
LINKS.llvm-objcopy= \
	llvm-install-name-tool \
	llvm-bitcode-strip \
	llvm-strip \
	llvm-extract-bundle-entry
LIBS.llvm-objcopy= \
	LLVMOption \
	LLVMObjCopy \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMBitstreamReader \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-objcopy=	utilities

# llvm-readobj: add_llvm_tool,
# llvm/tools/llvm-readobj/CMakeLists.txt line 16.
COMPONENTS.toolchain+=	llvm-readobj
KIND.llvm-readobj=	program
DIR.llvm-readobj=	llvm/tools/llvm-readobj
INCLUDES.llvm-readobj= \
	${GENDIR}/tools/llvm-readobj \
	${LLVM_SRC}/llvm/tools/llvm-readobj \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-readobj=	-DLLVM_BUILD_STATIC
NEEDS.llvm-readobj= \
	ReadobjOptsTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-readobj= \
	ARMWinEHPrinter.cpp \
	COFFDumper.cpp \
	COFFImportDumper.cpp \
	ELFDumper.cpp \
	llvm-readobj.cpp \
	MachODumper.cpp \
	ObjDumper.cpp \
	WasmDumper.cpp \
	Win64EHDumper.cpp \
	WindowsResourceDumper.cpp \
	XCOFFDumper.cpp
GSRCS.llvm-readobj=	tools/llvm-readobj/llvm-readobj-driver.cpp
LINKS.llvm-readobj=	llvm-readelf
LIBS.llvm-readobj= \
	LLVMOption \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMDebugInfoDWARFLowLevel \
	LLVMDebugInfoCodeView \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-readobj=	utilities

# llvm-size: add_llvm_tool,
# llvm/tools/llvm-size/CMakeLists.txt line 12.
COMPONENTS.toolchain+=	llvm-size
KIND.llvm-size=	program
DIR.llvm-size=	llvm/tools/llvm-size
INCLUDES.llvm-size= \
	${GENDIR}/tools/llvm-size \
	${LLVM_SRC}/llvm/tools/llvm-size \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-size=	-DLLVM_BUILD_STATIC
NEEDS.llvm-size= \
	SizeOptsTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-size=	llvm-size.cpp
GSRCS.llvm-size=	tools/llvm-size/llvm-size-driver.cpp
LIBS.llvm-size= \
	LLVMOption \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMBitstreamReader \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-size=	utilities

# llvm-strings: add_llvm_tool,
# llvm/tools/llvm-strings/CMakeLists.txt line 12.
COMPONENTS.toolchain+=	llvm-strings
KIND.llvm-strings=	program
DIR.llvm-strings=	llvm/tools/llvm-strings
INCLUDES.llvm-strings= \
	${GENDIR}/tools/llvm-strings \
	${LLVM_SRC}/llvm/tools/llvm-strings \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-strings=	-DLLVM_BUILD_STATIC
NEEDS.llvm-strings= \
	StringsOptsTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-strings=	llvm-strings.cpp
LIBS.llvm-strings= \
	LLVMOption \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-strings=	utilities

# llvm-symbolizer: add_llvm_tool,
# llvm/tools/llvm-symbolizer/CMakeLists.txt line 18.
COMPONENTS.toolchain+=	llvm-symbolizer
KIND.llvm-symbolizer=	program
DIR.llvm-symbolizer=	llvm/tools/llvm-symbolizer
INCLUDES.llvm-symbolizer= \
	${GENDIR}/tools/llvm-symbolizer \
	${LLVM_SRC}/llvm/tools/llvm-symbolizer \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-symbolizer=	-DLLVM_BUILD_STATIC
NEEDS.llvm-symbolizer= \
	SymbolizerOptsTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-symbolizer=	llvm-symbolizer.cpp
GSRCS.llvm-symbolizer=	tools/llvm-symbolizer/llvm-symbolizer-driver.cpp
LINKS.llvm-symbolizer=	llvm-addr2line
LIBS.llvm-symbolizer= \
	LLVMDebuginfod \
	LLVMHTTP \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMOption \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMBitstreamReader \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-symbolizer=	utilities

# llvm-dwarfdump: add_llvm_tool,
# llvm/tools/llvm-dwarfdump/CMakeLists.txt line 15.
COMPONENTS.toolchain+=	llvm-dwarfdump
KIND.llvm-dwarfdump=	program
DIR.llvm-dwarfdump=	llvm/tools/llvm-dwarfdump
INCLUDES.llvm-dwarfdump= \
	${GENDIR}/tools/llvm-dwarfdump \
	${LLVM_SRC}/llvm/tools/llvm-dwarfdump \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-dwarfdump=	-DLLVM_BUILD_STATIC
NEEDS.llvm-dwarfdump= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen \
	vt_gen
SRCS.llvm-dwarfdump= \
	Coverage.cpp \
	SectionSizes.cpp \
	Statistics.cpp \
	llvm-dwarfdump.cpp
LIBS.llvm-dwarfdump= \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMFrontendHLSL \
	LLVMAMDGPUInfo \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMCodeGenTypes \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-dwarfdump=	utilities

# llvm-cxxfilt: add_llvm_tool,
# llvm/tools/llvm-cxxfilt/CMakeLists.txt line 12.
COMPONENTS.toolchain+=	llvm-cxxfilt
KIND.llvm-cxxfilt=	program
DIR.llvm-cxxfilt=	llvm/tools/llvm-cxxfilt
INCLUDES.llvm-cxxfilt= \
	${GENDIR}/tools/llvm-cxxfilt \
	${LLVM_SRC}/llvm/tools/llvm-cxxfilt \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-cxxfilt=	-DLLVM_BUILD_STATIC
NEEDS.llvm-cxxfilt= \
	CxxfiltOptsTableGen \
	target_parser_gen
SRCS.llvm-cxxfilt=	llvm-cxxfilt.cpp
GSRCS.llvm-cxxfilt=	tools/llvm-cxxfilt/llvm-cxxfilt-driver.cpp
LIBS.llvm-cxxfilt= \
	LLVMTargetParser \
	LLVMOption \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-cxxfilt=	utilities

# llvm-profdata: add_llvm_tool,
# llvm/tools/llvm-profdata/CMakeLists.txt line 8.
COMPONENTS.toolchain+=	llvm-profdata
KIND.llvm-profdata=	program
DIR.llvm-profdata=	llvm/tools/llvm-profdata
INCLUDES.llvm-profdata= \
	${GENDIR}/tools/llvm-profdata \
	${LLVM_SRC}/llvm/tools/llvm-profdata \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-profdata=	-DLLVM_BUILD_STATIC
NEEDS.llvm-profdata= \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-profdata=	llvm-profdata.cpp
LIBS.llvm-profdata= \
	LLVMDebuginfod \
	LLVMHTTP \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-profdata=	utilities

# llvm-cov: add_llvm_tool,
# llvm/tools/llvm-cov/CMakeLists.txt line 10.
COMPONENTS.toolchain+=	llvm-cov
KIND.llvm-cov=	program
DIR.llvm-cov=	llvm/tools/llvm-cov
INCLUDES.llvm-cov= \
	${GENDIR}/tools/llvm-cov \
	${LLVM_SRC}/llvm/tools/llvm-cov \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-cov=	-DLLVM_BUILD_STATIC
NEEDS.llvm-cov= \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-cov= \
	llvm-cov.cpp \
	gcov.cpp \
	CodeCoverage.cpp \
	CoverageExporterJson.cpp \
	CoverageExporterLcov.cpp \
	CoverageFilters.cpp \
	CoverageReport.cpp \
	CoverageSummaryInfo.cpp \
	SourceCoverageView.cpp \
	SourceCoverageViewHTML.cpp \
	SourceCoverageViewText.cpp \
	TestingSupport.cpp
LIBS.llvm-cov= \
	LLVMDebuginfod \
	LLVMHTTP \
	LLVMCoverage \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-cov=	utilities

# llvm-as: add_llvm_tool,
# llvm/tools/llvm-as/CMakeLists.txt line 8.
COMPONENTS.toolchain+=	llvm-as
KIND.llvm-as=	program
DIR.llvm-as=	llvm/tools/llvm-as
INCLUDES.llvm-as= \
	${GENDIR}/tools/llvm-as \
	${LLVM_SRC}/llvm/tools/llvm-as \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-as=	-DLLVM_BUILD_STATIC
NEEDS.llvm-as= \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-as=	llvm-as.cpp
LIBS.llvm-as= \
	LLVMBitWriter \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMAsmParser \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-as=	utilities

# llvm-dis: add_llvm_tool,
# llvm/tools/llvm-dis/CMakeLists.txt line 7.
COMPONENTS.toolchain+=	llvm-dis
KIND.llvm-dis=	program
DIR.llvm-dis=	llvm/tools/llvm-dis
INCLUDES.llvm-dis= \
	${GENDIR}/tools/llvm-dis \
	${LLVM_SRC}/llvm/tools/llvm-dis \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-dis=	-DLLVM_BUILD_STATIC
NEEDS.llvm-dis= \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen
SRCS.llvm-dis=	llvm-dis.cpp
LIBS.llvm-dis= \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMBitstreamReader \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-dis=	utilities

# llvm-link: add_llvm_tool,
# llvm/tools/llvm-link/CMakeLists.txt line 14.
COMPONENTS.toolchain+=	llvm-link
KIND.llvm-link=	program
DIR.llvm-link=	llvm/tools/llvm-link
INCLUDES.llvm-link= \
	${GENDIR}/tools/llvm-link \
	${LLVM_SRC}/llvm/tools/llvm-link \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-link=	-DLLVM_BUILD_STATIC
NEEDS.llvm-link= \
	analysis_gen \
	intrinsics_gen \
	omp_gen \
	target_parser_gen
SRCS.llvm-link=	llvm-link.cpp
LIBS.llvm-link= \
	LLVMipo \
	LLVMInstrumentation \
	LLVMVectorize \
	LLVMSandboxIR \
	LLVMFrontendOpenMP \
	LLVMFrontendDirective \
	LLVMFrontendAtomic \
	LLVMFrontendOffloading \
	LLVMObjectYAML \
	LLVMScalarOpts \
	LLVMInstCombine \
	LLVMAggressiveInstCombine \
	LLVMLinker \
	LLVMTransformUtils \
	LLVMBitWriter \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMMCParser \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMFrontendHLSL \
	LLVMBitReader \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-link=	utilities

# llc: add_llvm_tool,
# llvm/tools/llc/CMakeLists.txt line 28.
COMPONENTS.toolchain+=	llc
KIND.llc=	program
DIR.llc=	llvm/tools/llc
INCLUDES.llc= \
	${GENDIR}/tools/llc \
	${LLVM_SRC}/llvm/tools/llc \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llc=	-DLLVM_BUILD_STATIC
NEEDS.llc= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	omp_gen \
	target_parser_gen \
	vt_gen
SRCS.llc= \
	llc.cpp \
	NewPMDriver.cpp
LIBS.llc= \
	LLVMPlugins \
	LLVMAMDGPUCodeGen \
	LLVMMIRParser \
	LLVMAArch64CodeGen \
	LLVMPasses \
	LLVMHipStdPar \
	LLVMCoroutines \
	LLVMipo \
	LLVMVectorize \
	LLVMSandboxIR \
	LLVMLinker \
	LLVMFrontendOpenMP \
	LLVMFrontendDirective \
	LLVMFrontendAtomic \
	LLVMFrontendOffloading \
	LLVMObjectYAML \
	LLVMX86CodeGen \
	LLVMInstrumentation \
	LLVMIRPrinter \
	LLVMGlobalISel \
	LLVMSelectionDAG \
	LLVMCFGuard \
	LLVMAsmPrinter \
	LLVMCodeGen \
	LLVMTarget \
	LLVMScalarOpts \
	LLVMInstCombine \
	LLVMAggressiveInstCombine \
	LLVMObjCARCOpts \
	LLVMTransformUtils \
	LLVMCGData \
	LLVMBitWriter \
	LLVMAMDGPUAsmParser \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMAMDGPUInfo \
	LLVMAArch64AsmParser \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86AsmParser \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMCodeGenTypes \
	LLVMMCParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llc=	utilities

# LLVMOptDriver: add_llvm_library,
# llvm/tools/opt/CMakeLists.txt line 34.
COMPONENTS.toolchain+=	LLVMOptDriver
KIND.LLVMOptDriver=	library
DIR.LLVMOptDriver=	llvm/tools/opt
INCLUDES.LLVMOptDriver= \
	${GENDIR}/tools/opt \
	${LLVM_SRC}/llvm/tools/opt \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.LLVMOptDriver= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	omp_gen \
	target_parser_gen \
	vt_gen
SRCS.LLVMOptDriver= \
	NewPMDriver.cpp \
	optdriver.cpp

# opt: add_llvm_tool,
# llvm/tools/opt/CMakeLists.txt line 43.
COMPONENTS.toolchain+=	opt
KIND.opt=	program
DIR.opt=	llvm/tools/opt
INCLUDES.opt= \
	${GENDIR}/tools/opt \
	${LLVM_SRC}/llvm/tools/opt \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.opt=	-DLLVM_BUILD_STATIC
NEEDS.opt= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	omp_gen \
	target_parser_gen \
	vt_gen
SRCS.opt=	opt.cpp
LIBS.opt= \
	LLVMOptDriver \
	LLVMPlugins \
	LLVMExtensions \
	LLVMAMDGPUCodeGen \
	LLVMMIRParser \
	LLVMAArch64CodeGen \
	LLVMPasses \
	LLVMHipStdPar \
	LLVMCoroutines \
	LLVMipo \
	LLVMVectorize \
	LLVMSandboxIR \
	LLVMLinker \
	LLVMFrontendOpenMP \
	LLVMFrontendDirective \
	LLVMFrontendAtomic \
	LLVMFrontendOffloading \
	LLVMObjectYAML \
	LLVMX86CodeGen \
	LLVMInstrumentation \
	LLVMIRPrinter \
	LLVMGlobalISel \
	LLVMSelectionDAG \
	LLVMCFGuard \
	LLVMAsmPrinter \
	LLVMCodeGen \
	LLVMTarget \
	LLVMScalarOpts \
	LLVMInstCombine \
	LLVMAggressiveInstCombine \
	LLVMObjCARCOpts \
	LLVMTransformUtils \
	LLVMCGData \
	LLVMBitWriter \
	LLVMAMDGPUAsmParser \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMAMDGPUInfo \
	LLVMAArch64AsmParser \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86AsmParser \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMCodeGenTypes \
	LLVMMCParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.opt=	utilities

# LLVMDWARFCFIChecker: add_llvm_component_library,
# llvm/lib/DWARFCFIChecker/CMakeLists.txt line 1.
COMPONENTS.toolchain+=	LLVMDWARFCFIChecker
KIND.LLVMDWARFCFIChecker=	library
DIR.LLVMDWARFCFIChecker=	llvm/lib/DWARFCFIChecker
INCLUDES.LLVMDWARFCFIChecker= \
	${GENDIR}/lib/DWARFCFIChecker \
	${LLVM_SRC}/llvm/lib/DWARFCFIChecker \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
NEEDS.LLVMDWARFCFIChecker= \
	intrinsics_gen \
	target_parser_gen
SRCS.LLVMDWARFCFIChecker= \
	DWARFCFIAnalysis.cpp \
	DWARFCFIFunctionFrameAnalyzer.cpp \
	DWARFCFIFunctionFrameStreamer.cpp \
	DWARFCFIState.cpp

# llvm-mc: add_llvm_tool,
# llvm/tools/llvm-mc/CMakeLists.txt line 13.
COMPONENTS.toolchain+=	llvm-mc
KIND.llvm-mc=	program
DIR.llvm-mc=	llvm/tools/llvm-mc
INCLUDES.llvm-mc= \
	${GENDIR}/tools/llvm-mc \
	${LLVM_SRC}/llvm/tools/llvm-mc \
	${GENDIR}/include \
	${LLVM_SRC}/llvm/include
DEFS.llvm-mc=	-DLLVM_BUILD_STATIC
NEEDS.llvm-mc= \
	AArch64CommonTableGen \
	AMDGPUCommonTableGen \
	X86CommonTableGen \
	analysis_gen \
	intrinsics_gen \
	target_parser_gen \
	vt_gen
SRCS.llvm-mc= \
	llvm-mc.cpp \
	Disassembler.cpp
LIBS.llvm-mc= \
	LLVMDWARFCFIChecker \
	LLVMAMDGPUDisassembler \
	LLVMAArch64Disassembler \
	LLVMX86Disassembler \
	LLVMAMDGPUAsmParser \
	LLVMAMDGPUDesc \
	LLVMAMDGPUUtils \
	LLVMAnalysis \
	LLVMProfileData \
	LLVMSymbolize \
	LLVMDebugInfoBTF \
	LLVMDebugInfoPDB \
	LLVMDebugInfoMSF \
	LLVMDebugInfoCodeView \
	LLVMDebugInfoGSYM \
	LLVMDebugInfoDWARF \
	LLVMObject \
	LLVMTextAPI \
	LLVMIRReader \
	LLVMAsmParser \
	LLVMBitReader \
	LLVMFrontendHLSL \
	LLVMCore \
	LLVMRemarks \
	LLVMBitstreamReader \
	LLVMAMDGPUInfo \
	LLVMAArch64AsmParser \
	LLVMAArch64Desc \
	LLVMAArch64Utils \
	LLVMAArch64Info \
	LLVMX86AsmParser \
	LLVMX86Desc \
	LLVMX86Info \
	LLVMMCDisassembler \
	LLVMCodeGenTypes \
	LLVMMCParser \
	LLVMMC \
	LLVMDebugInfoDWARFLowLevel \
	LLVMBinaryFormat \
	LLVMTargetParser \
	LLVMSupport \
	LLVMDemangle
GROUP.llvm-mc=	utilities
