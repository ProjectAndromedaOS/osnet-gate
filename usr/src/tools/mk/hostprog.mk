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
# hostprog.mk: a host tool written in C whose sources belong to another
# part of the gate (usr/src/cmd, usr/src/common), built with the host
# toolchain (sunos.host.mk) and installed into ${TOOLDIR}/bin.  The
# sources are compiled where they are; nothing is copied into
# usr/src/tools and nothing is written below the source tree.
#
# Included by the Makefile of a host tool directory, after
# <sunos.obj.mk>, which provides obj, cleandir and print-objdir.
# Inputs:
#   HOSTPROG           the program name, also its name in ${TOOLDIR}/bin
#   HOSTPROG_SRCS      the absolute paths of its C sources (distinct file
#                      names)
#   HOSTPROG_CPPFLAGS  its preprocessor flags (optional)
# The C dialect is that of usr/src/cmd, -std=gnu99.  The compiler and its
# flags come from sunos.host.mk: HOST_LAUNCHER (ccache with MKCCACHE=yes)
# HOST_CC HOST_CPPFLAGS HOST_CFLAGS HOST_LDFLAGS HOST_LIBS.
#
# Targets:
#   all (default)  ${.OBJDIR}/${HOSTPROG}
#   install        ${TOOLDIR}/bin/${HOSTPROG}, copied from the object
#                  directory, which keeps its files
#   clean          removes the objects, dependency files and the program
#                  from the object directory (the record stays); never
#                  touches TOOLDIR
#
# Incremental build: every object depends on its source, on the headers
# the compiler lists (-MD -MP, read with .dinclude) and on the record
# ${.OBJDIR}/hostprog.rec of the compiler, the flags and the build host,
# which is rewritten only when its content changes.  The program is
# linked to a temporary name and renamed; the installed copy is replaced
# by a rename, only when the program is newer.
#

.if !defined(_HOSTPROG_MK_)
_HOSTPROG_MK_=	1

.MAIN: all

# A make whose system directory is not usr/src/share/mk reads other
# shared makefiles, and the checks of sunos.own.mk do not run.
.if ${_SRC_TOP_:U} != ${.PARSEDIR:tA:H:H}
.error the shared makefiles were not read from\
    ${.PARSEDIR:tA:H:H}/share/mk: run TOOLDIR/bin/nbmake\
    (usr/src/tools/bmake)
.endif
.for v in HOSTPROG HOSTPROG_SRCS
.if empty(${v})
.error ${v} is not set
.endif
.endfor
.if ${HOSTPROG_SRCS:T:[#]} != ${HOSTPROG_SRCS:T:O:u:[#]}
.error HOSTPROG_SRCS has two sources with the same file name
.endif
.for s in ${HOSTPROG_SRCS}
.if ${s:M/*} == "" || !exists(${s})
.error ${s}: no such source (HOSTPROG_SRCS takes absolute paths)
.endif
.endfor

_HP_OBJDIR:=	${.OBJDIR:tA}
_HP_PROG=	${_HP_OBJDIR}/${HOSTPROG}
_HP_OBJS=	${HOSTPROG_SRCS:T:R:@s@${_HP_OBJDIR}/${s}.o@}
_HP_REC=	${_HP_OBJDIR}/hostprog.rec
_HP_CFLAGS=	-std=gnu99 ${HOST_CPPFLAGS} ${HOSTPROG_CPPFLAGS:U} \
		${HOST_CFLAGS}

# The record: the compilation and the link of this program.
_HP_RECORD=	host=${HOST_OSTYPE} cc=${HOST_CC} cflags=${_HP_CFLAGS} \
		ldflags=${HOST_LDFLAGS} libs=${HOST_LIBS}
_HP_RECORD_OLD!=	cat ${_HP_REC} 2>/dev/null || true
.if ${_HP_RECORD:hash} != ${_HP_RECORD_OLD:hash}
${_HP_REC}: _HOSTPROG_CHANGED
.endif
_HOSTPROG_CHANGED: .PHONY
${_HP_REC}:
	@printf '%s\n' ${_HP_RECORD:Q} > ${.TARGET}.tmp
	@mv ${.TARGET}.tmp ${.TARGET}

.for s in ${HOSTPROG_SRCS}
${_HP_OBJDIR}/${s:T:R}.o: ${s} ${_HP_REC}
	${HOST_LAUNCHER} ${HOST_CC} ${_HP_CFLAGS} -MD -MP -MF ${.TARGET}.d \
	    -MT ${.TARGET} -c ${s} -o ${.TARGET}
.dinclude "${_HP_OBJDIR}/${s:T:R}.o.d"
.endfor

${_HP_PROG}: ${_HP_OBJS}
	${HOST_CC} ${HOST_LDFLAGS} -o ${.TARGET}.tmp ${_HP_OBJS} ${HOST_LIBS}
	mv -f ${.TARGET}.tmp ${.TARGET}

${TOOLDIR}/bin/${HOSTPROG}: ${_HP_PROG}
	@mkdir -p ${.TARGET:H}
	cp ${_HP_PROG} ${.TARGET}.tmp && chmod 755 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}

all: ${_HP_PROG}
install: ${TOOLDIR}/bin/${HOSTPROG}
clean:
	rm -f ${_HP_OBJS} ${_HP_OBJS:=.d} ${_HP_PROG} ${_HP_PROG}.tmp

.PHONY: all install clean

.endif	# !defined(_HOSTPROG_MK_)
