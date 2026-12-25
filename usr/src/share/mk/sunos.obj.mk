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
# sunos.obj.mk: object directory of a build description.
#
# The object directory of GATE_ROOT/X is X below the configured
# MAKEOBJDIR.  make(1) selects .OBJDIR at startup from MAKEOBJDIR on its
# command line, an expression of .CURDIR or a directory, and changes to it
# only if it exists; build.sh passes ${.CURDIR:S,^GATE_ROOT,OBJ,}, OBJ
# being the configured MAKEOBJDIR.  This file computes the object
# directory and refuses a make that runs in another directory, so that the
# two cannot diverge.  Object directories inside the gate are refused.
#
# Targets:
#   obj           creates the object directory and its marker, .objdir.
#   cleandir      removes the object directory if it holds .objdir and
#                 contains none of TOOLDIR, DESTDIR, PKGARCHIVE and
#                 CCACHE_DIR.
#   print-objdir  prints the object directory.
# Any other target fails while the object directory does not exist.
#

.if !defined(_SUNOS_OBJ_MK_)
_SUNOS_OBJ_MK_=	1

.include <sunos.own.mk>

.if !empty(.MAKEOVERRIDES:MMAKEOBJDIR)
__objdir:=	${MAKEOBJDIR}
.else
__objdir:=	${.CURDIR:tA:S,^${GATE_ROOT},${_GATE_OBJDIR_},}
.endif

.if empty(__objdir:M/*)
.error object directory ${__objdir} is not an absolute path
.elif ${__objdir:tA} == ${GATE_ROOT} || \
    !empty(__objdir:tA:M${GATE_ROOT}/*)
.error object directory ${__objdir} is inside the gate ${GATE_ROOT}
.endif

obj: .PHONY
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
    configuration selects ${__objdir}: pass MAKEOBJDIR on the make\
    command line (build.sh does)
.endif
.endif

.endif	# !defined(_SUNOS_OBJ_MK_)
