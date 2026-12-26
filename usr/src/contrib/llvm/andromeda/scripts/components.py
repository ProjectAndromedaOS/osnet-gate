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

"""Derive the host compiler component graph from LLVM CMake declarations.

Maintenance tool: never run during a build; CMake is never run.

Usage: components.py [-l DESC_DIR [-o compiler|toolchain]] LLVM_TREE OUT_DIR
    ROOT [ROOT ...]

Evaluates every llvm/, clang/ and lld/ CMakeLists.txt of the tree (LLD,
an external project, with the directory state of the directory that adds
it) with the CMake
subset evaluator of tblgen_rules.py, records the library and executable
declarations (add_llvm_component_library, add_llvm_target, add_clang_library,
add_clang_tool, ...), their sources, LINK_COMPONENTS, LINK_LIBS, DEPENDS,
target_link_libraries, target_compile_definitions and the directory-scope
include_directories, and resolves the link closure of the ROOTs the way
llvm_map_components_to_libnames does.  The modelled CMake semantics are
validated against the build description of a reference CMake build
(M01-LLVM-D).  Variables that the evaluated files
do not set come from CONFIG below (the configuration policy); every if()
the evaluator cannot decide is reported in OUT_DIR/unresolved.tsv.

Writes OUT_DIR/components.json (the whole graph), OUT_DIR/closure.txt
(the closure in link order) and OUT_DIR/unresolved.tsv.
With -l, also writes OUT_DIR/compiler.mk (the default, -o compiler) or
OUT_DIR/toolchain.mk (-o toolchain), the bmake component description read
by the rules of usr/src/tools/llvm (llvm.build.mk), from the closure,
DESC_DIR/tablegen.mk and the other DESC_DIR/*.mk, whose components are
not repeated (DESC_DIR is usr/src/tools/llvm/components); it replaces
DESC_DIR/compiler.mk or DESC_DIR/toolchain.mk after review.
A ROOT is a CMake target.
"""

import json
import os
import posixpath
import re
import sys

import mkdesc
import tblgen_rules as tr

