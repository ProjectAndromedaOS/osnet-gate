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
# Andromeda LLVM import: derive the TableGen generation rules of the
# retained configuration from the LLVM 23.1.8 CMake declarations
# (maintenance tool; never run during a build, CMake is never run).
#
# Usage: tblgen_rules.py LLVM_TREE OUT.mk [TARGET ...]
#
# Evaluates, for every CMakeLists.txt of the tree that calls tablegen() or
# clang_tablegen(), the subset of the CMake language those files use:
# set, list(APPEND), macro/function definitions and calls, foreach and
# if/elseif/else with variable truth, NOT/AND/OR, STREQUAL and IN_LIST.
# An unsupported construct on an evaluated path is an error.  The result
# reproduces the semantics of tablegen() in llvm/cmake/modules/TableGen.cmake
# and clang_tablegen() in clang/cmake/modules/AddClang.cmake:
#   generator   llvm-min-tblgen below llvm/include/llvm (LLVM_HEADERS),
#               llvm-tblgen for other LLVM rules, clang-tblgen for CLANG
#   input       LLVM_TARGET_DEFINITIONS (or SOURCE), relative to the
#               CMakeLists directory unless absolute
#   includes    the CMakeLists directory, then EXTRA_INCLUDES
#   outputs     the named output in the CMake binary directory of the
#               CMakeLists, plus the four extra -gen-register-info outputs
# Default targets: X86 AArch64 AMDGPU.
#
# Each rule is a record (cmakelists line generator output td includes args
# cmake_target).  Paths: "S/<path>" below the LLVM tree, "G/<path>" below
# the generated directory (CMake binary layout: llvm/X -> X, clang/X ->
# tools/clang/X, lld/X -> tools/lld/X); includes is a ';'-separated list.
# OUT.mk is the bmake description of the rules, sorted, without
# timestamps (usr/src/tools/llvm/components/tablegen.mk; the variables
# are documented in usr/src/tools/llvm/llvm.tablegen.mk): write_mk()
# writes it and read_mk() reads it back into records.
#

import os
import re
import sys

import mkdesc

BOOL_FALSE = {"", "0", "OFF", "NO", "FALSE", "N", "IGNORE", "NOTFOUND"}


def truthy(v):
	return not (v.upper() in BOOL_FALSE or v.upper().endswith("-NOTFOUND"))


def tokenize(text):
	"""Return a list of (name, [(arg, quoted)], line)."""
	cmds = []
	i, n, line = 0, len(text), 1
	while i < n:
		c = text[i]
		if c == "\n":
			line += 1
			i += 1
		elif c in " \t\r":
			i += 1
		elif c == "#":
			m = re.match(r"#\[(=*)\[", text[i:])
			if m:
				end = text.index("]" + m.group(1) + "]", i)
				line += text.count("\n", i, end)
				i = end + len(m.group(0))
			else:
				while i < n and text[i] != "\n":
					i += 1
		else:
			m = re.match(r"[A-Za-z_][A-Za-z0-9_]*", text[i:])
			if not m:
				raise SyntaxError("line %d: unexpected %r"
				    % (line, c))
			name = m.group(0).lower()
			i += len(name)
			while text[i] in " \t":
				i += 1
			if text[i] != "(":
				raise SyntaxError("line %d: expected (" % line)
			i += 1
			start_line = line
			args, depth, cur = [], 0, None
			while True:
				c = text[i]
				if c == '"' and cur is not None:
					# unquoted_legacy (-opt="v"): CMake
					# keeps the quotes in the argument; the
					# shell running the custom command
					# removes them.
					j = text.index('"', i + 1)
					line += text.count("\n", i, j)
					cur += text[i:j + 1]
					i = j + 1
				elif c == '"':
					j = i + 1
					buf = []
					while text[j] != '"':
						if text[j] == "\\":
							buf.append(
							    text[j:j + 2])
							j += 2
							continue
						if text[j] == "\n":
							line += 1
						buf.append(text[j])
						j += 1
					args.append(("".join(buf), True))
					i = j + 1
				elif c == "#":
					while text[i] != "\n":
						i += 1
				elif c in " \t\r\n":
					if c == "\n":
						line += 1
					if cur is not None:
						args.append((cur, False))
						cur = None
					i += 1
				elif c == "(":
					depth += 1
					cur = (cur or "") + c
					i += 1
				elif c == ")":
					if depth == 0:
						if cur is not None:
							args.append(
							    (cur, False))
						i += 1
						break
					depth -= 1
					cur = (cur or "") + c
					i += 1
				else:
					cur = (cur or "") + c
					i += 1
			cmds.append((name, args, start_line))
	return cmds


