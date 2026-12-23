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
# usr/src/tools/readlink: readlink(1) for the build host, built from the
# native command's source, usr/src/cmd/readlink/readlink.c (FreeBSD
# readlink, see IMPORT there), and installed as ${TOOLDIR}/bin/readlink.
# build.sh builds it right after the bootstrap of nbmake and uses it to
# record the targets of symbolic links in the source identity
# (readlink -n prints a target exactly).  It needs only POSIX and libc
# interfaces of the host; there is no host adaptation.
#
#   build.sh tools=readlink
#

.include <sunos.obj.mk>

HOSTPROG=	readlink
HOSTPROG_SRCS=	${_SRC_TOP_}/cmd/readlink/readlink.c

.include "${_SRC_TOP_}/tools/mk/hostprog.mk"
