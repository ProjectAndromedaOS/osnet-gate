#!/usr/bin/env python3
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
# Andromeda LLVM import: deterministic selective-retention procedure for
# the LLVM 23.1.8 source tree maintained in usr/src/contrib/llvm.
#
# Origin: M01-LLVM-B.  M01-LLVM-C
# changes: non-ELF LLD backends and LLVMWindowsManifest are EXCLUDE (owner
# decision; lld.cpp is restricted to ELF by patches/lld/0001); the
# TargetParser .td closure is computed from the archive; the Andromeda-owned
# subtree andromeda/ and downstream-modified files recorded in IMPORT are
# recognised; FORCE_RETAIN records retentions proven by compilation.
# M01-LLVM-E changes: the development tools in DEV_TOOLS (clang-tools-extra,
# clang-format, scan-build, scan-view) are EXCLUDE by owner decision, the
# libraries they alone needed leave the closure with their roots.  OpenMP
# stays excluded (owner decision: no OpenMP sources until it is built).
#
# Usage:
#   select.py --tree DIR --archive ZIP --archive-sha256 H
#       --inventory INV.csv --closure C.json --nodes N.json
#       --import IMPORT --out OUTDIR [--apply]
#
# INV.csv is the archive inventory written by inventory.py; C.json and
# N.json are written by cmake_graph.py.  File contents for classification
# are read from the verified upstream archive, so the selection is
# reproducible whatever state the tree is in.
#
# Without --apply (the default) the procedure is a dry run: it classifies
# every inventory path and writes
#   OUTDIR/retention-manifest.csv, exclusion-manifest.csv,
#   unresolved-paths.csv, include-findings.csv, selection-summary.json.
# Output is sorted and contains no timestamps: identical inputs produce
# byte-identical manifests.
#
# With --apply it re-hashes every entry present in the tree, refuses to
# continue on any unexpected modification or layout change (files recorded
# as downstream-modified in IMPORT must carry their recorded patched
# content), restores absent retained files from the archive (content
# verified), removes the EXCLUDE paths (files and symbolic links only,
# never following links), then removes directories left empty.  It never
# runs Git and never touches a path outside --tree or below andromeda/.
# UNRESOLVED paths are never removed.  Restored files carry upstream
# content: run apply-patches.sh afterwards.
#
# Classes: RETAIN_REQUIRED, RETAIN_SHARED_DEPENDENCY, RETAIN_LICENSE,
# RETAIN_BUILD_METADATA, RETAIN_INTEGRATION_TEST_UTILITY, EXCLUDE,
# UNRESOLVED.
#

import argparse
import csv
import hashlib
import json
import os
import posixpath
import re
import stat
import sys
import zipfile
from collections import defaultdict

csv.field_size_limit(1 << 30)

RETAIN = ("RETAIN_REQUIRED", "RETAIN_SHARED_DEPENDENCY", "RETAIN_LICENSE",
    "RETAIN_BUILD_METADATA", "RETAIN_INTEGRATION_TEST_UTILITY")

EXPECTED_TOP = {
	".ci", ".clang-format", ".clang-format-ignore", ".clang-tidy",
	".git-blame-ignore-revs", ".gitattributes", ".github", ".gitignore",
	".mailmap", "CODE_OF_CONDUCT.md", "CONTRIBUTING.md", "LICENSE.TXT",
	"README.md", "SECURITY.md", "bolt", "clang", "clang-tools-extra",
	"cmake", "compiler-rt", "cross-project-tests", "flang", "flang-rt",
	"libc", "libclc", "libcxx", "libcxxabi", "libsycl", "libunwind", "lld",
	"lldb", "llvm", "llvm-libgcc", "mlir", "offload", "openmp", "orc-rt",
	"polly", "pyproject.toml", "runtimes", "third-party", "utils",
}

INDEPENDENT = {
	"bolt": "BOLT", "flang": "Flang", "flang-rt": "Flang runtime",
	"lldb": "LLDB", "mlir": "MLIR", "polly": "Polly",
	"openmp": "OpenMP runtime (not imported until it is built: owner "
	    "decision, M01-LLVM-E)", "offload": "Offload infrastructure",
	"libclc": "libclc", "libsycl": "SYCL runtime (offload)",
	"orc-rt": "ORC runtime (JIT, not ratified)",
	"cross-project-tests": "upstream cross-project tests",
	"llvm-libgcc": "llvm-libgcc compatibility shim (not ratified)",
	"libc": "LLVM libc implementation",
	"utils": "alternative build system (Bazel overlay)",
}

REPO_META = {".gitignore", ".gitattributes", ".git-blame-ignore-revs",
    ".mailmap", ".clang-format", ".clang-tidy", ".clang-format-ignore",
    ".arcconfig", ".arclint", ".clangd"}

TEST_COMPONENTS = {"test", "tests", "unittests", "unittest", "Testing"}

# Andromeda-owned subtree inside the maintained tree (not upstream).
OWNED_TOP = "andromeda"

# LLD linker backends other than ELF, and the library used only by the COFF
# backend.  Excluded by owner decision (M01-LLVM-B review); the lld program
# is restricted to the ELF driver by patches/lld/0001.
LLD_NON_ELF = {
	"lld/COFF": "COFF/PE (lld-link)",
	"lld/MachO": "Mach-O (ld64.lld)",
	"lld/MinGW": "MinGW driver (COFF)",
	"lld/wasm": "WebAssembly (wasm-ld)",
	"llvm/lib/WindowsManifest": "LLVMWindowsManifest (used only by the "
	    "COFF backend)",
	"llvm/include/llvm/WindowsManifest": "LLVMWindowsManifest public "
	    "header (used only by the COFF backend)",
}
# Program directories retained although their CMake target links the
# excluded backends: the downstream patch removes those references.
ELF_ONLY_PROGRAM_DIRS = {"lld/tools/lld": "lld program (ELF driver only, "
    "patches/lld/0001)"}

