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
# sunos.prog.mk: target C program and its manual pages.
#
# Included by the Makefile of a target component after <sunos.obj.mk>.
#
# Variables:
#   PROG      program name
#   SRCS      absolute paths of the C sources, with distinct file names
#   CPPFLAGS  preprocessor flags (optional)
#   LDADD     libraries (optional)
#   BINDIR    installation directory below DESTDIR, such as /usr/bin
#   MAN       manual pages named NAME.SECTION: absolute paths of
#             maintained pages or of pages generated in the object
#             directory, installed as ${MANDIR}/manSECTION/NAME
#   MANDIR    manual page directory below DESTDIR (optional; default
#             /usr/share/man, /usr/sdk/share/man for an SDK component)
#   MANDEPS   prerequisites of the generated manual pages (optional)
#
# Targets:
#   all (default)  the program and the generated manual pages
#   install        all, then installs the program (mode 0555) and the
#                  manual pages (mode 0444) into DESTDIR
#   man            the generated manual pages only; needs no target
#                  toolchain
#   install-man    installs the manual pages only
#   clean          removes the objects, dependency files and program
#
# Sources are compiled with ${TARGET_CC}, TARGET_FLAGS, TARGET_OPTFLAGS,
# TARGET_DBGFLAGS, -std=gnu99 and CPPFLAGS.  prog.rec in the object
# directory records these values and is rewritten only when they change;
# every object depends on it.  The modes are those of the IPS manifests;
# the packages set the ownership.
#

.if !defined(_SUNOS_PROG_MK_)
_SUNOS_PROG_MK_=	1

.include <sunos.target.mk>

.MAIN: all

.for v in PROG SRCS BINDIR
.if empty(${v})
.error ${v} is not set
.endif
.endfor
.if !defined(MANDIR)
MANDIR=		/usr/share/man
.endif
.if ${SRCS:T:[#]} != ${SRCS:T:O:u:[#]}
.error SRCS has two sources with the same file name
.endif
.for s in ${SRCS}
.if ${s:M/*} == "" || !exists(${s})
.error ${s}: no such source (SRCS takes absolute paths)
.endif
.endfor

_P_OBJDIR:=	${.OBJDIR:tA}
_P_PROG=	${_P_OBJDIR}/${PROG}
_P_OBJS=	${SRCS:T:R:@s@${_P_OBJDIR}/${s}.o@}
_P_REC=		${_P_OBJDIR}/prog.rec
_P_CFLAGS=	${TARGET_FLAGS} ${TARGET_OPTFLAGS} ${TARGET_DBGFLAGS} \
		-std=gnu99 ${CPPFLAGS:U}

_P_RECORD=	cc=${TARGET_CC} cflags=${_P_CFLAGS} ldadd=${LDADD:U}
_P_RECORD_OLD!=	cat ${_P_REC} 2>/dev/null || true
.if ${_P_RECORD:hash} != ${_P_RECORD_OLD:hash}
${_P_REC}: _PROG_CHANGED
.endif
_PROG_CHANGED: .PHONY
${_P_REC}:
	@printf '%s\n' ${_P_RECORD:Q} > ${.TARGET}.tmp
	@mv ${.TARGET}.tmp ${.TARGET}

.for s in ${SRCS}
${_P_OBJDIR}/${s:T:R}.o: target-check ${s} ${_P_REC}
	${TARGET_CC} ${_P_CFLAGS} -MD -MP -MF ${.TARGET}.d -MT ${.TARGET} \
	    -c ${s} -o ${.TARGET}
.dinclude "${_P_OBJDIR}/${s:T:R}.o.d"
.endfor

${_P_PROG}: target-check ${_P_OBJS}
	${TARGET_CC} ${TARGET_FLAGS} -o ${.TARGET}.tmp ${_P_OBJS} ${LDADD:U}
	mv -f ${.TARGET}.tmp ${.TARGET}

${DESTDIR}${BINDIR}/${PROG}: ${_P_PROG}
	@mkdir -p ${.TARGET:H}
	cp ${_P_PROG} ${.TARGET}.tmp && chmod 555 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}

# Manual pages.
.for m in ${MAN:U}
_P_MANINST+=	${DESTDIR}${MANDIR}/man${m:E}/${m:T}
.if ${m:M${_P_OBJDIR}/*} != ""
_P_MANGEN+=	${m}
${m}: ${MANDEPS:U}
.endif
${DESTDIR}${MANDIR}/man${m:E}/${m:T}: ${m}
	@mkdir -p ${.TARGET:H}
	cp ${m} ${.TARGET}.tmp && chmod 444 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}
.endfor

all: target-check ${_P_PROG} man
man: ${_P_MANGEN:U}
install: all ${DESTDIR}${BINDIR}/${PROG} install-man
install-man: ${_P_MANINST:U}
clean:
	rm -f ${_P_OBJS} ${_P_OBJS:=.d} ${_P_PROG} ${_P_PROG}.tmp

.PHONY: all man install install-man clean

.endif	# !defined(_SUNOS_PROG_MK_)
