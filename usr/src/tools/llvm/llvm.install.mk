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
# The layout below TOOLDIR is LLVM's installation layout: bin/ and the
# resource directory lib/clang/MAJOR, which clang finds from the directory
# of its executable.  The TableGen generators are not installed.  A file
# is copied to a temporary name and renamed, so an interrupted
# installation never leaves a truncated file that looks up to date.
# Nothing is ever removed from TOOLDIR.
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