# Development tools removed by owner decision (M01-LLVM-E): directory ->
# product.  Everything below them is EXCLUDE, licence notices included.
DEV_TOOLS = {
	"clang-tools-extra": "clang-tools-extra (clang-tidy, "
	    "clang-include-cleaner, clang-query, clang-apply-replacements)",
	"clang/tools/clang-format": "clang-format",
	"clang/tools/scan-build": "scan-build",
	"clang/tools/scan-view": "scan-view",
}

# Retentions proven necessary by actual compilation (M01-LLVM-C Task I):
# path -> justification.  Each path is restored from the verified archive.
FORCE_RETAIN = {
}

LICENSE_RE = re.compile(r"^(LICENSE|LICENCE|COPYING|NOTICE|CREDITS)"
    r"([._-].*)?$", re.I)

# Upstream test utilities (M01-LLVM-B); none has a retained requirement.
TEST_UTILITIES = {
	"llvm/utils/lit": "lit",
	"llvm/utils/llvm-lit": "llvm-lit",
	"llvm/utils/FileCheck": "FileCheck",
	"llvm/utils/not": "not",
	"llvm/utils/count": "count",
	"llvm/utils/split-file": "split-file",
	"llvm/utils/UpdateTestChecks": "UpdateTestChecks",
	"llvm/utils/filecheck_lint": "filecheck_lint",
	"llvm/utils/llvm-testing-tools": "llvm-testing-tools",
	"llvm/utils/yaml-bench": "yaml-bench",
	"llvm/utils/fpcmp": "fpcmp",
	"llvm/utils/llvm-test-mustache-spec": "llvm-test-mustache-spec",
	"llvm/utils/testgen": "testgen",
	"llvm/utils/reduce_pipeline_test": "reduce_pipeline test data",
	"llvm/utils/rsp_bisect_test": "rsp_bisect test data",
	"third-party/unittest": "GoogleTest/GoogleMock",
	"third-party/benchmark": "Google Benchmark",
	"llvm/lib/Testing": "LLVMTestingSupport/LLVMTestingAnnotations",
	"llvm/include/llvm/Testing": "LLVMTestingSupport headers",
	"clang/lib/Testing": "clangTesting",
	"clang/include/clang/Testing": "clangTesting headers",
	"libcxx/utils/libcxx": "libc++ lit test framework",
}

# Manual-page sources of retained command-line tools (small; delivery of the
# tools and their manual pages is decided by later milestones).
MANPAGES = {
	"llvm/docs/CommandGuide/%s.rst" % t for t in (
	"llvm-ar", "llvm-ranlib", "llvm-nm", "llvm-objdump", "llvm-objcopy",
	"llvm-strip", "llvm-readelf", "llvm-readobj", "llvm-size",
	"llvm-strings", "llvm-symbolizer", "llvm-addr2line", "llvm-dwarfdump",
	"llvm-cxxfilt", "llvm-profdata", "llvm-cov", "llvm-as", "llvm-dis",
	"llvm-link", "llc", "opt", "llvm-mc")
} | {"clang/docs/CommandGuide/clang.rst", "lld/docs/ld.lld.1"}

CRT_KEEP = {"builtins", "asan", "lsan", "ubsan", "ubsan_minimal", "tsan",
    "profile", "fuzzer", "sanitizer_common", "interception"}
CRT_EXCL_HDR = re.compile(r"^compiler-rt/include/(xray|orc)/|"
    r"^compiler-rt/include/sanitizer/(msan|hwasan|dfsan|memprof|nsan|rtsan|"
    r"tysan|scudo|gwp|ctx_profile|xray)[^/]*$|"
    r"^compiler-rt/include/fuzzer/FuzzedDataProvider\.h$")

LIBCXX_UTILS_KEEP = {
	"libcxx/utils/generate_iwyu_mapping.py",
	"libcxx/utils/libcxx/__init__.py",
	"libcxx/utils/libcxx/header_information.py",
	"libcxx/utils/CMakeLists.txt",
}

# Closure directories whose role is shared infrastructure of a retained
# tool rather than a ratified component in its own right.
SHARED_DIRS = {
}

TEXT_EXT = {".h", ".hpp", ".hh", ".c", ".cc", ".cpp", ".cxx", ".inc",
    ".def", ".td", ".S", ".s", ".ipp", ".modulemap"}
INC_RE = re.compile(rb'^[ \t]*#[ \t]*(?:include|include_next|import)[ \t]*'
    rb'([<"])([^>"]+)[>"]', re.M)
TD_RE = re.compile(rb'^[ \t]*include[ \t]+"([^"]+)"', re.M)

