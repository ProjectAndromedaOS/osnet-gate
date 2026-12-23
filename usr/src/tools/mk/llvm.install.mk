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
# llvm.install.mk: installation of the host toolchain into TOOLDIR.
#
# Required inputs: LLVM_COMPONENTS, COMPONENTS.compiler and, for each
# component C, KIND.C, GROUP.C, PROG.C and LINKS.C (llvm.prog.mk);
# RESOURCE_HEADERS and RESDIR (llvm.headers.mk, llvm.defs.mk); TOOLDIR
# (sunos.own.mk).
# Outputs:
#   INSTALL_FILES  every installed file and link
#   rules: TOOLDIR/bin/E from PROG.C (E: its file name) for each program
#   of the toolchain, that is each program of COMPONENTS.compiler and
#   each component with a GROUP; TOOLDIR/bin/L -> E for each alias L;
#   TOOLDIR/lib/clang/MAJOR/include/H from RESDIR/H for each resource
#   header
#
# Non-obvious decisions:
# - The layout below TOOLDIR is LLVM's installation layout: bin/ and the
#   resource directory lib/clang/MAJOR, which clang finds from the
#   directory of its executable, so the installed clang uses the
#   installed headers.  The programs keep their LLVM names.  The TableGen
#   generators are tools of this build only and are not installed.
# - A file is copied to a temporary name and renamed, so an interrupted
#   installation never leaves a truncated file that looks up to date; it
#   is installed again when the built file is newer.  Aliases are relative
#   symbolic links, as in LLVM_BINDIR.
# - Nothing is ever removed from TOOLDIR; clean does not touch it.
#

_INST_BIN=	${TOOLDIR}/bin
_INST_RES=	${TOOLDIR}/lib/clang/${LLVM_VERSION_MAJOR}/include

.for c in ${LLVM_COMPONENTS}
.if ${KIND.${c}} == "program" && \
    (!empty(GROUP.${c}:U) || !empty(COMPONENTS.compiler:M${c}))
INSTALL_FILES+=	${_INST_BIN}/${PROG.${c}:T}
${_INST_BIN}/${PROG.${c}:T}: ${PROG.${c}}
	@mkdir -p ${.TARGET:H}
	cp ${PROG.${c}} ${.TARGET}.tmp && chmod 755 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}
.for l in ${LINKS.${c}:U}
INSTALL_FILES+=	${_INST_BIN}/${l}
${_INST_BIN}/${l}: ${_INST_BIN}/${PROG.${c}:T}
	rm -f ${.TARGET} && ln -s ${PROG.${c}:T} ${.TARGET}
.endfor
.endif
.endfor

.for h in ${RESOURCE_HEADERS:S,^${RESDIR}/,,}
INSTALL_FILES+=	${_INST_RES}/${h}
${_INST_RES}/${h}: ${RESDIR}/${h}
	@mkdir -p ${.TARGET:H}
	cp ${RESDIR}/${h} ${.TARGET}.tmp && mv -f ${.TARGET}.tmp ${.TARGET}
.endfor
