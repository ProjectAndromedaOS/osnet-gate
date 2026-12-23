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
# Andromeda LLVM host bootstrap: check that the build order is complete.
#
# Usage: awk [-v ROOTS="C ..."] -f ordercheck.awk DESCRIPTION
#
# DESCRIPTION is the output of tests/describe.mk for an object directory.
# The objects of a component C are ordered after the TableGen outputs
# READY_TABLES.C (T records, tools/mk/llvm.compile.mk); the compiler
# dependency files of a finished build (OBJ.d) name the tables each
# object really includes.  Every table that an object includes must be
# among the tables its component is ordered after: otherwise a parallel
# first build could compile the object before the table exists.  Prints
# one line per violation and the totals; exits 1 if there is a violation
# or a dependency file is missing.
#
# Without ROOTS every object of the description is checked, which needs
# the dependency files of a complete build.  With ROOTS only the objects
# of the components ROOTS and of the components they link (N records,
# transitively) are checked; the other objects are counted as excluded.
# Exits 2 if a root is not a component or the closure holds no object.
#

$1 == "C" { comp[$2] = 1; order[++ncomp] = $2 }
$1 == "O" && NF == 3 { objs[$2] = objs[$2] " " $3 }
$1 == "T" && NF == 3 { ready[$2, $3] = 1 }
$1 == "N" && NF == 3 { links[$2] = links[$2] " " $3 }
$1 == "R" && NF == 4 { table[$3] = 1 }

function walk(c,    n, l, j) {
	if (c in reached)
		return
	reached[c] = 1
	n = split(links[c], l, " ")
	for (j = 1; j <= n; j++)
		walk(l[j])
}

END {
	bad = missing = nobj = nref = nexcl = 0
	if (ROOTS != "") {
		nr = split(ROOTS, rl, " ")
		for (i = 1; i <= nr; i++) {
			if (!(rl[i] in comp)) {
				print "not a component: " rl[i]
				exit 2
			}
			walk(rl[i])
		}
	}
	for (c = 1; c <= ncomp; c++) {
		m = order[c]
		no = split(objs[m], ol, " ")
		if (ROOTS != "" && !(m in reached)) {
			nexcl += no
			continue
		}
		for (k = 1; k <= no; k++) {
			d = ol[k] ".d"
			nobj++
			seen = 0
			while ((r = (getline line < d)) > 0) {
				seen = 1
				nt = split(line, tl, /[ \t]+/)
				for (j = 1; j <= nt; j++) {
					t = tl[j]
					sub(/:$/, "", t)
					if (!(t in table) || (d, t) in done)
						continue
					done[d, t] = 1
					nref++
					if (!((m, t) in ready)) {
						print "unordered: " m ": " \
						    ol[k] " includes " t
						bad++
					}
				}
			}
			close(d)
			if (r < 0 || !seen) {
				print "missing dependency file: " d
				missing++
			}
		}
	}
	if (ROOTS != "") {
		printf "roots %s: objects in closure %d, " \
		    "objects excluded %d\n", ROOTS, nobj, nexcl
		if (nobj == 0)
			exit 2
	}
	printf "objects %d, table references %d, unordered %d, " \
	    "missing dependency files %d\n", nobj, nref, bad, missing
	exit (bad > 0 || missing > 0)
}