# Include matches that do not denote a dependency of the retained
# configuration.  Each entry was verified by reading the including file.
# (includer regex, include regex, reason)
INCLUDE_DECISIONS = [
	(r"^clang/lib/FrontendTool/ExecuteCompilerInvocation\.cpp$",
	    r"^(clang/CIR|mlir)/", "guarded by #if CLANG_ENABLE_CIR; ClangIR "
	    "requires the excluded MLIR project"),
	(r"^clang/include/clang/CIR/", r".", "ClangIR excluded"),
	(r"^clang/lib/Headers/", r".", "resolved at user compile time from "
	    "the CUDA/HIP SDK, OpenMP runtime or system C library; only "
	    "upstream test fixtures carry these names"),
	(r"^compiler-rt/lib/sanitizer_common/"
	    r"sanitizer_symbolizer_libbacktrace\.cpp$", r"^backtrace\.h$",
	    "external libbacktrace header, only under SANITIZER_LIBBACKTRACE"),
	(r"^compiler-rt/lib/tsan/rtl/tsan_interceptors_libdispatch\.cpp$",
	    r"^BlocksRuntime/", "compiled only with "
	    "COMPILER_RT_INTERCEPT_LIBDISPATCH (Apple libdispatch)"),
	(r"^llvm/utils/TableGen/WebAssemblyDisassemblerEmitter\.cpp$",
	    r"^MCTargetDesc/WebAssemblyMCTargetDesc\.h$", "text inside a "
	    "string literal emitted into generated WebAssembly backend "
	    "output, not a compile-time include"),
	(r"^libcxx/include/__mbstate_t\.h$", r"^llvm-libc-types/",
	    "only under _LIBCPP_LIBC_LLVM_LIBC (LLVM libc as system libc)"),
	(r"^llvm/include/llvm/Support/Compiler\.h$",
	    r"^sanitizer/msan_interface\.h$", "only when LLVM itself is "
	    "built with MemorySanitizer; supplied by the compiler resource "
	    "directory"),
	(r"^libc/src/__support/OSUtil/freebsd/syscall\.h$",
	    r"^aarch64/syscall\.h$", "FreeBSD/AArch64 branch of the LLVM "
	    "libc OS layer; the header is absent upstream and the branch is "
	    "not selected on Andromeda"),
	(r".", r"^(llvm|clang)/Config/(config|llvm-config)\.h$",
	    "generated configuration header; only the Bazel overlay carries "
	    "hand-written copies"),
]


def is_cmake(p):
	b = posixpath.basename(p)
	return b == "CMakeLists.txt" or b.endswith(".cmake") or \
	    b.endswith(".cmake.in") or b == "CMakePresets.json"


def component(p):
	"""Reporting component (Task E breakdown)."""
	if is_cmake(p):
		return "Transitional build metadata (CMake)"
	if LICENSE_RE.match(posixpath.basename(p)):
		return "Licenses and attribution"
	for pre, c in (
	    ("llvm/lib/Target/X86/", "X86 backend"),
	    ("llvm/lib/Target/AArch64/", "AArch64 backend"),
	    ("llvm/lib/Target/AMDGPU/", "AMDGPU backend"),
	    ("llvm/lib/Target/ARM/", "Other backends"),
	    ("llvm/lib/Target/RISCV/", "Other backends"),
	    ("llvm/lib/Target/PowerPC/", "Other backends"),
	    ("llvm/utils/TableGen/", "TableGen"),
	    ("clang/utils/TableGen/", "TableGen"),
	    ("llvm/lib/TableGen/", "TableGen"),
	    ("llvm/tools/", "LLVM utilities"),
	    ("clang/lib/StaticAnalyzer/", "Analysis tools"),
	    ("clang/lib/Format/", "Analysis tools"),
	    ("clang/tools/clang-format/", "Analysis tools"),
	    ("clang/tools/scan-build/", "Analysis tools"),
	    ("clang/tools/scan-view/", "Analysis tools"),
	    ("clang-tools-extra/", "Analysis tools"),
	    ("clang/", "Clang"),
	    ("lld/", "LLD"),
	    ("libcxxabi/", "libc++abi"),
	    ("libcxx/", "libc++"),
	    ("libunwind/", "libunwind"),
	    ("compiler-rt/", "Compiler-RT"),
	    ("third-party/", "Third-party dependencies"),
	    ("libc/", "Shared dependencies from excluded projects"),
	    ("llvm/lib/Target/", None),
	    ("llvm/", "LLVM core"),
	    ("cmake/", "Transitional build metadata (CMake)"),
	    ("runtimes/", "Transitional build metadata (CMake)")):
		if p.startswith(pre):
			if c is None:
				# Target-independent files directly in
				# lib/Target.
				return "LLVM core" if "/" not in p[len(pre):] \
				    else "Other backends"
			return c
	top = p.split("/", 1)[0]
	if top in INDEPENDENT:
		return "Independent projects (excluded)"
	return "Repository metadata and top-level files"


