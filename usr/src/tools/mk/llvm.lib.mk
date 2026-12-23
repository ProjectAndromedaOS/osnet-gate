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
# llvm.lib.mk: static archives (host libraries).
#
# Required inputs: LLVM_COMPONENTS; KIND.C and OBJS.C (llvm.compile.mk) of
# each component C.
# Outputs:
#   LIB.C            OBJDIR/lib/libC.a, for each C of KIND "library"
#   LIB_CLEANFILES   every archive
#   rules: LIB.C from OBJS.C, created afresh with ARFLAGS (llvm.config.mk
#   checks for deterministic "q" archives) and indexed with RANLIBFLAGS
#
# Non-obvious decisions:
# - The archive is removed and recreated, never updated: "r" would let a
#   member replace another one of the same name (clangCodeGen has two
#   ARM.o), and a recreated archive holds exactly the current objects.
# - OBJECTS components (KIND "objects") have no archive: their objects are
#   linked directly into the programs (llvm.prog.mk).
#

.for c in ${LLVM_COMPONENTS}
.if ${KIND.${c}} == "library"
LIB.${c}=	${OBJDIR}/lib/lib${c}.a
LIB_CLEANFILES+=	${LIB.${c}}
${LIB.${c}}: ${OBJS.${c}}
	@mkdir -p ${OBJDIR}/lib
	rm -f ${.TARGET}
	${HOST_AR} ${ARFLAGS} ${.TARGET} ${OBJS.${c}}
	${HOST_RANLIB} ${RANLIBFLAGS} ${.TARGET}
.endif
.endfor