# Configuration policy: the values the Andromeda host compiler uses for
# CMake options and platform variables that decide source selection.
# Platform variables describe a generic POSIX host; host-specific
# selections are made by usr/src/tools/llvm/llvm.config.mk, not here.
CONFIG = {
	"UNIX": "ON", "APPLE": "", "WIN32": "", "CYGWIN": "", "MSVC": "",
	"MINGW": "", "XCODE": "", "MSVC_IDE": "", "CMAKE_SYSTEM_NAME": "",
	"BUILD_SHARED_LIBS": "OFF", "LLVM_BUILD_LLVM_DYLIB": "OFF",
	"LLVM_LINK_LLVM_DYLIB": "OFF", "CLANG_LINK_CLANG_DYLIB": "OFF",
	"LLVM_ENABLE_ZLIB": "OFF", "LLVM_ENABLE_ZSTD": "OFF",
	"LLVM_ENABLE_LIBXML2": "OFF", "LLVM_ENABLE_CURL": "OFF",
	"LLVM_ENABLE_HTTPLIB": "OFF", "LLVM_ENABLE_LIBEDIT": "OFF",
	"LLVM_ENABLE_TERMINFO": "OFF", "LLVM_ENABLE_LIBPFM": "OFF",
	"LLVM_ENABLE_THREADS": "ON", "LLVM_ENABLE_PLUGINS": "ON",
	"LLVM_ENABLE_ASSERTIONS": "OFF", "LLVM_ENABLE_MODULES": "OFF",
	"LLVM_ENABLE_DIA_SDK": "OFF", "LLVM_HAVE_TFLITE": "",
	"LLVM_HAVE_TF_AOT": "", "LLVM_INTEGRATED_CRT_ALLOC": "",
	"LLVM_USE_INTEL_JITEVENTS": "OFF", "LLVM_USE_OPROFILE": "OFF",
	"LLVM_USE_PERF": "OFF", "LLVM_BUILD_INSTRUMENTED": "",
	"LLVM_TOOL_LLVM_DRIVER_BUILD": "OFF", "LLVM_INCLUDE_TESTS": "OFF",
	"LLVM_ENABLE_PROTOBUF_MUTATOR": "OFF", "LLVM_ENABLE_LLVM_LIBC": "OFF",
	"LLVM_ENABLE_ONDISK_CAS": "ON", "LLVM_ENABLE_TELEMETRY": "ON",
	"LLVM_ENABLE_IO_SANDBOX": "OFF", "LLVM_ENABLE_RPMALLOC": "OFF",
	"HAVE_LIBPTHREAD": "", "LLVM_INSTALL_TOOLCHAIN_ONLY": "OFF",
	"CLANG_ENABLE_STATIC_ANALYZER": "ON", "CLANG_ENABLE_ARCMT": "OFF",
	"CLANG_ENABLE_OBJC_REWRITER": "OFF", "CLANG_ENABLE_CIR": "OFF",
	"CLANG_ENABLE_HLSL": "OFF", "CLANG_PLUGIN_SUPPORT": "OFF",
	"CLANG_BOLT": "OFF", "CLANG_ORDER_FILE": "",
	"CLANG_INCLUDE_TESTS": "OFF", "CLANG_BUILD_TOOLS": "ON",
	"CLANG_TOOL_CLANG_BUILD": "ON", "LIBCLANG_BUILD_STATIC": "OFF",
	"CLANG_ENABLE_PROTO_FUZZER": "OFF",
	"CLANG_TOOLING_BUILD_AST_INTROSPECTION": "OFF",
	"LLVM_ENABLE_PEDANTIC": "ON", "LLVM_USE_SANITIZER": "",
	"LLVM_BUILD_32_BITS": "OFF", "HAVE_CXX_ATOMICS_WITHOUT_LIB": "ON",
	"HAVE_CXX_ATOMICS64_WITHOUT_LIB": "ON", "LLVM_LINKER_IS_GNULD": "",
	"LLVM_ENABLE_EH": "OFF", "LLVM_ENABLE_RTTI": "OFF",
	"LLVM_ENABLE_FFI": "OFF", "LLVM_ENABLE_BINDINGS": "OFF",
	"CMAKE_CXX_COMPILER_ID": "Clang", "CMAKE_C_COMPILER_ID": "Clang",
	"LLVM_COMPILER_IS_GCC_COMPATIBLE": "ON", "LLVM_ON_UNIX": "1",
	"LLVM_SUPPORT_XCODE_SIGNPOSTS": "",
	# Tool aliases: the LLVM defaults (no binutils or cctools names);
	# LLD provides only its ELF name (ELF-only LLD, M01-LLVM-C).
	"LLVM_INSTALL_BINUTILS_SYMLINKS": "OFF",
	"LLVM_INSTALL_CCTOOLS_SYMLINKS": "OFF",
	"LLD_BUILD_TOOLS": "ON", "LLD_SYMLINKS_TO_CREATE": "ld.lld",
}
# Exact substitutions of conditions the evaluator cannot decide; key is
# "CMakeLists:line", value the result used, with the reason recorded in
# the report.
DECIDED = {}

LIB_CMDS = {
	"add_llvm_component_library": "llvm",
	"add_llvm_library": "llvm",
	"add_llvm_target": "llvm",
	"add_clang_library": "clang",
	"add_clang_tool": "program",
	"add_clang_executable": "program",
	"add_llvm_tool": "program",
	"add_llvm_executable": "program",
	"add_lld_library": "lld",
	"add_lld_tool": "program",
}
# LLD backends excluded by the ratified composition (IMPORT lld_excluded):
# lld/tools/lld links them unconditionally; the downstream patches
# (patches/lld) remove their use from the driver.
EXCLUDED_LIBS = ("lldCOFF", "lldMachO", "lldMinGW", "lldWasm")
OPTIONS = {"MODULE", "SHARED", "STATIC", "OBJECT",
    "DISABLE_LLVM_LINK_LLVM_DYLIB", "SONAME", "NO_INSTALL_RPATH",
    "COMPONENT_LIB", "BUILDTREE_ONLY", "INSTALL_WITH_TOOLCHAIN", "NO_EXPORT",
    "PARTIAL_SOURCES_INTENDED", "GENERATE_DRIVER", "SUPPORT_PLUGINS",
    "EXPORT_SYMBOLS", "EXPORT_SYMBOLS_FOR_PLUGINS",
    "IGNORE_EXTERNALIZE_DEBUGINFO",
    "NO_PLUGIN_DEPENDENCIES"}
ONE = {"OUTPUT_NAME", "ENTITLEMENTS", "BUNDLE_PATH", "COMPONENT_NAME",
    "ADD_TO_COMPONENT"}
MULTI = {"ADDITIONAL_HEADERS", "ADDITIONAL_HEADER_DIRS", "DEPENDS",
    "LINK_COMPONENTS", "LINK_LIBS", "OBJLIBS"}