class Selector:
	def __init__(self, inv, closure, td):
		self.inv = inv
		self.paths = sorted(inv)
		self.closure_dirs = set(closure["dirs"])
		self.node_dirs = set(closure["all_node_dirs"])
		self.td_keep = td
		self.cls = {}

	def owner(self, p):
		d = posixpath.dirname(p)
		while d:
			if d in self.node_dirs:
				return d
			d = posixpath.dirname(d)
		return None

	def rule(self, p):
		"""Return (class, rule, justification) for one path."""
		parts = p.split("/")
		base = parts[-1]
		top = parts[0]

		if p in FORCE_RETAIN:
			return ("RETAIN_SHARED_DEPENDENCY", "I3",
			    FORCE_RETAIN[p])
		for d, what in DEV_TOOLS.items():
			if p.startswith(d + "/"):
				return ("EXCLUDE", "X9",
				    "development tool %s; excluded by owner "
				    "decision (M01-LLVM-E)" % what)
		for d, what in LLD_NON_ELF.items():
			if p.startswith(d + "/") and not LICENSE_RE.match(base):
				return ("EXCLUDE", "X8",
				    "non-ELF LLD backend: %s; "
				    "excluded by owner decision" % what)
		if p == "LICENSE.TXT" or LICENSE_RE.match(base):
			return ("LICENSE?", "L1", "license/attribution notice")
		if base in REPO_META or top in (".ci", ".github"):
			return ("EXCLUDE", "X1", "upstream repository, CI or "
			    "developer-tool metadata")
		if "/" not in p:
			return ("EXCLUDE", "X2", "upstream top-level project "
			    "documentation or tooling configuration")
		if top in INDEPENDENT:
			return ("EXCLUDE", "X3", "independent project excluded "
			    "by ratified policy: %s" % INDEPENDENT[top])

		if p in LIBCXX_UTILS_KEEP:
			return ("RETAIN_BUILD_METADATA", "B5", "referenced by "
			    "libcxx/include/CMakeLists.txt (IWYU mapping "
			    "generation)")
		# Upstream tests and test utilities.
		for pre, name in TEST_UTILITIES.items():
			if p.startswith(pre + "/") or p == pre:
				return ("EXCLUDE", "T2",
				    "upstream test utility '%s' "
				    "without retained requirement" % name)
		if any(c in TEST_COMPONENTS for c in parts[:-1]):
			return ("EXCLUDE", "T1", "upstream regression/unit "
			    "test suite or test-only data")
		if p in MANPAGES:
			return ("RETAIN_REQUIRED", "M1",
			    "manual-page source of a "
			    "retained tool")
		if any(c in ("docs", "www") for c in parts[:-1]):
			return ("EXCLUDE", "D1", "upstream documentation")
		if any(c in ("examples", "benchmarks", "benchmark")
		    for c in parts[:-1]):
			return ("EXCLUDE", "D2", "upstream examples or "
			    "benchmarks")

		if top == "third-party":
			if p.startswith("third-party/siphash/"):
				return ("RETAIN_SHARED_DEPENDENCY",
				    "P1", "SipHash reference implementation "
				    "used by LLVMSupport")
			return ("EXCLUDE", "P2", "test-only or benchmark "
			    "third-party dependency and its update scripts")
		if top in ("cmake", "runtimes"):
			if base.endswith(".rst"):
				return ("EXCLUDE", "D1",
				    "upstream documentation")
			return ("RETAIN_BUILD_METADATA", "B1", "shared CMake "
			    "modules / runtimes build description: source of "
			    "build declarations until the Makefile conversion")

		if p in self.td_keep:
			return ("RETAIN_SHARED_DEPENDENCY", "S1",
			    "TableGen input "
			    "of the target-independent TargetParser (excluded "
			    "backend directory)")

		r = self.component_rule(p, parts, base, top)
		if r:
			return r
		o = self.owner(p)
		if o is not None:
			if o in self.closure_dirs or o in ELF_ONLY_PROGRAM_DIRS:
				if is_cmake(p):
					return ("RETAIN_BUILD_METADATA",
					    "B2", "CMake declaration of "
					    "retained component %s" % o)
				if o in SHARED_DIRS:
					return ("RETAIN_SHARED_DEPENDENCY",
					    "C2", SHARED_DIRS[o])
				if o in ELF_ONLY_PROGRAM_DIRS:
					return ("RETAIN_REQUIRED", "C1",
					    ELF_ONLY_PROGRAM_DIRS[o])
				return ("RETAIN_REQUIRED", "C1", "in ratified "
				    "production CMake closure (%s)" % o)
			return ("EXCLUDE", "C3", "CMake component %s is "
			    "outside the ratified production closure" % o)
		if is_cmake(p) and \
		    self.ancestor_of_retained(posixpath.dirname(p)):
			return ("RETAIN_BUILD_METADATA", "B3",
			    "CMake aggregation file of a directory containing "
			    "retained components")
		return self.fallback(p, parts, base, top)

	def ancestor_of_retained(self, d):
		pre = d + "/"
		return any(c.startswith(pre) for c in self.closure_dirs)

	def component_rule(self, p, parts, base, top):
		if top == "llvm":
			if p.startswith("llvm/include/"):
				if is_cmake(p) or base.endswith(".in"):
					return ("RETAIN_BUILD_METADATA", "B4",
					    "configuration template")
				return ("RETAIN_REQUIRED", "H1",
				    "LLVM public header, intrinsic and "
				    "TableGen definition set (retained whole: "
				    "header-level pruning would need a "
				    "preprocessed closure per configuration)")
			if parts[1] in ("cmake", "runtimes", "projects") or \
			    p in ("llvm/CMakeLists.txt",
			        "llvm/CMakePresets.json"):
				return ("RETAIN_BUILD_METADATA", "B1",
				    "LLVM CMake "
				    "modules and project declarations")
			if parts[1] in ("bindings", "resources", "configure",
			    "README.txt", "RELEASE_TESTERS.TXT",
			    "Maintainers.md"):
				return ("EXCLUDE", "X4",
				    "bindings, Windows resources "
				    "or upstream project documentation")
		if top == "clang":
			if p.startswith("clang/include/clang/CIR/") or \
			    p.startswith("clang/lib/CIR/"):
				return ("EXCLUDE", "X5",
				    "ClangIR: requires excluded "
				    "MLIR; CLANG_ENABLE_CIR off")
			if p.startswith("clang/include/"):
				if is_cmake(p) or base.endswith(".in"):
					return ("RETAIN_BUILD_METADATA", "B4",
					    "configuration template")
				return ("RETAIN_REQUIRED", "H2", "Clang public "
				    "header, diagnostic and TableGen "
				    "definition set")
			if p.startswith("clang/lib/Headers/"):
				return ("RETAIN_REQUIRED", "H3",
				    "Clang resource "
				    "headers (installed with the compiler)")
			if parts[1] in ("cmake", "runtime") or \
			    p == "clang/CMakeLists.txt":
				return ("RETAIN_BUILD_METADATA", "B1",
				    "Clang CMake "
				    "modules and declarations")
			if parts[1] == "bindings":
				return ("EXCLUDE", "X4",
				    "libclang language bindings "
				    "(libclang not ratified)")
		if top == "lld":
			if p.startswith("lld/include/"):
				return ("RETAIN_REQUIRED", "H4",
				    "LLD common headers")
			if parts[1] == "cmake" or p == "lld/CMakeLists.txt":
				return ("RETAIN_BUILD_METADATA",
				    "B1", "LLD CMake "
				    "modules and declarations")
		if top in ("libcxx", "libcxxabi", "libunwind"):
			sub = parts[1]
			if top == "libcxx" and p.startswith("libcxx/lib/abi/"):
				return ("EXCLUDE", "T3",
				    "libc++ ABI lists used only "
				    "by the upstream check-cxx-abilist test")
			if top == "libcxx" and sub == "utils":
				if p in LIBCXX_UTILS_KEEP:
					return ("RETAIN_BUILD_METADATA", "B5",
					    "referenced by "
					    "libcxx/include/CMakeLists.txt "
					    "(IWYU mapping generation)")
				return ("EXCLUDE", "X6",
				    "libc++ CI, benchmark, "
				    "maintenance and test-framework scripts")
			if sub in ("include", "src", "modules",
			    "vendor", "lib"):
				return ("RETAIN_REQUIRED", "R1",
				    "%s production "
				    "sources, headers and export lists" % top)
			if sub == "cmake" or base == "CMakeLists.txt":
				return ("RETAIN_BUILD_METADATA",
				    "B1", "%s CMake "
				    "modules and declarations" % top)
			if sub == "fuzz":
				return ("EXCLUDE", "T1",
				    "upstream fuzz test harness")
			return ("EXCLUDE", "X2", "upstream project "
			    "documentation")
		if top == "compiler-rt":
			sub = parts[1]
			if sub == "include":
				if CRT_EXCL_HDR.match(p):
					return ("EXCLUDE", "R3",
					    "public interface header of an "
					    "excluded Compiler-RT runtime")
				if is_cmake(p):
					return ("RETAIN_BUILD_METADATA", "B1",
					    "Compiler-RT CMake declaration")
				return ("RETAIN_REQUIRED", "R2",
				    "Compiler-RT public "
				    "interface header of a retained runtime")
			if sub == "lib":
				if len(parts) == 3:
					return ("RETAIN_BUILD_METADATA", "B1",
					    "Compiler-RT runtime aggregation")
				rt = parts[2]
				if rt == "fuzzer" and parts[3] == "dataflow":
					return ("EXCLUDE", "R8",
					    "DFSan-based data-flow helper: "
					    "requires excluded "
					    "DataFlowSanitizer, not built by "
					    "the libFuzzer CMake")
				if rt == "tsan" and parts[3] == "go":
					return ("EXCLUDE", "R4",
					    "Go race-detector "
					    "runtime: no ratified requirement")
				if rt in CRT_KEEP:
					if is_cmake(p):
						return ("RETAIN_BUILD_METADATA",
						    "B1", "Compiler-RT CMake "
						    "declaration")
					return ("RETAIN_REQUIRED",
					    "R5", "ratified "
					    "Compiler-RT runtime: %s" % rt)
				return ("EXCLUDE", "R6",
				    "Compiler-RT runtime not "
				    "ratified: %s" % rt)
			if sub == "cmake" or p == "compiler-rt/CMakeLists.txt":
				return ("RETAIN_BUILD_METADATA", "B1",
				    "Compiler-RT "
				    "CMake modules and declarations")
			if sub in ("tools", "utils"):
				return ("EXCLUDE", "R7",
				    "tools of excluded runtimes "
				    "(gwp_asan) or NetBSD table generators")
			return ("EXCLUDE", "X2", "upstream project "
			    "documentation")
		return None

	def fallback(self, p, parts, base, top):
		if top == "llvm" and len(parts) > 2 and parts[1] == "utils":
			return ("EXCLUDE", "X7", "upstream developer, release, "
			    "editor-support or maintenance script")
		if top == "llvm" and len(parts) > 2 and parts[1] == "tools":
			return ("EXCLUDE", "C3", "LLVM tool or tool support "
			    "not ratified")
		if top == "clang" and len(parts) > 2 and parts[1] in ("utils",
		    "tools"):
			return ("EXCLUDE", "X7", "Clang developer/maintenance "
			    "script or unratified tool")
		if top == "clang" and len(parts) == 2:
			return ("EXCLUDE", "X2", "upstream project "
			    "documentation")
		if top == "lld":
			return ("EXCLUDE", "X7", "LLD documentation or "
			    "benchmark scripts")
		if top == "llvm" and len(parts) == 2:
			return ("EXCLUDE", "X2", "upstream project "
			    "documentation")
		if is_cmake(p):
			return ("EXCLUDE", "C4", "CMake aggregation file whose "
			    "subdirectories are all outside the ratified "
			    "closure")
		if posixpath.splitext(base)[1] in (".txt", ".md", ".rst"):
			return ("EXCLUDE", "D3", "upstream developer note "
			    "outside any retained component")
		return ("UNRESOLVED", "U0", "no rule matched")

	# --- include / TableGen closure --------------------------------------

	def include_closure(self, src, findings):
		suffix = defaultdict(list)
		for p in self.paths:
			if self.inv[p]["type"] != "file":
				continue
			parts = p.split("/")
			for i in range(len(parts)):
				suffix["/".join(parts[i:])].append(p)

		def retained(q):
			return self.cls[q][0] in RETAIN or self.cls[q][0] == \
			    "LICENSE?"

		def scannable(q):
			e = posixpath.splitext(q)[1]
			return e in TEXT_EXT or (q.startswith("libcxx/include/")
			    and
			    e == "")

		work = [q for q in self.paths if self.inv[q]["type"] == "file"
		    and retained(q) and scannable(q)]
		seen = set()
		while work:
			q = work.pop()
			if q in seen:
				continue
			seen.add(q)
			data = src.read(q)
			incs = INC_RE.findall(data)
			if q.endswith(".td"):
				incs += [(b'"', m) for m in TD_RE.findall(data)]
			d = posixpath.dirname(q)
			for delim, raw in incs:
				quoted = delim == b'"'
				x = raw.decode("utf-8", "replace").strip()
				if not x or "$" in x:
					continue
				rel = posixpath.normpath(posixpath.join(d, x))
				if rel in self.cls:
					cands = [rel]
				else:
					cands = []
					if not x.startswith(".."):
						cands = suffix.get(
						    x.lstrip("./"), [])
				if not cands:
					continue
				if any(retained(c) for c in cands):
					continue
				decided = None
				for ri, rx, why in INCLUDE_DECISIONS:
					if re.search(ri,
					    q) and re.search(rx, x):
						decided = why
						break
				if decided:
					findings.append((q, x,
					    " ".join(sorted(cands)[:4]),
					    "not-required: " + decided))
					continue
				# Prefer the candidate closest to the includer.
				def common(c):
					return len(posixpath.commonprefix(
					    [c.split("/"), q.split("/")]))
				best = max(common(c) for c in cands)
				near = sorted(c for c in cands
				    if common(c) == best)
				libc = [c for c in near
				    if c.startswith("libc/")]
				if len(near) == 1 and libc and quoted:
					# LLVMSupport, libc++ and the builtins
					# add the libc source root to their
					# include path.
					c = near[0]
					if self.cls[c][0] == "EXCLUDE":
						self.cls[c] = (
						    "RETAIN_SHARED_DEPENDENCY",
						    "I1", "LLVM libc shared "
						    "code included by "
						    "retained %s" % q)
						findings.append((q, x,
						    c, "promoted"))
						if scannable(c):
							work.append(c)
				elif best >= 1 or (libc and quoted):
					for c in near:
						if self.cls[c][0] == "EXCLUDE":
							self.cls[c] = (
							    "UNRESOLVED", "U2",
							    "included by "
							    "retained %s (%s); "
							    "no decision "
							    "recorded" % (q, x))
					findings.append((q, x,
					    " ".join(near[:4]),
					    "unresolved"))
				else:
					findings.append((q, x,
					    " ".join(near[:4]),
					    "system-or-unrelated-name-match"))

	def run(self, src):
		for p in self.paths:
			self.cls[p] = self.rule(p)
		findings = []
		self.include_closure(src, findings)
		# Symbolic links: a retained link must not dangle.
		for p in self.paths:
			e = self.inv[p]
			if e["type"] == "symlink" and self.cls[p][0] in RETAIN:
				t = posixpath.normpath(posixpath.join(
				    posixpath.dirname(p), e["symlink_target"]))
				if t in self.cls and \
				    self.cls[t][0] == "EXCLUDE":
					self.cls[t] = (
					    "RETAIN_SHARED_DEPENDENCY", "I2",
					    "target of retained symlink %s" % p)
		# Licenses: keep a notice when anything below its directory
		# is retained.
		kept_dirs = set()
		for p, c in self.cls.items():
			if c[0] in RETAIN:
				d = posixpath.dirname(p)
				while True:
					kept_dirs.add(d)
					if not d:
						break
					d = posixpath.dirname(d)
		for p, c in self.cls.items():
			if c[0] == "LICENSE?":
				d = posixpath.dirname(p)
				if d in kept_dirs:
					self.cls[p] = ("RETAIN_LICENSE", "L1",
					    "license or attribution notice "
					    "covering retained files")
				else:
					self.cls[p] = ("EXCLUDE", "L2",
					    "notice of an "
					    "entirely excluded directory")
		return findings


