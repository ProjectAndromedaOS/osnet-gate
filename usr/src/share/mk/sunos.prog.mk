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
# sunos.prog.mk: a target program written in C, and its manual pages,
# installed into DESTDIR (the reference is NetBSD share/mk/bsd.prog.mk,
# whose variable names it keeps).
#
# Included by the Makefile of a target component, after <sunos.obj.mk>.
# Inputs:
#   PROG      the program name
#   SRCS      the absolute paths of its C sources (distinct file names),
#             compiled where they are
#   CPPFLAGS  its preprocessor flags (optional)
#   LDADD     libraries (optional)
#   BINDIR    its directory below DESTDIR, such as /usr/bin
#   MAN       manual pages: absolute paths of maintained pages or of pages
#             generated in the object directory, each named NAME.SECTION
#             and installed as /usr/share/man/manSECTION/NAME
#   MANDEPS   the files the generated pages depend on (optional)
# Modes: 0555 for the program, 0444 for manual pages (the modes of the
# IPS manifests); ownership is set by the packages.
#
# Targets:
#   all (default)  target-check, then ${.OBJDIR}/${PROG} and the
#                  generated manual pages
#   install        all, then ${DESTDIR}${BINDIR}/${PROG} and the manual
#                  pages, copied from the object directory (which keeps
#                  its files) and the source tree
#   man            the generated manual pages only (no target toolchain)
#   install-man    the manual pages only, into DESTDIR
#   clean          removes the objects, dependency files and the program
#
# Compilation: ${TARGET_CC} (sunos.target.mk) with TARGET_FLAGS,
# TARGET_OPTFLAGS, TARGET_DBGFLAGS, the C dialect of usr/src/cmd
# (-std=gnu99) and CPPFLAGS; the record
# ${.OBJDIR}/prog.rec of these values, rewritten only when they change, is
# a prerequisite of every object, and -MD -MP lists the headers.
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
_P_MANINST+=	${DESTDIR}/usr/share/man/man${m:E}/${m:T}
.if ${m:M${_P_OBJDIR}/*} != ""
_P_MANGEN+=	${m}
${m}: ${MANDEPS:U}
.endif
${DESTDIR}/usr/share/man/man${m:E}/${m:T}: ${m}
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
