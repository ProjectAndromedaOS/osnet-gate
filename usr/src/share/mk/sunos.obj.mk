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
# sunos.obj.mk: the object directory of a build description.
#
# The reference is NetBSD share/mk/bsd.obj.mk.  make(1) itself selects
# .OBJDIR when it starts, from its command line (build.sh passes the
# configured values there) or its environment:
#   MAKEOBJDIRPREFIX  .OBJDIR is ${MAKEOBJDIRPREFIX}${.CURDIR}
#                     (build.sh -M)
#   MAKEOBJDIR        .OBJDIR is the value of MAKEOBJDIR, an expression
#                     of .CURDIR (build.sh -O sets
#                     ${.CURDIR:S,^GATE_ROOT,OBJ,}) or a directory
# MAKEOBJDIRPREFIX takes precedence; make changes to the directory only
# when it exists.  This file computes the same directory from the
# configuration (sunos.own.mk, mk.conf) and refuses a make whose .OBJDIR is
# another existing directory, so that the configuration and the directory
# make uses cannot diverge.  It adds:
#   obj            creates that directory (mkdir -p) and, when it creates
#                  it, the marker file .objdir in it; MAKEOBJDIRPREFIX
#                  itself must exist, as in NetBSD.  build.sh runs it
#                  before a build.
#   cleandir       removes the object directory, only when it holds the
#                  marker .objdir (it was created by obj) and contains
#                  none of TOOLDIR, DESTDIR, PKGARCHIVE and CCACHE_DIR.
#                  A directory created otherwise is never removed.
#   print-objdir   prints the configured object directory
# and refuses every other target, as an error, when the directory does
# not exist yet.  Generated files never go into the source tree: an
# object directory inside the gate is refused.
#

.if !defined(_SUNOS_OBJ_MK_)
_SUNOS_OBJ_MK_=	1

.include <sunos.own.mk>

__curdir:=	${.CURDIR}
.if !empty(MAKEOBJDIRPREFIX)
__objdir:=	${MAKEOBJDIRPREFIX}${__curdir}
.else
__objdir:=	${MAKEOBJDIR}
.endif

.if empty(__objdir:M/*)
.error object directory ${__objdir} is not an absolute path
.elif ${__objdir:tA} == ${GATE_ROOT} || \
    !empty(__objdir:tA:M${GATE_ROOT}/*)
.error object directory ${__objdir} is inside the gate ${GATE_ROOT}
.endif

obj: .PHONY
.if !empty(MAKEOBJDIRPREFIX)
	@if [ ! -d ${MAKEOBJDIRPREFIX} ]; then \
		echo "MAKEOBJDIRPREFIX ${MAKEOBJDIRPREFIX} does not exist," \
		    "bailing..." >&2; \
		exit 1; \
	fi
.endif
.if ${.CURDIR} == ${.OBJDIR}
	@mkdir -p ${__objdir} && : > ${__objdir}/.objdir && \
	    echo " objdir  ${__objdir}"
.endif

cleandir: .PHONY
	@d=${__objdir:tA}; \
	if [ ! -f "$$d/.objdir" ]; then \
		echo "cleandir: $$d was not created by the obj target" \
		    "(no .objdir marker): nothing is removed" >&2; \
		exit 1; \
	fi; \
	for p in ${TOOLDIR:tA} ${DESTDIR:tA} ${PKGARCHIVE:tA} \
	    ${CCACHE_DIR:tA}; do \
		case $$p/ in \
		"$$d"/*) echo "cleandir: $$p is inside $$d:" \
		    "nothing is removed" >&2; exit 1;; \
		esac; \
	done; \
	echo "cleandir: removing $$d"; \
	cd / && rm -rf "$$d"

print-objdir: .PHONY
	@echo ${__objdir}

.if !make(obj) && !make(print-objdir)
.if ${.OBJDIR} == ${.CURDIR}
.error object directory ${__objdir} does not exist (or is not writable):\
    run "${TOOL_MAKE} obj" in ${.CURDIR} first (build.sh does)
.elif ${.OBJDIR:tA} != ${__objdir:tA}
.error make runs in the object directory ${.OBJDIR}, but the\
    configuration selects ${__objdir}: pass MAKEOBJDIRPREFIX or\
    MAKEOBJDIR on the make command line (build.sh does)
.endif
.endif

.endif	# !defined(_SUNOS_OBJ_MK_)