class CEval(tr.Eval):
	def __init__(self, tree, rel, targets, db, unresolved, inherit):
		super().__init__(tree, rel, targets, [])
		self.db = db
		self.unresolved = unresolved
		self.scope.update({k: v for k, v in CONFIG.items()
		    if k not in self.scope})
		self.scope["CMAKE_BINARY_DIR"] = "G"
		self.scope["LLVM_SOURCE_DIR"] = "S/llvm"
		# Set by clang/CMakeLists.txt from the LLVM version; the make
		# description substitutes it.
		self.scope["CLANG_EXECUTABLE_VERSION"] = (
		    "$(CLANG_VERSION_MAJOR)")
		self.scope["LLVM_THIRD_PARTY_DIR"] = "S/third-party"
		self.scope["LLVM_BINARY_DIR"] = "G"
		self.scope["LLVM_INCLUDE_DIR"] = "G/include"
		self.scope["LLVM_MAIN_INCLUDE_DIR"] = "S/llvm/include"
		self.scope["CLANG_BINARY_DIR"] = "G/tools/clang"
		self.scope["LLVM_LIBRARY_OUTPUT_INTDIR"] = "G/lib"
		self.scope["CMAKE_CURRENT_LIST_DIR"] = "S/" + self.d
		self.incdirs = list(inherit[0])
		self.dirdefs = list(inherit[1])
		self.common = list(inherit[2])
		self.scope["LLVM_COMMON_DEPENDS"] = ";".join(self.common)
		self.srcprops = {}

	def path(self, x):
		"""A directory argument: relative to the source directory."""
		x = x.rstrip("/")
		if not x.startswith(("S/", "G/")):
			x = "S/" + self.d + "/" + x
		return tr.norm(x)

	def cond(self, toks, scope):
		key = "%s:%s" % (self.rel, self.cur_line)
		if key in DECIDED:
			return DECIDED[key]
		toks = self.matches(toks, scope)
		try:
			return super().cond(toks, scope)
		except (ValueError, IndexError, KeyError, AssertionError):
			self.unresolved.append((self.rel, self.cur_line,
			    " ".join(str(t) for t in toks)))
			return False

	def run(self, cmds, scope, depth=0):
		# _Lines records the line of each command for the report.
		return super().run(_Lines(cmds, self), scope, depth)

	def matches(self, toks, scope):
		"""Evaluate "X MATCHES regex" (CMake regex ~ Python re)."""
		out, i = [], 0
		while i < len(toks):
			if i + 2 < len(toks) + 1 and i + 1 < len(toks) and \
			    toks[i + 1] == "MATCHES" and i + 2 < len(toks):
				lv = str(toks[i]) if isinstance(toks[i],
				    tr.Lit) else \
				    scope.get(toks[i], toks[i])
				ok = re.search(str(toks[i + 2]), lv) is not None
				out.append(tr.Lit("ON" if ok else "OFF"))
				i += 3
			else:
				out.append(toks[i])
				i += 1
		return out

	def call(self, name, raw, line, scope, depth):
		self.cur_line = line
		try:
			self.call2(name, raw, line, scope, depth)
		except (ValueError, IndexError, KeyError) as e:
			self.unresolved.append((self.rel, line, "%s(): %s" %
			    (name, e)))

	def call2(self, name, raw, line, scope, depth):
		if name in LIB_CMDS:
			return self.lib(name, self.args(raw,
			    scope), line, scope)
		if name in ("target_link_libraries",
		    "clang_target_link_libraries"):
			a = self.args(raw, scope)
			c = self.db.get(a[0])
			if c is not None:
				for x in a[1:]:
					if x in ("PRIVATE", "PUBLIC",
					    "INTERFACE"):
						continue
					if x in EXCLUDED_LIBS:
						c["excluded_libs"].append(x)
						continue
					c["link_libs"].append(x)
			return
		if name == "set_target_properties":
			a = self.args(raw, scope)
			if a[0] in self.db and "VERSION" in a:
				self.db[a[0]]["version"] = a[a.index("VERSION")
				    + 1]
			return
		if name in ("add_clang_symlink", "add_llvm_tool_symlink",
		    "add_lld_symlink"):
			# NAME TARGET: a link to the TARGET executable.
			a = self.args(raw, scope)
			if a[1] in self.db:
				self.db[a[1]]["links"].append(a[0])
			return
		if name == "add_dependencies":
			a = self.args(raw, scope)
			if a[0] in self.db:
				self.db[a[0]]["depends"].extend(a[1:])
			return
		if name == "target_compile_definitions":
			a = self.args(raw, scope)
			t = a[0][4:] if a[0].startswith("obj.") else a[0]
			if t in self.db:
				self.db[t]["defs"].extend(x for x in a[1:]
				    if x not in ("PRIVATE", "PUBLIC",
				    "INTERFACE"))
			return
		if name == "include_directories":
			a = self.args(raw, scope)
			d = [self.path(x) for x in a
			    if x not in ("BEFORE", "AFTER", "SYSTEM")]
			if "BEFORE" in a:
				# CMake prepends the entries one at a time,
				# so they end up in reverse order.
				self.incdirs[:0] = d[::-1]
			else:
				self.incdirs.extend(d)
			return
		if name == "target_include_directories":
			a = self.args(raw, scope)
			t = a[0][4:] if a[0].startswith("obj.") else a[0]
			if t in self.db:
				self.db[t]["tincdirs"].extend(
				    self.path(x) for x in a[1:]
				    if x not in ("PRIVATE", "PUBLIC",
				    "INTERFACE", "SYSTEM", "BEFORE"))
			return
		if name in ("add_definitions", "add_compile_definitions"):
			a = self.args(raw, scope)
			self.dirdefs.extend(x if x.startswith("-D") else "-D"
			    + x
			    for x in a)
			return
		if name == "add_public_tablegen_target":
			t = self.args(raw, scope)[0]
			self.common.append(t)
			scope["LLVM_COMMON_DEPENDS"] = ";".join(self.common)
			return
		if name == "clang_tablegen":
			a = self.args(raw, scope)
			if "TARGET" in a:
				self.common.append(a[a.index("TARGET") + 1])
			return
		if name == "list":
			a = self.args(raw, scope)
			if a[:2] == ["APPEND", "LLVM_COMMON_DEPENDS"]:
				self.common.extend(a[2:])
				scope["LLVM_COMMON_DEPENDS"] = \
				    ";".join(self.common)
				return
			if a[:2] == ["REMOVE_ITEM", "LLVM_COMMON_DEPENDS"]:
				self.common = [x for x in self.common
				    if x not in a[2:]]
				scope["LLVM_COMMON_DEPENDS"] = \
				    ";".join(self.common)
				return
			if a and a[0] == "REMOVE_ITEM":
				cur = [x for x in scope.get(a[1], "").split(";")
				    if x]
				scope[a[1]] = ";".join(x for x in cur
				    if x not in a[2:])
				return
		if name == "set":
			a = self.args(raw, scope)
			if a and a[0] == "LLVM_COMMON_DEPENDS":
				v = [x for x in a[1:]
				    if x not in ("PARENT_SCOPE",)]
				self.common = v
				scope["LLVM_COMMON_DEPENDS"] = ";".join(v)
				return
		if name in ("tablegen",):
			return
		if name == "set_source_files_properties":
			a = self.args(raw, scope)
			k = a.index("PROPERTIES")
			props = dict(zip(a[k + 1::2], a[k + 2::2]))
			for f in a[:k]:
				self.srcprops.setdefault(f, {}).update(props)
			return
		if name == "string":
			a = self.args(raw, scope)
			if a and a[0] == "TOUPPER" and len(a) == 3:
				scope[a[2]] = a[1].upper()
			return
		super().call(name, raw, line, scope, depth)

	def lib(self, cmd, a, line, scope):
		kind = LIB_CMDS[cmd]
		name = a[0]
		if cmd == "add_llvm_target":
			name = "LLVM" + name
			# The add_llvm_target macro: include_directories(BEFORE
			# binary-dir source-dir) in the calling directory.
			self.incdirs[:0] = ["S/" + self.d, self.bin]
		srcs, opts, one, multi = [], set(), {}, {k: [] for k in MULTI}
		k, cur = 1, None
		while k < len(a):
			x = a[k]
			if x in OPTIONS:
				opts.add(x)
				cur = None
			elif x in ONE:
				one[x] = a[k + 1]
				k += 1
				cur = None
			elif x in MULTI:
				cur = x
			elif cur is None:
				srcs.append(x)
			else:
				multi[cur].append(x)
			k += 1
		lc = [x for x in scope.get("LLVM_LINK_COMPONENTS",
		    "").split(";")
		    if x]
		comps = multi["LINK_COMPONENTS"] + lc
		self.db[name] = {
			"name": name, "cmd": cmd, "kind": kind,
			"cmakelists": self.rel, "line": line, "dir": self.d,
			"srcs": srcs, "options": sorted(opts), "one": one,
			"link_components": comps,
			"link_libs": [x for x in multi["LINK_LIBS"]
			    if x not in EXCLUDED_LIBS],
			"excluded_libs": [x for x in multi["LINK_LIBS"]
			    if x in EXCLUDED_LIBS],
			"depends": list(multi["DEPENDS"]) + list(self.common),
			"defs": [], "incdirs": list(self.incdirs),
			"tincdirs": [], "links": [], "version": "",
			"dirdefs": list(self.dirdefs),
			"srcprops": self.srcprops,
			"visibility_preset": scope.get(
			    "CMAKE_CXX_VISIBILITY_PRESET", ""),
		}