def sha256_file(path):
	h = hashlib.sha256()
	with open(path, "rb") as f:
		for b in iter(lambda: f.read(1 << 20), b""):
			h.update(b)
	return h.hexdigest()


class Archive:
	"""Verified upstream distribution (zip) used as the content source."""

	def __init__(self, path, sha):
		if sha256_file(path) != sha:
			sys.exit("source archive identity mismatch")
		self.z = zipfile.ZipFile(path)
		self.prefix = self.z.namelist()[0].split("/", 1)[0] + "/"

	def read(self, rel):
		return self.z.read(self.prefix + rel)


def safe_write(root, rel, data, mode):
	"""Restore one retained file below root from the verified archive."""
	assert not rel.startswith("/") and ".." not in rel.split("/")
	cur = root
	for c in rel.split("/")[:-1]:
		cur = os.path.join(cur, c)
		if os.path.islink(cur):
			raise RuntimeError("symlinked directory in path: "
			    + rel)
		if not os.path.isdir(cur):
			os.mkdir(cur)
	full = os.path.join(root, rel)
	if os.path.lexists(full):
		raise RuntimeError("refusing to overwrite: " + rel)
	with open(full, "xb") as f:
		f.write(data)
	os.chmod(full, mode)


def safe_unlink(root, rel):
	"""Remove one file or symlink below root without following links."""
	assert not rel.startswith("/") and ".." not in rel.split("/")
	full = os.path.join(root, rel)
	cur = root
	for c in rel.split("/")[:-1]:
		cur = os.path.join(cur, c)
		if os.path.islink(cur):
			raise RuntimeError("symlinked directory in path: "
			    + rel)
	if os.path.commonpath([os.path.realpath(os.path.dirname(full)),
	    root]) != root:
		raise RuntimeError("path escapes tree: " + rel)
	st = os.lstat(full)
	if stat.S_ISDIR(st.st_mode):
		raise RuntimeError("refusing to unlink a directory: " + rel)
	os.unlink(full)