class Eval:
	def __init__(self, tree, rel, targets, records):
		self.tree = tree
		self.rel = rel
		self.d = os.path.dirname(rel)
		self.records = records
		proj = rel.split("/", 1)[0]
		self.proj = proj
		self.bindir = {"llvm": "", "clang": "tools/clang",
		    "lld": "tools/lld"}[proj]
		sub = self.d[len(proj) + 1:] if self.d != proj else ""
		self.bin = "G/" + "/".join(x for x in (self.bindir, sub) if x)
		src = "S/" + self.d
		self.scope = {
			"CMAKE_CURRENT_SOURCE_DIR": src,
			"CMAKE_CURRENT_BINARY_DIR": self.bin,
			"PROJECT_SOURCE_DIR": "S/" + proj,
			"LLVM_MAIN_SRC_DIR": "S/llvm",
			"LLVM_MAIN_INCLUDE_DIR": "S/llvm/include",
			"CLANG_SOURCE_DIR": "S/clang",
			"LLD_SOURCE_DIR": "S/lld",
			"LLVM_TARGETS_TO_BUILD": ";".join(targets),
			"CLANG_ENABLE_CIR": "OFF",
			"CLANG_ENABLE_HLSL": "OFF",
			"LLVM_ENABLE_IDE": "OFF",
			"CMAKE_CFG_INTDIR": ".",
		}
		if self.d.startswith("llvm/include/llvm"):
			self.scope["LLVM_TABLEGEN_PROJECT"] = "LLVM_HEADERS"
		self.macros = {}
		self.pending = []

	def expand(self, s, scope):
		prev = None
		while prev != s:
			prev = s
			s = re.sub(r"\$\{([A-Za-z0-9_]+)\}",
			    lambda m: scope.get(m.group(1), ""), s)
		return s

	def args(self, raw, scope):
		out = []
		for a, q in raw:
			v = self.expand(a, scope)
			if q:
				out.append(v)
			elif v != "":
				out.extend(x for x in v.split(";") if x != "")
		return out

	def cond(self, toks, scope):
		toks = list(toks)

		def val(t):
			if isinstance(t, Lit):
				return str(t)
			return scope.get(t, t)

		def atom(i):
			t = toks[i]
			if isinstance(t, Lit):
				if i + 2 <= len(toks) - 1 and toks[i + 1] in (
				    "STREQUAL", "IN_LIST"):
					pass
				else:
					return truthy(str(t)), i + 1
			if t == "(" and not isinstance(t, Lit):
				v, i = disj(i + 1)
				assert toks[i] == ")"
				return v, i + 1
			if t == "NOT":
				v, i = atom(i + 1)
				return not v, i
			if t == "DEFINED":
				return toks[i + 1] in scope, i + 2
			if t in ("TARGET", "EXISTS", "COMMAND", "POLICY"):
				raise ValueError("unsupported if(%s)" % t)
			if i + 2 <= len(toks) - 1 and \
			    toks[i + 1] in ("STREQUAL", "IN_LIST", "EQUAL",
			    "MATCHES", "VERSION_LESS", "VERSION_GREATER_EQUAL"):
				op, r = toks[i + 1], toks[i + 2]
				lv = val(t)
				if op == "STREQUAL":
					return lv == val(r), i + 3
				if op == "IN_LIST":
					return t in scope.get(r,
					    "").split(";"), i + 3
				raise ValueError("unsupported if operator "
				    + op)
			if isinstance(t, Lit):
				return truthy(str(t)), i + 1
			v = scope[t] if t in scope else t
			if t not in scope and \
			    re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", t) and \
			    t.upper() not in ("ON", "OFF", "TRUE", "FALSE",
			    "YES", "NO"):
				v = ""
			return truthy(v), i + 1

		def conj(i):
			v, i = atom(i)
			while i < len(toks) and toks[i] == "AND":
				w, i = atom(i + 1)
				v = v and w
			return v, i

		def disj(i):
			v, i = conj(i)
			while i < len(toks) and toks[i] == "OR":
				w, i = conj(i + 1)
				v = v or w
			return v, i

		v, i = disj(0)
		if i != len(toks):
			raise ValueError("cannot evaluate if(%s)"
			    % " ".join(toks))
		return v

	def cond_tokens(self, raw, scope):
		toks = []
		for a, q in raw:
			if q:
				# A quoted argument is a literal string.
				toks.append(Lit(self.expand(a, scope)))
				continue
			# Expand ${} but keep bare names for variable lookup.
			s = self.expand(a, scope) if "${" in a else a
			for t in re.findall(r"\(|\)|[^()]+", s):
				toks.append(t)
		return toks

	def run(self, cmds, scope, depth=0):
		i = 0
		while i < len(cmds):
			name, raw, line = cmds[i]
			if name in ("macro", "function"):
				j, lvl = i + 1, 1
				while lvl:
					if cmds[j][0] == name:
						lvl += 1
					elif cmds[j][0] == "end" + name:
						lvl -= 1
					j += 1
				a = self.args(raw, scope)
				self.macros[a[0].lower()] = (name, a[1:],
				    cmds[i + 1:j - 1])
				i = j
				continue
			if name == "if":
				# Collect branches.
				branches, j, lvl = [(raw, i)], i + 1, 1
				while True:
					n2 = cmds[j][0]
					if n2 == "if":
						lvl += 1
					elif n2 == "endif":
						lvl -= 1
						if lvl == 0:
							break
					elif n2 in ("elseif",
					    "else") and lvl == 1:
						branches.append((cmds[j][1]
						    if n2 == "elseif"
						    else None, j))
					j += 1
				bounds = [b[1] for b in branches] + [j]
				for k, (c, start) in enumerate(branches):
					if c is None or self.cond(
					    self.cond_tokens(c, scope), scope):
						end = bounds[k + 1]
						self.run(cmds[start + 1:end],
						    scope, depth)
						break
				i = j + 1
				continue
			if name == "foreach":
				j, lvl = i + 1, 1
				while lvl:
					if cmds[j][0] == "foreach":
						lvl += 1
					elif cmds[j][0] == "endforeach":
						lvl -= 1
					j += 1
				a = self.args(raw, scope)
				var, items = a[0], a[1:]
				if items[:1] == ["IN"]:
					if items[1] == "ITEMS":
						items = items[2:]
					elif items[1] == "LISTS":
						items = [x for l in items[2:]
						    for x in scope.get(l,
						    "").split(";") if x]
					else:
						raise ValueError("foreach IN "
						    + items[1])
				for it in items:
					scope[var] = it
					self.run(cmds[i + 1:j - 1],
					    scope, depth)
				i = j
				continue
			self.call(name, raw, line, scope, depth)
			i += 1

	def call(self, name, raw, line, scope, depth):
		if name == "set":
			a = self.args(raw, scope)
			if a and a[-1] == "PARENT_SCOPE":
				a = a[:-1]
			if a and len(a) > 1 and a[-2:-1] == ["CACHE"]:
				return
			if "CACHE" in a:
				a = a[:a.index("CACHE")]
			scope[a[0]] = ";".join(a[1:])
		elif name == "list":
			a = self.args(raw, scope)
			if a[0] == "APPEND":
				cur = [x for x in scope.get(a[1], "").split(";")
				    if x]
				scope[a[1]] = ";".join(cur + a[2:])
		elif name == "tablegen":
			self.tablegen(self.args(raw, scope), line, scope)
		elif name == "add_public_tablegen_target":
			t = self.args(raw, scope)[0]
			for k in self.pending:
				self.records[k] = self.records[k][:-1] + (t,)
			self.pending = []
		elif name == "clang_tablegen":
			a = self.args(raw, scope)
			kw = {"SOURCE": None, "TARGET": None}
			rest, k = [], 0
			while k < len(a):
				if a[k] in kw:
					kw[a[k]] = a[k + 1]
					k += 2
				else:
					rest.append(a[k])
					k += 1
			if kw["SOURCE"] is None:
				raise ValueError(
				    "clang_tablegen without SOURCE")
			sub = dict(scope)
			sub["LLVM_TARGET_DEFINITIONS"] = kw["SOURCE"]
			self.tablegen(["CLANG"] + rest, line, sub)
			if kw["TARGET"]:
				k = self.pending.pop()
				self.records[k] = (self.records[k][:-1] +
				    (kw["TARGET"],))
		elif name in self.macros:
			kind, params, body = self.macros[name]
			a = self.args(raw, scope)
			if kind == "function":
				sub = dict(scope)
			else:
				sub = scope
			saved = {p: sub.get(p) for p in params + ["ARGN"]}
			for k, p in enumerate(params):
				sub[p] = a[k] if k < len(a) else ""
			sub["ARGN"] = ";".join(a[len(params):])
			self.run(body, sub, depth + 1)
			if kind == "macro":
				for p, v in saved.items():
					if v is None:
						sub.pop(p, None)
					else:
						sub[p] = v

	def tablegen(self, a, line, scope):
		project, ofn = a[0], a[1]
		rest = a[2:]
		extra, args, k = [], [], 0
		while k < len(rest):
			if rest[k] == "EXTRA_INCLUDES":
				k += 1
				while k < len(rest) and \
				    rest[k] not in ("DEPENDS",):
					extra.append(rest[k])
					k += 1
			elif rest[k] == "DEPENDS":
				k += 1
				while k < len(rest) and \
				    rest[k] != "EXTRA_INCLUDES":
					k += 1
			else:
				args.append(rest[k])
				k += 1
		eff = scope.get(project + "_TABLEGEN_PROJECT", "") or project
		if project == "LLVM" and scope.get("LLVM_TABLEGEN_PROJECT"):
			eff = scope["LLVM_TABLEGEN_PROJECT"]
		gen = {"LLVM_HEADERS": "llvm-min-tblgen", "LLVM": "llvm-tblgen",
		    "CLANG": "clang-tblgen"}[eff]
		td = scope["LLVM_TARGET_DEFINITIONS"]
		if not td.startswith("S/"):
			td = scope["CMAKE_CURRENT_SOURCE_DIR"] + "/" + td
		td = norm(td)
		incs = [scope["CMAKE_CURRENT_SOURCE_DIR"]] + \
		    [norm(x.rstrip("/")) for x in extra]
		out = norm(scope["CMAKE_CURRENT_BINARY_DIR"] + "/" + ofn)
		self.pending.append(len(self.records))
		self.records.append((self.rel, line, gen, out, td,
		    ";".join(incs), " ".join(args), "-"))


