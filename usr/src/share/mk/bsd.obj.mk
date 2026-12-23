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
# bsd.obj.mk: the object directory of a build description.
#
# The reference is NetBSD share/mk/bsd.obj.mk.  make(1) itself selects
# .OBJDIR when it starts, from the environment or the command line:
#   MAKEOBJDIRPREFIX  .OBJDIR is ${MAKEOBJDIRPREFIX}${.CURDIR}
#                     (build.sh -M)
#   MAKEOBJDIR        .OBJDIR is the value of MAKEOBJDIR, which may be an
#                     expression of .CURDIR (build.sh -O sets
#                     ${.CURDIR:C,^TOP,OBJ,}) or a directory
# MAKEOBJDIRPREFIX takes precedence; make changes to the directory only
# when it exists.  This file adds:
#   obj            creates that directory (mkdir -p); MAKEOBJDIRPREFIX
#                  itself must exist, as in NetBSD.  build.sh runs it
#                  before the build.
#   print-objdir   prints ${.OBJDIR}
# and refuses every other target, as an error, when no object directory
# is in use: when neither variable is set (NetBSD would then fall back to
# obj/ or /usr/obj, or build in the source directory) or when the
# directory does not exist yet.  Generated files never go into the
# source tree, and an object directory inside the source tree is refused.
#

.if !defined(_BSD_OBJ_MK_)
_BSD_OBJ_MK_=	1

.include <bsd.own.mk>

__curdir:=	${.CURDIR}
.if !empty(MAKEOBJDIRPREFIX:U)
__objdir:=	${MAKEOBJDIRPREFIX}${__curdir}
.elif !empty(MAKEOBJDIR:U)
__objdir:=	${MAKEOBJDIR}
.endif

.if !defined(__objdir)
.error no object directory: set MAKEOBJDIRPREFIX or MAKEOBJDIR\
    (build.sh -M or -O)
.elif empty(__objdir:M/*)
.error object directory ${__objdir} is not an absolute path
.elif !empty(__objdir:tA:M${_SRC_TOP_}/*) || ${__objdir:tA} == ${_SRC_TOP_}
.error object directory ${__objdir} is inside the source tree ${_SRC_TOP_}
.endif

obj: .PHONY
.if !empty(MAKEOBJDIRPREFIX:U)
	@if [ ! -d ${MAKEOBJDIRPREFIX} ]; then \
		echo "MAKEOBJDIRPREFIX ${MAKEOBJDIRPREFIX} does not exist," \
		    "bailing..." >&2; \
		exit 1; \
	fi
.endif
.if ${.CURDIR} == ${.OBJDIR}
	@mkdir -p ${__objdir} && echo " objdir  ${__objdir}"
.endif

print-objdir: .PHONY
	@echo ${.OBJDIR}

.if ${.OBJDIR} == ${.CURDIR} && !make(obj) && !make(print-objdir)
.error object directory ${__objdir} does not exist (or is not writable):\
    run "${TOOL_MAKE} obj" in ${.CURDIR} first
.endif

.endif	# !defined(_BSD_OBJ_MK_)
