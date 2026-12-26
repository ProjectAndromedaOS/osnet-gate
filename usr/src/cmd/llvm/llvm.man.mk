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
# llvm.man.mk: section 1 manual pages converted from the LLVM command
# guides.
#
# Inputs:
#   LLVM_SRC          the LLVM source tree
#   LLVM_MAN_RST      command guides relative to LLVM_SRC; D/NAME.rst
#                     becomes NAME.1
#   LLVM_MAN_PAGES    manual pages relative to LLVM_SRC, installed as is
#   LLVM_MAN_LINKS    ALIAS.1:PAGE.1 pairs, installed as symbolic links
#   LLVM_MAN_VERSION  the LLVM release, for the page footer
#   LLVM_MAN_DATE     the page date: the commit date of the release, never
#                     the time of the build
#   LLVM_MAN_DEPS     files that set these inputs
#   MANDIR            manual page directory below DESTDIR
#

.if !defined(_LLVM_MAN_MK_)
_LLVM_MAN_MK_=	1

.for v in LLVM_SRC LLVM_MAN_RST LLVM_MAN_VERSION LLVM_MAN_DATE MANDIR
.if empty(${v})
.error ${v} is not set
.endif
.endfor

_LM_CONV=	${.PARSEDIR:tA}/rst2man.sh
_LM_GENDIR=	${.OBJDIR:tA}/man/man1
_LM_DESTDIR=	${DESTDIR}${MANDIR}/man1
_LM_DEPS=	${_LM_CONV} ${.PARSEDIR:tA}/llvm.man.mk ${LLVM_MAN_DEPS:U}

.for r in ${LLVM_MAN_RST}
.if !exists(${LLVM_SRC}/${r})
.error ${LLVM_SRC}/${r}: no such command guide
.endif
LLVM_MAN_GEN+=	${_LM_GENDIR}/${r:T:R}.1
${_LM_GENDIR}/${r:T:R}.1: ${LLVM_SRC}/${r} ${_LM_DEPS}
	@mkdir -p ${.TARGET:H}
	${HOST_SH} ${_LM_CONV} -a awk -r ${LLVM_SRC} \
	    -v ${LLVM_MAN_VERSION:Q} -d ${LLVM_MAN_DATE:Q} \
	    -o ${.TARGET} ${LLVM_SRC}/${r}
.endfor

.for p in ${LLVM_MAN_GEN} ${LLVM_MAN_PAGES:U:@p@${LLVM_SRC}/${p}@}
.if !exists(${p}) && empty(LLVM_MAN_GEN:M${p})
.error ${p}: no such manual page
.endif
_LM_INST+=	${_LM_DESTDIR}/${p:T}
${_LM_DESTDIR}/${p:T}: ${p}
	@mkdir -p ${.TARGET:H}
	cp ${p} ${.TARGET}.tmp && chmod 444 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}
.endfor

.for l in ${LLVM_MAN_LINKS:U}
.if empty(_LM_INST:M${_LM_DESTDIR}/${l:C/:.*//})
_LM_TO:=	${l:C/.*://}
.if empty(_LM_INST:M${_LM_DESTDIR}/${_LM_TO})
.error ${l}: ${_LM_TO} is not a page of this distribution
.endif
_LM_INST+=	${_LM_DESTDIR}/${l:C/:.*//}
${_LM_DESTDIR}/${l:C/:.*//}: ${_LM_DESTDIR}/${_LM_TO}
	rm -f ${.TARGET} && ln -s ${l:C/.*://} ${.TARGET}
.else
.error ${l}: ${l:C/:.*//} has a page of its own
.endif
.endfor

llvm-man: ${LLVM_MAN_GEN}
llvm-install-man: ${_LM_INST}

.PHONY: llvm-man llvm-install-man

.endif	# !defined(_LLVM_MAN_MK_)
