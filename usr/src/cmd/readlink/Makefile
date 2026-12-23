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
# usr/src/cmd/readlink: readlink(1), the native command, from
# readlink.c of this directory (FreeBSD readlink; provenance, licence and
# the Andromeda modification in IMPORT).  Installed as
# ${DESTDIR}/usr/bin/readlink with its manual page
# ${DESTDIR}/usr/share/man/man1/readlink.1 (from usr/src/man/man1),
# delivered by system/core-os.  usr/src/tools/readlink builds the same
# source for the build host.
#
#   build.sh build=cmd/readlink install=cmd/readlink
#
# Target construction is not available yet (sunos.target.mk): build.sh
# refuses both operations, and this description fails with the reason.
#

.include <sunos.obj.mk>

PROG=		readlink
SRCS:=		${.PARSEDIR:tA}/readlink.c
BINDIR=		/usr/bin
MAN=		${_SRC_TOP_}/man/man1/readlink.1

.include <sunos.prog.mk>