class Lit(str):
	"""Quoted if() argument: never looked up as a variable name."""


def norm(p):
	head, rest = p.split("/", 1)
	return head + "/" + os.path.normpath(rest)


# Leading comment of the rules file: licence header and description.
HEADER = """\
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

# TableGen generation rules of the retained LLVM 23.1.8 configuration
# (targets X86 AArch64 AMDGPU).  Derived from the CMake declarations by
# usr/src/contrib/llvm/andromeda/scripts/tblgen_rules.py; regenerate and
# review on every LLVM upgrade.  One rule per output: TBLGEN_RULES names
# the output relative to ${GENDIR} (CMake binary layout) and the TG_
# variables of that name describe it; see usr/src/tools/llvm/llvm.tablegen.mk.
"""

# Record fields and their description variables (TG_<FIELD>.<output>).
MK_FIELDS = (("CMAKELISTS", 0), ("LINE", 1), ("GEN", 2), ("TD", 4),
    ("INCLUDES", 5), ("ARGS", 6), ("TARGET", 7))


def write_mk(path, recs):
	"""Write the records RECS as the bmake description PATH."""
	out = [HEADER.rstrip("\n")]
	for r in recs:
		r = [str(x) for x in r]
		if not r[3].startswith("G/"):
			raise ValueError("output outside GENDIR: %s" % r[3])
		key = r[3][2:]
		out.append("")
		out.extend(mkdesc.assign("TBLGEN_RULES", [key], "+="))
		out.extend(mkdesc.assign("TG_CMAKELISTS." + key, [r[0]]))
		out.extend(mkdesc.assign("TG_LINE." + key, [r[1]]))
		out.extend(mkdesc.assign("TG_GEN." + key, [r[2]]))
		out.extend(mkdesc.assign("TG_TD." + key, [mkdesc.mkpath(r[4])]))
		out.extend(mkdesc.assign("TG_INCLUDES." + key,
		    [mkdesc.mkpath(x) for x in r[5].split(";") if x]))
		out.extend(mkdesc.assign("TG_ARGS." + key, [r[6]]))
		if r[7] != "-":
			out.extend(mkdesc.assign("TG_TARGET." + key, [r[7]]))
	with open(path, "w") as f:
		f.write("\n".join(out) + "\n")