class _Lines(list):
	"""Command list whose iteration records the current line."""

	def __init__(self, cmds, ev):
		super().__init__(cmds)
		self.ev = ev

	def __getitem__(self, i):
		r = list.__getitem__(self, i)
		if isinstance(i, int):
			self.ev.cur_line = r[2]
		elif isinstance(i, slice):
			return _Lines(r, self.ev)
		return r


# llvm_expand_pseudo_components: AllTargets<X> over the built targets.
PSEUDO = {
	"alltargetsasmparsers": "AsmParser",
	"alltargetscodegens": "CodeGen",
	"alltargetsdescs": "Desc",
	"alltargetsdisassemblers": "Disassembler",
	"alltargetsinfos": "Info",
	"alltargetsmcas": "TargetMCA",
}
# llvm_map_components_to_libnames: a target name selects these libraries.
TARGET_PARTS = ("CodeGen", "AsmPrinter", "AsmParser", "Desc",
    "Disassembler", "Info", "Utils")


def expand(comp, db, targets):
	"""Map one LLVM link component to library names, as LLVM-Config."""
	c = comp.lower()
	if c in PSEUDO:
		return [x for x in ("LLVM%s%s" % (t, PSEUDO[c])
		    for t in targets)
		    if x in db]
	for t in targets:
		if c == t.lower():
			return [x for x in ("LLVM%s%s" % (t, p)
			    for p in TARGET_PARTS) if x in db]
	for n, v in sorted(db.items()):
		if v["one"].get("COMPONENT_NAME", "").lower() == c:
			return [n]
	for n in sorted(db):
		if n.lower() == "llvm" + c:
			return [n]
	raise KeyError("unknown link component %s" % comp)