TD_ROOTS = {"ARM": "llvm/lib/Target/ARM/ARM.td",
    "AArch64": "llvm/lib/Target/AArch64/AArch64.td",
    "RISCV": "llvm/lib/Target/RISCV/RISCV.td",
    "PowerPC": "llvm/lib/Target/PowerPC/PPC.td"}


def td_closure(src, inv):
	"""TableGen include closure of the TargetParser inputs, per target.

	llvm/include/llvm/TargetParser/CMakeLists.txt runs the generators on
	ARM.td, AArch64.td, RISCV.td and PPC.td with EXTRA_INCLUDES set to the
	target directory; includes resolve against that directory, then
	llvm/include.  Only files inside the target directory are returned
	(llvm/include is retained whole).
	"""
	out = {}
	for t, root in sorted(TD_ROOTS.items()):
		tdir = posixpath.dirname(root)
		seen, work = set(), [root]
		while work:
			q = work.pop()
			if q in seen:
				continue
			seen.add(q)
			for m in TD_RE.findall(src.read(q)):
				x = m.decode()
				for base in (posixpath.dirname(q), tdir,
				    "llvm/include"):
					c = posixpath.normpath(
					    posixpath.join(base, x))
					if c in inv:
						work.append(c)
						break
				else:
					sys.exit("td closure: unresolved "
					    "include %s in %s" %
					    (x, q))
		out[t] = sorted(p for p in seen if p.startswith(tdir + "/"))
	return out