def read_mk(path):
	"""The records of the bmake description PATH, in file order."""
	keys, val = [], {}
	for var, op, words in mkdesc.parse(path):
		if var == "TBLGEN_RULES":
			keys.extend(words)
			continue
		fld, _, key = var.partition(".")
		if not fld.startswith("TG_"):
			raise ValueError(
			    "%s: unknown variable %s" % (path, var))
		val[fld[3:], key] = words
	recs = []
	for k in keys:
		r = ["", "", "", "G/" + k, "", "", "", "-"]
		for fld, i in MK_FIELDS:
			w = val.get((fld, k), [])
			if fld == "TD":
				r[i] = mkdesc.unmkpath(w[0])
			elif fld == "INCLUDES":
				r[i] = ";".join(mkdesc.unmkpath(x) for x in w)
			elif fld == "TARGET":
				r[i] = w[0] if w else "-"
			else:
				r[i] = " ".join(w)
		recs.append(tuple(r))
	return recs


def main():
	tree, out = sys.argv[1], sys.argv[2]
	targets = sys.argv[3:] or ["X86", "AArch64", "AMDGPU"]
	recs = []
	files = []
	for dp, dns, fns in os.walk(tree):
		dns[:] = sorted(d for d in dns if d != "andromeda")
		if "CMakeLists.txt" in fns:
			rel = os.path.relpath(os.path.join(dp,
			    "CMakeLists.txt"), tree)
			text = open(os.path.join(dp, "CMakeLists.txt"),
			    encoding="utf-8").read()
			if re.search(r"^\s*(clang_)?tablegen\s*\(",
			    text, re.M) and \
			    rel.split("/")[0] in ("llvm", "clang", "lld"):
				files.append((rel, text))
	for rel, text in sorted(files):
		ev = Eval(tree, rel, targets, recs)
		cmds = tokenize(text)
		ev.run(cmds, ev.scope)
	recs.sort()
	outs = [r[3] for r in recs]
	if len(set(outs)) != len(outs):
		sys.exit("duplicate generated output")
	write_mk(out, recs)
	print("%d rules from %d CMakeLists" % (len(recs), len(files)))


if __name__ == "__main__":
	main()