def deps(name, db, targets):
	"""Direct library dependencies and system libraries of a component."""
	v = db[name]
	out, sysl = [], []
	for c in v["link_components"]:
		out.extend(expand(c, db, targets))
	for x in v["link_libs"]:
		if x in db:
			out.append(x)
		elif x:
			sysl.append(x)
	seen = []
	for x in out:
		if x not in seen:
			seen.append(x)
	return seen, sysl


def closure(roots, db, targets):
	"""Libraries needed by roots, in a valid static link order.

	Each library precedes every library it depends on; a cycle is an
	error, since a single pass of a Unix static linker cannot resolve it.
	"""
	order, state, sysl = [], {}, []

	def visit(n, path):
		if state.get(n) == 2:
			return
		if state.get(n) == 1:
			raise ValueError("dependency cycle: %s" %
			    " -> ".join(path + [n]))
		state[n] = 1
		d, s = deps(n, db, targets)
		for x in s:
			if x not in sysl:
				sysl.append(x)
		for x in d:
			visit(x, path + [n])
		state[n] = 2
		order.append(n)

	for r in roots:
		visit(r, [])
	order.reverse()
	return order, sysl


# Resource headers copied by clang/lib/Headers/CMakeLists.txt (its
# "Copy header files from the source directory" foreach): the variables
# whose files are copied.
RESOURCE_VARS = ("files", "cuda_wrapper_files", "cuda_wrapper_bits_files",
    "cuda_wrapper_utility_files", "ppc_wrapper_files",
    "openmp_wrapper_files", "zos_wrapper_files", "hlsl_files",
    "llvm_libc_wrapper_files", "llvm_offload_wrapper_files")
RESOURCE_CMAKELISTS = "clang/lib/Headers/CMakeLists.txt"

# Dependency targets that are not TableGen targets.  llvm_vcsrevision_h
# (llvm/Support/VCSRevision.h) is written by configure, before make
# runs; clang-resource-headers is the resource directory, a separate
# part of the description that does not order compilation.
NOT_TABLEGEN = {"llvm_vcsrevision_h", "clang-resource-headers"}


def read_rules(path):
	return tr.read_mk(path)


