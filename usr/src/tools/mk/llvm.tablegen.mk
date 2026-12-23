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
# llvm.tablegen.mk: TableGen invocations (generated headers and sources).
#
# Required inputs, one rule per generated output R (a path relative to
# GENDIR, components/tablegen.mk):
#   TBLGEN_RULES         the outputs R, in description order
#   TG_GEN.R             generator: llvm-min-tblgen, llvm-tblgen or
#                        clang-tblgen, a program of LLVM_BINDIR
#   TG_TD.R              the .td input
#   TG_INCLUDES.R        include directories (-I), in order
#   TG_ARGS.R            generator arguments (-gen-...)
#   TG_CMAKELISTS.R      the CMakeLists.txt that declares the rule; its
#                        project (clang/, lld/) adds that project's
#                        include directory before llvm/include
# Optional inputs:
#   TG_TARGET.R          the CMake target the output belongs to (the
#                        name the components' NEEDS refer to)
#   TG_LINE.R            the line of the declaration (documentation)
#   DAGISEL_FLAGS        added to -gen-dag-isel (llvm.defs.mk)
# Outputs:
#   TBLGEN_STAMP.R       OBJDIR/tblgen/R.stamp, the stamp of rule R
#   TBLGEN_FILES.R       the outputs of rule R: R and, for
#                        -gen-register-info, the four files below
#   TBLGEN_OUTPUTS.T     the outputs of CMake target T
#   TABLES.G             the outputs of generator G
#   TBLGEN_STAMPS        the stamp of every rule
#   TBLGEN_CLEANFILES    every output
#   rules: OBJDIR/tblgen/R.stamp runs the generator; every output of the
#   rule depends on it, without commands of its own
#
# Non-obvious decisions:
# - The stamp is the real target.  TableGen rewrites an output only when
#   its content changes (--write-if-changed), so the consumers of a table
#   that is regenerated identically are not rebuilt.
# - A rule with -gen-register-info also writes REnums.inc, RHeader.inc,
#   RMCDesc.inc and RTargetDesc.inc (R without .inc).
# - An output removed behind the stamp's back is regenerated through the
#   stamp: when an output of the rule is missing as the description is
#   read (exists()), the stamp depends on the phony _TBLGEN_MISSING and
#   is made again, once, however many of its outputs are missing.  The
#   outputs have no commands: an output that is present is never an
#   action of the build, and after the stamp is made bmake reads the
#   output's time again (RECHECK), so an output that TableGen did not
#   rewrite does not make its consumers out of date.  They are marked
#   .MAKE, so that make -n reads their time as well: a dry run lists the
#   rules that would run, not the consumers of tables they might change.
# - The command line lives in components/tablegen.mk and this file: the
#   stamps depend on both, and on the build record (DAGISEL_FLAGS,
#   llvm.config.mk), so a changed description reruns the rules (identical
#   outputs keep their time stamps).
# - TableGen's -d dependency file is normalised by tblgen-dep.awk (target
#   the stamp, an empty rule for every input) and read with .dinclude.
#

TBLGEN_DESCRIPTION=	${LLVM_TOOLS}/components/tablegen.mk \
			${TOOLS_MK}/llvm.tablegen.mk

_TGREGINFO=	Enums Header MCDesc TargetDesc
.for r in ${TBLGEN_RULES}
TBLGEN_STAMP.${r}=	${OBJDIR}/tblgen/${r}.stamp
TBLGEN_FILES.${r}=	${GENDIR}/${r}
.if !empty(TG_ARGS.${r}:M-gen-register-info)
TBLGEN_FILES.${r}+=	${_TGREGINFO:@s@${GENDIR}/${r:R}${s}.inc@}
.endif
.if !empty(TG_TARGET.${r}:U)
TBLGEN_OUTPUTS.${TG_TARGET.${r}}+=	${TBLGEN_FILES.${r}}
.endif
TABLES.${TG_GEN.${r}}+=	${TBLGEN_FILES.${r}}
TBLGEN_STAMPS+=		${TBLGEN_STAMP.${r}}
TBLGEN_CLEANFILES+=	${TBLGEN_FILES.${r}}

_TGINC.${r}=	${TG_INCLUDES.${r}:@i@-I ${i}@}
.if !empty(TG_CMAKELISTS.${r}:Mclang/*)
_TGINC.${r}+=	-I ${LLVM_SRC}/clang/include
.elif !empty(TG_CMAKELISTS.${r}:Mlld/*)
_TGINC.${r}+=	-I ${LLVM_SRC}/lld/include
.endif
_TGINC.${r}+=	-I ${LLVM_SRC}/llvm/include
_TGARGS.${r}=	${TG_ARGS.${r}}
.if !empty(TG_ARGS.${r}:M-gen-dag-isel)
_TGARGS.${r}+=	${DAGISEL_FLAGS}
.endif

${TBLGEN_STAMP.${r}}: ${TG_TD.${r}} ${LLVM_BINDIR}/${TG_GEN.${r}} \
    ${OBJDIR}/config/build ${TBLGEN_DESCRIPTION}
	@mkdir -p ${GENDIR}/${r:H} ${.TARGET:H}
	${LLVM_BINDIR}/${TG_GEN.${r}} ${_TGARGS.${r}} ${_TGINC.${r}} \
	    ${TG_TD.${r}} --write-if-changed -o ${GENDIR}/${r} \
	    -d ${.TARGET}.d.tmp
	${AWK} -v stamp=${.TARGET} -f ${TOOLS_MK}/tblgen-dep.awk \
	    ${.TARGET}.d.tmp > ${.TARGET}.d
	rm -f ${.TARGET}.d.tmp
	touch ${.TARGET}

# The outputs and their recovery (see above).
.for o in ${TBLGEN_FILES.${r}}
${o}: ${TBLGEN_STAMP.${r}} .MAKE
.if !exists(${o})
${TBLGEN_STAMP.${r}}: _TBLGEN_MISSING
.endif
.endfor
.endfor
_TBLGEN_MISSING: .PHONY

.for s in ${TBLGEN_STAMPS}
.dinclude "${s}.d"
.endfor
