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
# usr/src/tools/xargs: xargs(1) for the build host, built from the native
# command's sources (usr/src/cmd/xargs/xargs.c and
# usr/src/common/util/getresponse.c, as usr/src/cmd/xargs/Makefile builds
# them) and installed as ${TOOLDIR}/bin/xargs.  build.sh builds it right
# after the bootstrap of nbmake and passes the NUL-separated output of
# git status to it (xargs -0) when it records the source identity.
#
# Host adaptation, only on hosts other than SunOS (compat/): xargs.c
# includes <stropts.h>, which other hosts lack and from which it uses
# nothing, and takes gettext(3C) and textdomain(3C) from the illumos
# <locale.h>, B_TRUE and B_FALSE from <sys/types.h>, and
# POSIX_SPAWN_NOSIGCHLD_NP from <spawn.h>.  compat/stropts.h is empty and
# compat/xargs-host.h supplies the rest (messages untranslated, the
# illumos-only spawn flag 0).  The native command is unchanged.
#
#   build.sh tools=xargs
#

.include <sunos.obj.mk>

HOSTPROG=	xargs
HOSTPROG_SRCS=	${_SRC_TOP_}/cmd/xargs/xargs.c \
		${_SRC_TOP_}/common/util/getresponse.c
HOSTPROG_CPPFLAGS= -iquote ${_SRC_TOP_}/common/util \
		-DTEXT_DOMAIN=\"SUNW_OST_OSCMD\"
.if empty(HOST_OSTYPE:MSunOS-*)
HOSTPROG_CPPFLAGS+= -I${.CURDIR}/compat \
		-include ${.CURDIR}/compat/xargs-host.h
.endif

.include "${_SRC_TOP_}/tools/mk/hostprog.mk"