class Needs:
	"""TableGen targets whose outputs a component's objects may include.

	CMake orders the compilation of a target after its DEPENDS (which
	include the directory's LLVM_COMMON_DEPENDS) and after the targets
	it links; the result is the transitive union over both.
	"""

	def __init__(self, db, targets, rules):
		self.db, self.targets = db, targets
		self.tg = {r[7] for r in rules if r[7] != "-"}
		# clang/CMakeLists.txt: clang-tablegen-targets depends on
		# omp_gen, ClangDriverOptions and the CLANG_TABLEGEN_TARGETS
		# defined before lib/ (those of clang/include).
		self.clang_all = ["omp_gen", "ClangDriverOptions"] + sorted(
		    {r[7] for r in rules if r[7] != "-" and
		    r[0].startswith("clang/include/")})
		self.memo = {}

	def expand(self, x):
		if x in self.tg:
			return [x]
		if x == "clang-tablegen-targets":
			return list(self.clang_all)
		if x in self.db:
			return self.of(x)
		if x in NOT_TABLEGEN:
			return []
		raise KeyError("unknown dependency target %s" % x)

	def of(self, n):
		if n in self.memo:
			return self.memo[n]
		self.memo[n] = []
		out = set()
		for x in self.db[n]["depends"]:
			out.update(self.expand(x))
		for x in deps(n, self.db, self.targets)[0]:
			out.update(self.of(x))
		self.memo[n] = sorted(out)
		return self.memo[n]


mkpath = mkdesc.mkpath


def bindir(d):
	proj = d.split("/")[0]
	sub = d[len(proj) + 1:]
	b = {"llvm": "", "clang": "tools/clang", "lld": "tools/lld"}[proj]
	return "G/" + "/".join(x for x in (b, sub) if x)


def includes(c):
	"""-I list in CMake order: current dirs, directory, target."""
	out = []
	for x in [bindir(c["dir"]), "S/" + c["dir"]] + c["incdirs"] + \
	    c["tincdirs"]:
		x = posixpath.normpath(x)
		if x not in out:
			out.append(x)
	return out


def definitions(c):
	"""Compile definitions the CMake target adds."""
	d = list(c["dirdefs"]) + list(c["defs"])
	if c["cmd"] == "add_clang_library":
		# add_clang_library: CLANG_EXPORTS (PUBLIC on obj.X).
		d.append("CLANG_EXPORTS")
	if c["kind"] == "program":
		# llvm_add_library/add_llvm_executable: static programs.
		d.append("LLVM_BUILD_STATIC")
	out = []
	for x in d:
		x = x if x.startswith("-D") else "-D" + x
		if x not in out:
			out.append(x)
	return out


LISTS_HEADER = """\
# Components of the host clang compiler: the link closure of the roots
# %s for the code-generation targets %s,
# derived from the CMake declarations of usr/src/contrib/llvm by
# usr/src/contrib/llvm/andromeda/scripts/components.py.  Regenerate and
# review on every LLVM upgrade.  Components that have a hand-written
# description (components/NAME.mk, used by the TableGen bootstrap) are not
# repeated here; the generator checks that their sources match the CMake
# declaration.  The variables are documented in the rules files of
# usr/src/tools/llvm: llvm.compile.mk, llvm.prog.mk and llvm.headers.mk.
# Paths: ${LLVM_SRC} is the LLVM source tree, ${GENDIR} the generated
# directory.
"""


TOOLCHAIN_HEADER = """\
# Components of the host LLVM toolchain beyond the compiler: the link
# closure of the roots
# %s
# for the code-generation targets %s,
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
"""

# Make targets of the toolchain products (GROUP of the description).
GROUPS = {
	"lld": "lld",
}
UTILITIES = ("llvm-ar", "llvm-nm", "llvm-objdump", "llvm-objcopy",
    "llvm-readobj", "llvm-size", "llvm-strings", "llvm-symbolizer",
    "llvm-dwarfdump", "llvm-cxxfilt", "llvm-profdata", "llvm-cov",
    "llvm-as", "llvm-dis", "llvm-link", "llc", "opt", "llvm-mc")
GROUPS.update((x, "utilities") for x in UTILITIES)


def wrapped(kw, words):
	"""KW lines holding WORDS, filled to 80 columns."""
	out, cur = [], kw
	for w in words:
		if cur != kw and len(cur) + 1 + len(w) > 80:
			out.append(cur)
			cur = kw
		cur += " " + w
	if cur != kw:
		out.append(cur)
	return out


