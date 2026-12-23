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
# bsd.own.mk: global build policy and user configuration.
#
# Every BSD make build description includes this file first, directly or
# through bsd.obj.mk.  The reference is NetBSD share/mk/bsd.own.mk; the
# variables below keep their NetBSD names and meaning.  Only what the
# Andromeda host builds use is defined: no other NetBSD policy is
# imported.
#
# User configuration:
#   MAKECONF      the user configuration file (mk.conf), read before
#                 anything else is defined, so that it can set every
#                 variable that is assigned below with ?=.  Default
#                 /etc/mk.conf (NetBSD); build.sh sets MAKECONF to
#                 ${TOP}/mk.conf when that file exists and MAKECONF is not
#                 already in the environment.  The default file is
#                 optional; a MAKECONF given in the environment or on the
#                 command line must name an existing file (NetBSD ignores
#                 a missing one silently).  usr/src/share/mk/mk.conf.example
#                 documents every variable it may set.
#
# Defined here:
#   _SRC_TOP_     the top of the source tree (usr/src): two directories
#                 above this file, which nbmake reads from its compiled-in
#                 system directory usr/src/share/mk (NetBSD searches
#                 upwards for build.sh instead; the result is the same
#                 directory).
#   TOOLDIR       the host tool directory (NetBSD build.sh -T).  Required
#                 and absolute; it must lie outside the source tree.
#                 NetBSD defaults it to ${_SRC_TOP_OBJ_}/tooldir.HOST_OSTYPE;
#                 here it has no default, so that host tools are never
#                 installed into a directory nobody named.
#   _TOOL_PREFIX  prefix of the host tools installed into ${TOOLDIR}/bin
#                 (NetBSD: nb, as in ${TOOLDIR}/bin/nbmake).
#   TOOL_MAKE     ${TOOLDIR}/bin/${_TOOL_PREFIX}make, the BSD make that
#                 runs every build after the bootstrap
#                 (usr/src/tools/bmake installs it).  A description that
#                 includes this file is refused when TOOL_MAKE is missing
#                 or when another make runs it.
#
# bsd.host.mk (the host toolchain) is included from here, as in NetBSD.
#

.if !defined(_BSD_OWN_MK_)
_BSD_OWN_MK_=	1

.if defined(MAKECONF) && !exists(${MAKECONF})
.error MAKECONF=${MAKECONF}: no such file
.endif
MAKECONF?=	/etc/mk.conf
.-include "${MAKECONF}"

_SRC_TOP_:=	${.PARSEDIR:tA:H:H}

.include <bsd.host.mk>

.if empty(TOOLDIR:U)
.error TOOLDIR is not set: name the host tool directory\
    (build.sh -T TOOLDIR, or TOOLDIR=/absolute/path)
.elif empty(TOOLDIR:M/*)
.error TOOLDIR=${TOOLDIR} is not an absolute path
.elif !empty(TOOLDIR:tA:M${_SRC_TOP_}/*) || ${TOOLDIR:tA} == ${_SRC_TOP_}
.error TOOLDIR=${TOOLDIR} is inside the source tree ${_SRC_TOP_}
.endif

_TOOL_PREFIX?=	nb
TOOL_MAKE=	${TOOLDIR}/bin/${_TOOL_PREFIX}make

# .MAKE is the make's argv[0].  A name without a directory was found
# through PATH and is located the same way; a relative path is relative
# to the directory make was started in (.CURDIR: make has already moved
# to the object directory).
.if !empty(.MAKE:M/*)
_MAKE_PATH:=	${.MAKE}
.elif !empty(.MAKE:M*/*)
_MAKE_PATH:=	${.CURDIR}/${.MAKE}
.else
_MAKE_PATH!=	command -v ${.MAKE} 2>/dev/null || echo ${.MAKE}
.endif

.if !exists(${TOOL_MAKE})
.error ${TOOL_MAKE} does not exist: build and install it first\
    (cd usr/src/tools/bmake && make install, see its Makefile)
.elif ${_MAKE_PATH:tA} != ${TOOL_MAKE:tA}
.error this build runs with ${TOOL_MAKE}, not ${_MAKE_PATH}
.endif

.endif	# !defined(_BSD_OWN_MK_)
