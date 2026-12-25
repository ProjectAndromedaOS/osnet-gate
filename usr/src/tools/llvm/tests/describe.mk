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
# describe.mk: print the build description of an object directory, for
# the test suites (tests/lib.sh, ordercheck.awk).
#
# Usage, in usr/src/tools/llvm, with the configuration that build.sh
# exports in the environment and the object directory:
#   ${TOOLDIR}/bin/nbmake -f Makefile -f tests/describe.mk describe
#
# Reads only the documented outputs of the rules files and prints one
# record per line; the first word is the record kind, the second the
# component C:
#   C C KIND GROUP   a component (GROUP "-" when it has none)
#   O C OBJ          an object of C (OBJS.C)
#   T C TABLE        a TableGen output the objects of C are ordered
#                    after (READY_TABLES.C)
#   N C DEP          a component linked into C (OBJECTS.C, LIBS.C)
#   A C ARCHIVE      the archive of a library (LIB.C)
#   P C FILE         a product of a program (PRODUCTS.C: the executable
#                    first, then its aliases)
#   R T TABLE STAMP  a TableGen output and the stamp of its rule (T:
#                    the rule's CMake target, or "-")
#   G STAMP PROG     the generator executable a TableGen rule runs
#
# Every record is printed by its own command; records with an empty last
# field (a component without objects, ...) are printed as three words
# only and are ignored by the readers.
#

describe: .PHONY
.for c in ${LLVM_COMPONENTS}
	@printf 'C %s %s %s\n' ${c} ${KIND.${c}} ${GROUP.${c}:U-}
.if ${KIND.${c}} != "headers"
	@printf 'O ${c} %s\n' ${OBJS.${c}}
	@printf 'T ${c} %s\n' ${READY_TABLES.${c}}
.endif
	@printf 'N ${c} %s\n' ${OBJECTS.${c}:U} ${LIBS.${c}:U}
.if ${KIND.${c}} == "library"
	@printf 'A ${c} %s\n' ${LIB.${c}}
.elif ${KIND.${c}} == "program"
	@printf 'P ${c} %s\n' ${PRODUCTS.${c}}
.endif
.endfor
.for r in ${TBLGEN_RULES}
	@printf 'R ${TG_TARGET.${r}:U-} %s ${TBLGEN_STAMP.${r}}\n' \
	    ${TBLGEN_FILES.${r}}
	@printf 'G %s %s\n' ${TBLGEN_STAMP.${r}} ${LLVM_BINDIR}/${TG_GEN.${r}}
.endfor
