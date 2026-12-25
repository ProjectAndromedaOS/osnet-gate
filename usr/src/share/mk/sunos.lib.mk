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
# sunos.lib.mk: target library, built as a shared library for the
# operating system and as a static archive for the SDK, and its headers.
#
# Included by the Makefile of a target component after <sunos.obj.mk>.
#
# Variables:
#   LIB          library name: lib${LIB}.so.${SHLIB_MAJOR}, lib${LIB}.a
#   SHLIB_MAJOR  major version, part of the file name and the SONAME
#   SRCS         absolute paths of the .c, .cpp and .S sources, with
#                distinct file names; .S sources use CFLAGS
#   CPPFLAGS     preprocessor flags (optional)
#   CFLAGS       C and assembler flags, including the C dialect (optional)
#   CXXFLAGS     C++ flags, including the C++ dialect (optional)
#   DPSRCS       generated prerequisites of every object, such as
#                configuration headers (optional)
#   LDADD        libraries of the shared library and their search
#                directories (optional)
#   LIBDIR       shared library directory below DESTDIR, such as
#                /usr/lib/amd64
#   SDKLIBDIR    archive directory below DESTDIR, such as
#                /usr/sdk/lib/amd64
#   INCS         headers relative to INCSRC, installed below INCSDIR with
#                the same relative paths (optional)
#   INCSRC       directory of INCS
#   INCSDIR      header directory below DESTDIR
#   GENINCS      generated headers: absolute paths in the object
#                directory, installed by name into INCSDIR (optional)
#
# Targets:
#   all (default)     the shared library, the archive and the generated
#                     headers
#   install           all, then installs the shared library (mode 0755),
#                     the archive and the headers (mode 0444) into DESTDIR
#   includes          the generated headers only
#   install-includes  installs the headers only
#   clean             removes the objects, dependency files and libraries
#
# One set of position-independent objects makes both libraries.  The
# shared library is linked by ${TARGET_CC} with -nodefaultlibs and
# -z defs: the startup objects come from the driver, the libraries only
# from LDADD, and every symbol must resolve.  No unversioned lib${LIB}.so
# link is installed: the SDK provides the archive, and system components
# name the shared library by its file name.  lib.rec in the object
# directory records the toolchain and flags and is rewritten only when
# they change; every object and library depends on it.  The modes are
# those of the IPS manifests; the packages set the ownership.
#

.if !defined(_SUNOS_LIB_MK_)
_SUNOS_LIB_MK_=	1

.include <sunos.target.mk>

.MAIN: all