def emit_lists(path, mode, roots, order, db, targets, rules, hand, resources):
	nd = Needs(db, targets, rules)
	lic = tr.HEADER[:tr.HEADER.index("# TableGen generation rules")]
	out = [lic.rstrip("\n") + "\n"]
	if mode == "compiler":
		out.append(LISTS_HEADER % (" ".join(roots),
		    " ".join(targets)))
	else:
		out.append(TOOLCHAIN_HEADER % ("\n".join(wrapped("#",
		    roots))[2:], " ".join(targets)))
	out[-1] = out[-1].rstrip("\n")
	for n in reversed(order):
		c = db[n]
		# A source named twice in one target is compiled once, as
		# CMake does.
		srcs = []
		for x in c["srcs"]:
			if x.endswith((".cpp", ".c")) and x not in srcs:
				srcs.append(x)
		if n in hand:
			want = sorted(posixpath.normpath(x) for x in srcs)
			if hand[n] != want:
				raise ValueError("%s: hand-written description "
				    "differs from the CMake declaration" % n)
			continue
		kind = "program" if c["kind"] == "program" else "library"
		f = {"KIND": [kind], "DIR": [c["dir"]],
		    "INCLUDES": [mkpath(x) for x in includes(c)],
		    "DEFS": definitions(c), "NEEDS": nd.of(n), "SRCS": srcs,
		    "SRCFLAGS": {}}
		for x in srcs:
			opts = c["srcprops"].get(x, {}).get("COMPILE_OPTIONS")
			if opts:
				f["SRCFLAGS"][x] = opts.split(";")
		if kind == "program":
			if "GENERATE_DRIVER" in c["options"]:
				# add_llvm_executable GENERATE_DRIVER: main()
				# from llvm-driver-template.cpp.in (configure).
				f["GSRCS"] = [bindir(c["dir"])[2:] + "/" + n +
				    "-driver.cpp"]
			f["LINKS"] = []
			if c["version"]:
				# VERSION property: NAME-VERSION and the
				# NAME link to it.
				f["EXE"] = ["%s-%s" % (n, c["version"])]
				f["LINKS"].append(n)
			f["LINKS"].extend(c["links"])
			# The program's own closure, in link order.
			f["LIBS"] = [x for x in closure([n], db, targets)[0]
			    if x != n]
			if n in GROUPS:
				f["GROUP"] = [GROUPS[n]]
		out.extend(mkdesc.component_block(mode, n, f,
		    ["%s: %s," % (n, c["cmd"]),
		    "%s line %s." % (c["cmakelists"], c["line"])]))
	if mode == "compiler":
		emit_resources(out, resources)
	with open(path, "w") as fh:
		fh.write("\n".join(out) + "\n")


def emit_resources(out, resources):
	out.extend(mkdesc.component_block("compiler", "clang-resource-headers",
	    {"KIND": ["headers"], "DIR": ["clang/lib/Headers"],
	    "HDRS": resources["src"], "GHDRS": resources["gen"]},
	    ["clang-resource-headers: %s." % RESOURCE_CMAKELISTS]))


def read_hand_lists(descdir, own):
	"""Sources (SRCS) of the other descriptions, as paths relative to
	DIR."""
	hand = {}
	for fn in sorted(os.listdir(descdir)):
		if not fn.endswith(".mk") or fn in (own, "tablegen.mk"):
			continue
		# A description may hold several components.
		comps, _ = mkdesc.components(os.path.join(descdir, fn))
		for name, f in comps.items():
			hand[name] = sorted(posixpath.normpath(x)
			    for x in f.get("SRCS", []))
	return hand



# The projects evaluated, in order, and the directory that adds each
# external project (add_llvm_external_project), whose state it inherits.
PROJECTS = ("llvm", "clang", "lld")
EXTERNAL_PARENT = {"lld": "llvm/tools"}


def walk(tree):
	"""CMakeLists.txt files in add_subdirectory order (parents first)."""
	out = []
	for proj in PROJECTS:
		for dp, dns, fns in os.walk(os.path.join(tree, proj)):
			dns[:] = sorted(dns)
			if "CMakeLists.txt" in fns:
				out.append(os.path.relpath(os.path.join(dp,
				    "CMakeLists.txt"), tree))
	return out


SKIP_TOP = {"llvm/CMakeLists.txt", "clang/CMakeLists.txt",
    "lld/CMakeLists.txt"}


