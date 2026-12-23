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

# LLVMSupport: LLVM support library (with LLVMSupportBlake3 objects).
# Declared in llvm/lib/Support/CMakeLists.txt
# (add_llvm_component_library, line 145);
# sources in declaration order.
COMPONENTS.bootstrap+=	LLVMSupport
KIND.LLVMSupport=	library
DIR.LLVMSupport=	llvm/lib/Support
CPPFLAGS.LLVMSupport= \
	-I${LLVM_SRC}/third-party/siphash/include \
	-I${LLVM_SRC}/libc
CSRCS.LLVMSupport= \
	llvm/lib/Support/BLAKE3/blake3.c \
	llvm/lib/Support/BLAKE3/blake3_dispatch.c \
	llvm/lib/Support/BLAKE3/blake3_portable.c \
	llvm/lib/Support/BLAKE3/blake3_neon.c
CDEFS.LLVMSupport= \
	-DBLAKE3_NO_AVX512 \
	-DBLAKE3_NO_AVX2 \
	-DBLAKE3_NO_SSE41 \
	-DBLAKE3_NO_SSE2
SRCS.LLVMSupport= \
	ABIBreak.cpp \
	AMDGPUMetadata.cpp \
	APFixedPoint.cpp \
	APFloat.cpp \
	APInt.cpp \
	APSInt.cpp \
	ARMBuildAttributes.cpp \
	AArch64AttributeParser.cpp \
	AArch64BuildAttributes.cpp \
	ARMAttributeParser.cpp \
	ARMWinEH.cpp \
	AllocToken.cpp \
	Allocator.cpp \
	AutoConvert.cpp \
	Base64.cpp \
	BalancedPartitioning.cpp \
	BinaryStreamError.cpp \
	BinaryStreamReader.cpp \
	BinaryStreamRef.cpp \
	BinaryStreamWriter.cpp \
	BlockFrequency.cpp \
	BranchProbability.cpp \
	BuryPointer.cpp \
	CachePruning.cpp \
	Caching.cpp \
	CHERICapabilityFormat.cpp \
	circular_raw_ostream.cpp \
	Chrono.cpp \
	COM.cpp \
	CodeGenCoverage.cpp \
	CommandLine.cpp \
	Compression.cpp \
	CRC.cpp \
	ConvertUTF.cpp \
	ConvertEBCDIC.cpp \
	ConvertUTFWrapper.cpp \
	CrashRecoveryContext.cpp \
	CSKYAttributes.cpp \
	CSKYAttributeParser.cpp \
	DataExtractor.cpp \
	Debug.cpp \
	DebugCounter.cpp \
	DeltaAlgorithm.cpp \
	DeltaTree.cpp \
	DivisionByConstantInfo.cpp \
	DAGDeltaAlgorithm.cpp \
	DJB.cpp \
	DXILABI.cpp \
	DynamicAPInt.cpp \
	ELFAttributes.cpp \
	ELFAttrParserCompact.cpp \
	ELFAttrParserExtended.cpp \
	Error.cpp \
	ErrorHandling.cpp \
	ExponentialBackoff.cpp \
	ExtensibleRTTI.cpp \
	FileCollector.cpp \
	FileUtilities.cpp \
	FileOutputBuffer.cpp \
	FloatingPointMode.cpp \
	FoldingSet.cpp \
	FormattedStream.cpp \
	FormatVariadic.cpp \
	GlobPattern.cpp \
	GraphWriter.cpp \
	HexagonAttributeParser.cpp \
	HexagonAttributes.cpp \
	InitLLVM.cpp \
	InstructionCost.cpp \
	IntEqClasses.cpp \
	IntervalMap.cpp \
	Jobserver.cpp \
	JSON.cpp \
	KnownBits.cpp \
	KnownFPClass.cpp \
	LEB128.cpp \
	LineIterator.cpp \
	Locale.cpp \
	LockFileManager.cpp \
	ManagedStatic.cpp \
	MathExtras.cpp \
	MemAlloc.cpp \
	MemoryBuffer.cpp \
	MemoryBufferRef.cpp \
	ModRef.cpp \
	MD5.cpp \
	MSP430Attributes.cpp \
	MSP430AttributeParser.cpp \
	Mustache.cpp \
	NativeFormatting.cpp \
	OptimizedStructLayout.cpp \
	Optional.cpp \
	OptionStrCmp.cpp \
	PGOOptions.cpp \
	Parallel.cpp \
	PluginLoader.cpp \
	PrettyStackTrace.cpp \
	RandomNumberGenerator.cpp \
	IntegerInclusiveInterval.cpp \
	Regex.cpp \
	RewriteBuffer.cpp \
	RewriteRope.cpp \
	RISCVAttributes.cpp \
	RISCVAttributeParser.cpp \
	RISCVISAUtils.cpp \
	ScaledNumber.cpp \
	ScopedPrinter.cpp \
	SHA1.cpp \
	SHA256.cpp \
	Signposts.cpp \
	SipHash.cpp \
	SlowDynamicAPInt.cpp \
	SmallPtrSet.cpp \
	SmallVector.cpp \
	SourceMgr.cpp \
	SpecialCaseList.cpp \
	Statistic.cpp \
	StringExtras.cpp \
	StringMap.cpp \
	StringSaver.cpp \
	StringRef.cpp \
	SuffixTreeNode.cpp \
	SuffixTree.cpp \
	SystemUtils.cpp \
	TarWriter.cpp \
	TextEncoding.cpp \
	ThreadPool.cpp \
	TimeProfiler.cpp \
	Timer.cpp \
	ToolOutputFile.cpp \
	TrieRawHashMap.cpp \
	Twine.cpp \
	Unicode.cpp \
	UnicodeCaseFold.cpp \
	UnicodeNameToCodepoint.cpp \
	UnicodeNameToCodepointGenerated.cpp \
	VersionTuple.cpp \
	VirtualFileSystem.cpp \
	VirtualOutputBackend.cpp \
	VirtualOutputBackends.cpp \
	VirtualOutputConfig.cpp \
	VirtualOutputError.cpp \
	VirtualOutputFile.cpp \
	Win64EH.cpp \
	WithColor.cpp \
	YAMLParser.cpp \
	YAMLTraits.cpp \
	raw_os_ostream.cpp \
	raw_ostream.cpp \
	raw_ostream_proxy.cpp \
	raw_socket_stream.cpp \
	regcomp.c \
	regerror.c \
	regexec.c \
	regfree.c \
	regstrlcpy.c \
	xxhash.cpp \
	Z3Solver.cpp \
	Atomic.cpp \
	DynamicLibrary.cpp \
	Errno.cpp \
	Memory.cpp \
	Path.cpp \
	Process.cpp \
	Program.cpp \
	ProgramStack.cpp \
	RWMutex.cpp \
	Signals.cpp \
	Threading.cpp \
	Valgrind.cpp \
	Watchdog.cpp \
	zOSLibFunctions.cpp