.for v in LIB SHLIB_MAJOR SRCS LIBDIR SDKLIBDIR
.if empty(${v})
.error ${v} is not set
.endif
.endfor
.if !empty(INCS) || !empty(GENINCS)
.if empty(INCSDIR)
.error INCSDIR is not set
.endif
.endif
.if !empty(INCS) && empty(INCSRC)
.error INCSRC is not set
.endif
.if ${SRCS:T:[#]} != ${SRCS:T:O:u:[#]}
.error SRCS has two sources with the same file name
.endif
.for s in ${SRCS}
.if ${s:M/*} == "" || !exists(${s})
.error ${s}: no such source (SRCS takes absolute paths)
.elif ${s:E} != "c" && ${s:E} != "cpp" && ${s:E} != "S"
.error ${s}: not a .c, .cpp or .S source
.endif
.endfor

_L_OBJDIR:=	${.OBJDIR:tA}
_L_SONAME=	lib${LIB}.so.${SHLIB_MAJOR}
_L_SHLIB=	${_L_OBJDIR}/${_L_SONAME}
_L_ARLIB=	${_L_OBJDIR}/lib${LIB}.a
_L_OBJS=	${SRCS:T:R:@s@${_L_OBJDIR}/${s}.o@}
_L_REC=		${_L_OBJDIR}/lib.rec
_L_FLAGS=	${TARGET_FLAGS} ${TARGET_OPTFLAGS} ${TARGET_DBGFLAGS} -fPIC \
		${CPPFLAGS:U}

_L_RECORD=	cc=${TARGET_CC} cxx=${TARGET_CXX} ar=${TARGET_AR} \
		flags=${_L_FLAGS} cflags=${CFLAGS:U} cxxflags=${CXXFLAGS:U} \
		ldadd=${LDADD:U}
_L_RECORD_OLD!=	cat ${_L_REC} 2>/dev/null || true
.if ${_L_RECORD:hash} != ${_L_RECORD_OLD:hash}
${_L_REC}: _LIB_CHANGED
.endif
_LIB_CHANGED: .PHONY
${_L_REC}:
	@printf '%s\n' ${_L_RECORD:Q} > ${.TARGET}.tmp
	@mv ${.TARGET}.tmp ${.TARGET}

.for s in ${SRCS}
.if ${s:E} == "cpp"
_L_CC.${s:T:R}=	${TARGET_CXX} ${_L_FLAGS} ${CXXFLAGS:U}
.else
_L_CC.${s:T:R}=	${TARGET_CC} ${_L_FLAGS} ${CFLAGS:U}
.endif
${_L_OBJDIR}/${s:T:R}.o: target-check ${s} ${_L_REC} ${DPSRCS:U}
	${_L_CC.${s:T:R}} -MD -MP -MF ${.TARGET}.d -MT ${.TARGET} \
	    -c ${s} -o ${.TARGET}
.dinclude "${_L_OBJDIR}/${s:T:R}.o.d"
.endfor

${_L_ARLIB}: target-check ${_L_OBJS} ${_L_REC}
	rm -f ${.TARGET}.tmp
	${TARGET_AR} rcs ${.TARGET}.tmp ${_L_OBJS}
	mv -f ${.TARGET}.tmp ${.TARGET}

${_L_SHLIB}: target-check ${_L_OBJS} ${_L_REC}
	${TARGET_CC} ${TARGET_FLAGS} -shared -nodefaultlibs \
	    -Wl,-soname,${_L_SONAME} -Wl,-z,defs -o ${.TARGET}.tmp \
	    ${_L_OBJS} ${LDADD:U}
	mv -f ${.TARGET}.tmp ${.TARGET}

${DESTDIR}${LIBDIR}/${_L_SONAME}: ${_L_SHLIB}
	@mkdir -p ${.TARGET:H}
	cp ${_L_SHLIB} ${.TARGET}.tmp && chmod 755 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}
${DESTDIR}${SDKLIBDIR}/lib${LIB}.a: ${_L_ARLIB}
	@mkdir -p ${.TARGET:H}
	cp ${_L_ARLIB} ${.TARGET}.tmp && chmod 444 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}

# Headers.
.for h in ${INCS:U}
_L_INCINST+=	${DESTDIR}${INCSDIR}/${h}
${DESTDIR}${INCSDIR}/${h}: ${INCSRC}/${h}
	@mkdir -p ${.TARGET:H}
	cp ${INCSRC}/${h} ${.TARGET}.tmp && chmod 444 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}
.endfor
.for h in ${GENINCS:U}
_L_INCINST+=	${DESTDIR}${INCSDIR}/${h:T}
${DESTDIR}${INCSDIR}/${h:T}: ${h}
	@mkdir -p ${.TARGET:H}
	cp ${h} ${.TARGET}.tmp && chmod 444 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}
.endfor

all: target-check ${_L_SHLIB} ${_L_ARLIB} includes
includes: ${GENINCS:U}
install: all ${DESTDIR}${LIBDIR}/${_L_SONAME} \
	    ${DESTDIR}${SDKLIBDIR}/lib${LIB}.a install-includes
install-includes: includes ${_L_INCINST:U}
clean:
	rm -f ${_L_OBJS} ${_L_OBJS:=.d} ${_L_SHLIB} ${_L_SHLIB}.tmp \
	    ${_L_ARLIB} ${_L_ARLIB}.tmp ${GENINCS:U}

.PHONY: all includes install install-includes clean

.endif	# !defined(_SUNOS_LIB_MK_)
