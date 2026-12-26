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

"""Writer and reader of the bmake component descriptions.

The LLVM build of usr/src/tools/llvm reads its components from
usr/src/tools/llvm/components/*.mk, plain bmake(1) variable assignments
(the variables are documented in the rules files of usr/src/tools/llvm:
llvm.compile.mk, llvm.lib.mk, llvm.prog.mk, llvm.headers.mk and
llvm.tablegen.mk).  components.py and tblgen_rules.py write them
with assign(); they read the other descriptions back with parse().  Paths
use the make variables ${LLVM_SRC} (LLVM source tree) and ${GENDIR}
(generated directory); the S/ and G/ prefixes of the CMake evaluators
are converted by mkpath() and unmkpath().
"""

import re

# Description variables of a component, in the order they are written.
COMPONENT_FIELDS = ("KIND", "DIR", "INCLUDES", "CPPFLAGS", "DEFS", "NEEDS",
    "OBJECTS", "CSRCS", "CDEFS", "SRCS", "GSRCS", "EXE", "LINKS", "LIBS",
    "GROUP", "HDRS", "GHDRS")


def braces(s):
	"""$(NAME) make references to the ${NAME} form of the descriptions
	(the CMake evaluators keep $(NAME), which CMake does not expand)."""
	return re.sub(r"\$\(([A-Za-z_][A-Za-z0-9_]*)\)", r"${\1}", s)


def mkpath(p):
	"""S/x and G/x to ${LLVM_SRC}/x and ${GENDIR}/x."""
	if p.startswith("S/"):
		return "${LLVM_SRC}/" + p[2:]
	if p.startswith("G/"):
		return "${GENDIR}/" + p[2:]
	raise ValueError("unexpected path %s" % p)


def unmkpath(p):
	"""The inverse of mkpath()."""
	if p.startswith("${LLVM_SRC}/"):
		return "S/" + p[len("${LLVM_SRC}/"):]
	if p.startswith("${GENDIR}/"):
		return "G/" + p[len("${GENDIR}/"):]
	raise ValueError("unexpected path %s" % p)


def assign(var, words, op="="):
	"""Lines of the assignment VAR OP WORDS: one word on the line of the
	variable, more one per continuation line."""
	words = [braces(w) for w in words]
	if not words:
		return []
	if len(words) == 1:
		return ["%s%s\t%s" % (var, op, words[0])]
	out = ["%s%s \\" % (var, op)]
	for i, w in enumerate(words):
		out.append("\t%s%s" % (w, " \\" if i < len(words) - 1 else ""))
	return out


_ASSIGN = re.compile(r"^([A-Za-z0-9_.${}/+-]+?)\s*([+?:!]?=)\s*(.*)$")


def parse(path):
	"""The assignments of a description as (var, op, words) tuples, in
	file order.  Only the subset that assign() writes is accepted:
	comments, blank lines and assignments with continuation lines."""
	out = []
	with open(path, encoding="utf-8") as f:
		lines = f.read().split("\n")
	i = 0
	while i < len(lines):
		line = lines[i]
		i += 1
		if not line.strip() or line.startswith("#"):
			continue
		while line.endswith("\\"):
			if i >= len(lines):
				raise ValueError(
				    "%s: continuation at end" % path)
			line = line[:-1] + " " + lines[i]
			i += 1
		m = _ASSIGN.match(line)
		if not m:
			raise ValueError("%s: not an assignment: %s" %
			    (path, line))
		out.append((m.group(1), m.group(2), m.group(3).split()))
	return out


def component_block(group, name, fields, comment=()):
	"""The description of component NAME: optional comment lines,
	COMPONENTS.GROUP+= NAME and FIELD.NAME for each FIELD present.
	FIELDS maps a field to its word list; SRCFLAGS maps a source to its
	flags (SRCFLAGS.NAME.SOURCE)."""
	out = [""] + ["# " + c for c in comment]
	out.extend(assign("COMPONENTS." + group, [name], "+="))
	for fld in COMPONENT_FIELDS:
		if fields.get(fld):
			out.extend(assign("%s.%s" % (fld, name), fields[fld]))
	for src, flags in fields.get("SRCFLAGS", {}).items():
		out.extend(assign("SRCFLAGS.%s.%s" % (name, src), flags))
	return out


def components(path):
	"""Components of a description: {name: {field: words}} and the
	order of their COMPONENTS.GROUP assignments as (group, name)."""
	comps, order = {}, []
	for var, op, words in parse(path):
		if var.startswith("COMPONENTS."):
			for w in words:
				order.append((var.split(".", 1)[1], w))
				comps.setdefault(w, {})
			continue
		fld, _, rest = var.partition(".")
		if fld == "SRCFLAGS":
			name, _, src = rest.partition(".")
			comps.setdefault(name, {}).setdefault("SRCFLAGS",
			    {})[src] = words
		elif fld in COMPONENT_FIELDS:
			comps.setdefault(rest, {})[fld] = words
		else:
			raise ValueError(
			    "%s: unknown variable %s" % (path, var))
	return comps, order