def main():
	argv = sys.argv[1:]
	listdir, mode = None, "compiler"
	if argv[:1] == ["-l"]:
		listdir, argv = argv[1], argv[2:]
		if argv[:1] == ["-o"]:
			mode, argv = argv[1], argv[2:]
	if len(argv) < 3 or mode not in ("compiler", "toolchain"):
		sys.exit("usage: components.py [-l LISTS_DIR "
		    "[-o compiler|toolchain]] LLVM_TREE OUT_DIR ROOT...")
	tree, outdir, roots = argv[0], argv[1], argv[2:]
	targets = ["X86", "AArch64", "AMDGPU"]
	db, unresolved, state = {}, [], {}
	rules = []
	if listdir:
		rules = read_rules(os.path.join(listdir, "tablegen.mk"))
	resources = {"src": [], "gen": []}
	for rel in walk(tree):
		d = os.path.dirname(rel)
		parent = os.path.dirname(d)
		inh = ([], [], [])
		while parent and parent not in state:
			parent = os.path.dirname(parent)
		if parent in state:
			inh = state[parent]
		elif d in EXTERNAL_PARENT:
			# The adding directory, or its nearest evaluated
			# parent (llvm/tools/CMakeLists.txt is not imported).
			parent = EXTERNAL_PARENT[d]
			while parent not in state:
				parent = os.path.dirname(parent)
			inh = state[parent]
		ev = CEval(tree, rel, targets, db, unresolved, inh)
		ev.cur_line = 0
		if rel in SKIP_TOP:
			# The project files are not evaluated (they configure
			# the whole build); the directory state they leave for
			# lib/ and tools/ is modelled here: llvm/CMakeLists.txt
			# include_directories(LLVM_INCLUDE_DIR
			# LLVM_MAIN_INCLUDE_DIR); clang/CMakeLists.txt
			# include_directories(BEFORE binary/include
			# source/include) and the clang-tablegen-targets
			# common dependency.  Host-specific project settings
			# (SunOS) are applied by configure.
			if rel == "llvm/CMakeLists.txt":
				ev.incdirs = ["G/include", "S/llvm/include"]
			if rel == "clang/CMakeLists.txt":
				# Clang is configured inside llvm/ and inherits
				# its directory state.
				ev.incdirs = ["S/clang/include",
				    "G/tools/clang/include", "G/include",
				    "S/llvm/include"]
				ev.common = ["clang-tablegen-targets"]
			if rel == "lld/CMakeLists.txt":
				# LLD is added from llvm/tools: its state plus
				# include_directories(BEFORE binary/include
				# source/include).
				ev.incdirs[:0] = ["S/lld/include",
				    "G/tools/lld/include"]
			state[d] = (ev.incdirs, ev.dirdefs, ev.common)
			continue
		text = open(os.path.join(tree, rel), encoding="utf-8").read()
		try:
			cmds = tr.tokenize(text)
		except (SyntaxError, ValueError) as e:
			unresolved.append((rel, 0, "tokenize: %s" % e))
			continue
		try:
			ev.run(cmds, ev.scope)
		except Exception as e:
			unresolved.append((rel, ev.cur_line, "run: %r" % e))
		if rel == RESOURCE_CMAKELISTS:
			for v in RESOURCE_VARS:
				resources["src"].extend(x for x in
				    ev.scope.get(v, "").split(";") if x)
			resources["gen"] = [r[3][2:] for r in rules
			    if r[0] == rel]
		# include_directories() and add_definitions() apply to every
		# target of the directory, also those declared before them.
		for c in db.values():
			if c["cmakelists"] == rel:
				c["incdirs"] = list(ev.incdirs)
				c["dirdefs"] = list(ev.dirdefs)
		state[d] = (ev.incdirs, ev.dirdefs, ev.common)
	os.makedirs(outdir, exist_ok=True)
	with open(os.path.join(outdir, "components.json"), "w") as f:
		json.dump(db, f, indent=1, sort_keys=True)
	with open(os.path.join(outdir, "unresolved.tsv"), "w") as f:
		for r in unresolved:
			f.write("%s\t%s\t%s\n" % r)
	order, sysl = closure(roots, db, targets)
	with open(os.path.join(outdir, "closure.txt"), "w") as f:
		for n in order:
			f.write("%s\t%s\n" % (n, db[n]["dir"]))
	print("%d components, %d unresolved, closure %d, system %s" %
	    (len(db), len(unresolved), len(order), " ".join(sysl) or "-"))
	if listdir:
		# Written to OUT_DIR: the maintained components/MODE.mk is
		# replaced by hand after review (see the tools README).
		lst = os.path.join(outdir, mode + ".mk")
		emit_lists(lst, mode, roots, order, db, targets, rules,
		    read_hand_lists(listdir, mode + ".mk"), resources)
		if mode == "compiler":
			print("%s: %d resource headers, %d generated" % (lst,
			    len(resources["src"]), len(resources["gen"])))
		else:
			print("%s written" % lst)


if __name__ == "__main__":
	main()