def read_modified(path):
	"""Downstream-modified upstream files recorded in IMPORT.

	Lines: "modified PATH UPSTREAM_SHA256 PATCHED_SHA256 PATCH".
	"""
	mod = {}
	with open(path) as f:
		for line in f:
			w = line.split()
			if w and w[0] == "modified":
				if len(w) != 5:
					sys.exit("malformed IMPORT record: "
					    + line)
				mod[w[1]] = (w[2], w[3], w[4])
	return mod


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument("--tree", required=True)
	ap.add_argument("--archive", required=True)
	ap.add_argument("--archive-sha256", required=True)
	ap.add_argument("--inventory", required=True)
	ap.add_argument("--closure", required=True)
	ap.add_argument("--nodes", required=True)
	ap.add_argument("--import", dest="imp", required=True)
	ap.add_argument("--out", required=True)
	ap.add_argument("--apply", action="store_true")
	a = ap.parse_args()

	tree = os.path.realpath(a.tree)
	inv = {}
	with open(a.inventory, newline="") as f:
		for r in csv.DictReader(f):
			inv[r["path"]] = r
	tops = {p.split("/", 1)[0] for p in inv}
	if tops != EXPECTED_TOP:
		sys.exit("unexpected source layout: %s" %
		    sorted(tops ^ EXPECTED_TOP))
	src = Archive(a.archive, a.archive_sha256)
	arc_entries = {i.filename[len(src.prefix):] for i in src.z.infolist()
	    if not i.is_dir() and i.filename.startswith(src.prefix)}
	if arc_entries != set(inv):
		sys.exit("archive layout differs from inventory: %d entries" %
		    len(arc_entries ^ set(inv)))
	for p, e in inv.items():
		if e["type"] == "file" and \
		    hashlib.sha256(src.read(p)).hexdigest() != e["sha256"]:
			sys.exit("inventory content mismatch: " + p)
	# The tree may already be a reduced subset of the distribution.
	actual_top = set(os.listdir(tree))
	if not actual_top <= EXPECTED_TOP | {OWNED_TOP}:
		sys.exit("unexpected top-level entries: %s" %
		    sorted(actual_top - EXPECTED_TOP - {OWNED_TOP}))
	modified = read_modified(a.imp)
	for p, (up, _, _) in modified.items():
		if p not in inv or inv[p]["sha256"] != up:
			sys.exit("IMPORT records an unknown upstream file: "
			    + p)

	cl = json.load(open(a.closure))
	nodes = json.load(open(a.nodes))["nodes"]
	cl["all_node_dirs"] = sorted({v["dir"] for v in nodes.values()})
	for d in LLD_NON_ELF:
		if d in cl["dirs"]:
			sys.exit("non-ELF LLD directory in the closure: " + d)
	tdj = td_closure(src, inv)
	td = {x for k, v in tdj.items() if k in ("ARM", "RISCV", "PowerPC")
	    for x in v}

	sel = Selector(inv, cl, td)
	findings = sel.run(src)

	os.makedirs(a.out, exist_ok=True)
	with open(os.path.join(a.out, "targetparser-td-closure.json"),
	    "w") as f:
		json.dump(tdj, f, indent=1, sort_keys=True)
		f.write("\n")
	hdr = ["path", "type", "mode", "size_bytes", "sha256", "class",
	    "rule", "component", "justification"]
	outs = {"retention-manifest.csv": [], "exclusion-manifest.csv": [],
	    "unresolved-paths.csv": []}
	for p in sel.paths:
		c, rid, why = sel.cls[p]
		e = inv[p]
		row = [p, e["type"], e["mode"], e["size_bytes"], e["sha256"], c,
		    rid, component(p), why]
		key = "retention-manifest.csv" if c in RETAIN else \
		    "exclusion-manifest.csv" if c == "EXCLUDE" else \
		    "unresolved-paths.csv"
		outs[key].append(row)
	for p in modified:
		if sel.cls[p][0] not in RETAIN:
			sys.exit("downstream-modified file is not retained: "
			    + p)
	digests = {}
	for name, rows in outs.items():
		path = os.path.join(a.out, name)
		with open(path, "w", newline="") as f:
			w = csv.writer(f, lineterminator="\n")
			w.writerow(hdr)
			w.writerows(rows)
		digests[name] = sha256_file(path)
	with open(os.path.join(a.out, "include-findings.csv"), "w",
	    newline="") as f:
		w = csv.writer(f, lineterminator="\n")
		w.writerow(["includer", "include", "candidates", "action"])
		w.writerows(sorted(set(findings)))

	summ = defaultdict(lambda: [0, 0])
	for name, rows in outs.items():
		for r in rows:
			summ[r[5]][0] += 1
			summ[r[5]][1] += int(r[3])
	summary = {"inventory_sha256": sha256_file(a.inventory),
	    "source_archive_sha256": a.archive_sha256,
	    "classes": {k: {"entries": v[0], "bytes": v[1]}
	    for k, v in sorted(summ.items())},
	    "manifest_sha256": digests,
	    "lld_excluded_dirs": sorted(LLD_NON_ELF),
	    "force_retained": sorted(FORCE_RETAIN),
	    "downstream_modified": sorted(modified)}
	with open(os.path.join(a.out, "selection-summary.json"), "w") as f:
		json.dump(summary, f, indent=1, sort_keys=True)
		f.write("\n")
	print(json.dumps(summary, indent=1, sort_keys=True))

	if not a.apply:
		return
	# --- apply ---------------------------------------------------------
	excl = [r[0] for r in outs["exclusion-manifest.csv"]]
	present = {}
	bad = []
	for dp, dns, fns in os.walk(tree, followlinks=False):
		if dp == tree:
			dns[:] = [d for d in dns if d != OWNED_TOP]
		for n in fns + [d for d in dns
		    if os.path.islink(os.path.join(dp, d))]:
			rel = os.path.relpath(os.path.join(dp, n),
			    tree).replace(os.sep, "/")
			present[rel] = True
	# Every path present must be unmodified (or carry its recorded
	# downstream modification); retained/unresolved paths that are absent
	# are restored from the verified archive.
	restore = []
	for p, e in inv.items():
		full = os.path.join(tree, p)
		if p not in present:
			if sel.cls[p][0] != "EXCLUDE":
				restore.append(p)
			continue
		if e["type"] == "symlink":
			if os.readlink(full) != e["symlink_target"]:
				bad.append(("symlink-changed", p))
			continue
		h = sha256_file(full)
		if h == e["sha256"]:
			continue
		if p in modified and h == modified[p][1]:
			continue
		bad.append(("modified", p))
	extra = sorted(set(present) - set(inv))
	bad += [("unexpected", x) for x in extra]
	if bad:
		with open(os.path.join(a.out, "apply-refused.txt"), "w") as f:
			for b in bad:
				f.write("%s %s\n" % b)
		sys.exit("refusing to delete: %d discrepancies" % len(bad))
	restored = 0
	for p in sorted(restore):
		e = inv[p]
		if e["type"] != "file":
			sys.exit("cannot restore non-regular entry: " + p)
		data = src.read(p)
		if hashlib.sha256(data).hexdigest() != e["sha256"]:
			sys.exit("archive content mismatch: " + p)
		safe_write(tree, p, data, int(e["mode"], 8))
		restored += 1
	with open(os.path.join(a.out, "restored-paths.txt"), "w") as f:
		for p in sorted(restore):
			f.write(p + "\n")
	removed = []
	for p in excl:
		if p in present:
			safe_unlink(tree, p)
			removed.append(p)
	with open(os.path.join(a.out, "removed-paths.txt"), "w") as f:
		for p in removed:
			f.write(p + "\n")
	dirs_removed = 0
	for dp, dns, fns in os.walk(tree, topdown=False, followlinks=False):
		if dp == tree or os.path.relpath(dp, tree).split(os.sep)[0] == \
		    OWNED_TOP:
			continue
		if not os.listdir(dp) and not os.path.islink(dp):
			os.rmdir(dp)
			dirs_removed += 1
	print("restored %d entries from the verified archive; removed %d "
	    "entries, %d empty directories" % (restored, len(removed),
	    dirs_removed))


if __name__ == "__main__":
	main()
