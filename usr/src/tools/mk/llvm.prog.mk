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
# llvm.prog.mk: host programs and their aliases.
#
# Required inputs: LLVM_COMPONENTS; for each component C of KIND
# "program": OBJS.C (llvm.compile.mk) and, optionally:
#   EXE.C        executable file name (default: C)
#   OBJECTS.C    object components whose objects are linked in
#   LIBS.C       library components linked in, in link order
#   LINKS.C      aliases: names of symbolic links to the executable
#   GROUP.C      the public target that builds C (llvm.targets.mk)
# Outputs:
#   PROG.C       LLVM_BINDIR/EXE.C
#   PRODUCTS.C   PROG.C and its aliases
#   PROG_CLEANFILES  every executable and alias
#   rules: PROG.C linked with HOST_CXX from OBJS.C, the objects of
#   OBJECTS.C and the archives of LIBS.C, then HOST_LIBS and SYSLIBS (the
#   libraries found by the host checks, llvm.config.mk); each alias
#   LLVM_BINDIR/L -> EXE.C
#
# Non-obvious decisions:
# - The executable is linked to PROG.C.tmp and renamed, so an interrupted
#   link never leaves a truncated program that looks up to date.
# - Aliases are relative symbolic links, not copies: one executable,
#   selected by its name (clang++, ld.lld, llvm-ranlib, ...).
#

.for c in ${LLVM_COMPONENTS}
.if ${KIND.${c}} == "program"
PROG.${c}=	${LLVM_BINDIR}/${EXE.${c}:U${c}}
_LINKOBJS.${c}=	${OBJS.${c}} ${OBJECTS.${c}:U:@o@${OBJS.${o}}@}
_LINKLIBS.${c}=	${LIBS.${c}:U:@l@${OBJDIR}/lib/lib${l}.a@}
PRODUCTS.${c}=	${PROG.${c}} ${LINKS.${c}:U:@l@${LLVM_BINDIR}/${l}@}
PROG_CLEANFILES+=	${PRODUCTS.${c}}
${PROG.${c}}: ${_LINKOBJS.${c}} ${_LINKLIBS.${c}}
	@mkdir -p ${LLVM_BINDIR}
	${HOST_CXX} ${HOST_LDFLAGS} -o ${.TARGET}.tmp ${_LINKOBJS.${c}} \
	    ${_LINKLIBS.${c}} ${HOST_LIBS} ${SYSLIBS}
	mv ${.TARGET}.tmp ${.TARGET}
.for l in ${LINKS.${c}:U}
${LLVM_BINDIR}/${l}: ${PROG.${c}}
	rm -f ${.TARGET} && ln -s ${PROG.${c}:T} ${.TARGET}
.endfor
.endif
.endfor
