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

.include <sunos.obj.mk>

BMAKE_SRC=	${_SRC_TOP_}/contrib/bmake
_BMAKE_SRCS=	arch buf compat cond dir for hash job lst main make \
		make_malloc metachar parse str suff targ trace var util

BMAKE_SYSPATH=	/usr/sdk/share/mk

PROG=		make
SRCS=		${_BMAKE_SRCS:@s@${BMAKE_SRC}/${s}.c@}
BINDIR=		/usr/sdk/bin
MANDIR=		/usr/sdk/share/man
CPPFLAGS=	-DTARGET_MACHINE=\"${MACHINE}\" \
		-DTARGET_MACHINE_ARCH=\"${MACHINE_ARCH}\" \
		-DMAKE_MACHINE=\"${MACHINE}\" \
		-DMAKE_MACHINE_ARCH=\"${MACHINE_ARCH}\" \
		-DHAVE_SETENV -DHAVE_SETPGID -DHAVE_SETRLIMIT \
		-DHAVE_STRERROR -DHAVE_VSNPRINTF \
		-DDEFSHELL_CUSTOM=\"/bin/sh\" \
		-D_PATH_DEFSYSPATH=\"${BMAKE_SYSPATH}\"
MAN=		${.OBJDIR:tA}/man/man1/make.1
MANDEPS:=	${BMAKE_SRC}/make.1 ${.PARSEDIR:tA}/Makefile

${.OBJDIR:tA}/man/man1/make.1:
	@mkdir -p ${.TARGET:H}
	sed -e 's,/usr/share/mk,${BMAKE_SYSPATH},g' \
	    ${BMAKE_SRC}/make.1 > ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}

.include <sunos.prog.mk>

${DESTDIR}${BINDIR}/bmake: ${DESTDIR}${BINDIR}/${PROG}
	rm -f ${.TARGET} && ln -s ${PROG} ${.TARGET}
${DESTDIR}${MANDIR}/man1/bmake.1: ${DESTDIR}${MANDIR}/man1/make.1
	rm -f ${.TARGET} && ln -s make.1 ${.TARGET}
install: ${DESTDIR}${BINDIR}/bmake
install-man: ${DESTDIR}${MANDIR}/man1/bmake.1
