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
# llvm.man.mk: the section 1 manual pages of the LLVM distribution,
# converted from the reStructuredText command guides of the imported LLVM
# tree into the object directory, and installed into DESTDIR.
#
# Included by usr/src/cmd/llvm/Makefile, after <sunos.obj.mk>.  Inputs:
#   LLVM_SRC          the LLVM source tree, usr/src/contrib/llvm
#   LLVM_MAN_RST      the command guides, relative to LLVM_SRC; each
#                     D/NAME.rst becomes the page NAME.1
#   LLVM_MAN_PAGES    maintained manual pages of the tree, relative to
#                     LLVM_SRC, installed as they are (lld/docs/ld.lld.1,
#                     which LLD maintains in mdoc(7))
#   LLVM_MAN_LINKS    ALIAS.1:PAGE.1 pairs: ALIAS.1, a symbolic link to
#                     PAGE.1, for each distributed command that PAGE.1
#                     documents and that has no page of its own
#   LLVM_MAN_VERSION  the LLVM release, for the page footer
#   LLVM_MAN_DATE     the page date: the commit date of the imported
#                     release, never the time of the build
#   LLVM_MAN_DEPS     the files that set these inputs (the Makefile)
#   MANDIR            the manual page directory below DESTDIR
#                     (/usr/sdk/share/man for the SDK distribution)
# Outputs:
#   ${.OBJDIR}/man/man1/NAME.1   for each guide (the object directory only:
#                     nothing is written below LLVM_SRC)
#   targets llvm-man (the converted pages) and llvm-install-man
#   (${DESTDIR}${MANDIR}/man1: the pages, mode 0444, and the links).
#   Neither needs the target toolchain.
#
# The converter is rst2man.sh of this directory, POSIX sh, sed and
# awk(1).  A page is converted again when its guide, the
# converter, this file or LLVM_MAN_DEPS changes, and not otherwise; it is
# written to a temporary name and renamed, so an interrupted conversion
# leaves no page that looks up to date.  A construct that the converter
# does not support stops the build with the guide's name and line.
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
