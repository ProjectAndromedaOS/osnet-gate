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
# usr/src/cmd/bmake: bmake(1), NetBSD make for the target, the native
# command of the developer/build/bmake package.  It is built from the
# NetBSD sources of usr/src/contrib/bmake, the sources of the host
# bootstrap (usr/src/tools/bmake, which installs ${TOOLDIR}/bin/nbmake for
# the build host); the two builds share nothing else, and nbmake is never
# installed into DESTDIR.
#
# Installed: ${DESTDIR}/usr/bin/bmake and its manual page
# ${DESTDIR}/usr/share/man/man1/bmake.1, generated in the object
# directory from the upstream make.1 as the bmake distribution does
# (bmake/Makefile of Simon J. Gerraty's bmake: the title and the name
# become BMAKE and bmake, the history keeps make).
#
# Compilation, as Makefile.boot describes it: the sources and the
# definitions of the target C library (setenv, setpgid, setrlimit,
# strerror and vsnprintf exist; poll is used, regex is in libc), the
# target MACHINE and MACHINE_ARCH as the defaults of the program, /bin/sh
# as its shell and the upstream system makefile directory, /usr/share/mk.
#
#   build.sh build=cmd/bmake install=cmd/bmake
#
# Target construction is not available yet (sunos.target.mk): build.sh
# refuses both operations, and this description fails with the reason;
# "man" and "install-man" build and install the manual page alone.
#

.include <sunos.obj.mk>

BMAKE_SRC=	${_SRC_TOP_}/contrib/bmake
_BMAKE_SRCS=	arch buf compat cond dir for hash job lst main make \
		make_malloc metachar parse str suff targ trace var util

PROG=		bmake
SRCS=		${_BMAKE_SRCS:@s@${BMAKE_SRC}/${s}.c@}
BINDIR=		/usr/bin
CPPFLAGS=	-DTARGET_MACHINE=\"${MACHINE}\" \
		-DTARGET_MACHINE_ARCH=\"${MACHINE_ARCH}\" \
		-DMAKE_MACHINE=\"${MACHINE}\" \
		-DMAKE_MACHINE_ARCH=\"${MACHINE_ARCH}\" \
		-DHAVE_SETENV -DHAVE_SETPGID -DHAVE_SETRLIMIT \
		-DHAVE_STRERROR -DHAVE_VSNPRINTF \
		-DDEFSHELL_CUSTOM=\"/bin/sh\"
MAN=		${.OBJDIR:tA}/man/man1/bmake.1
MANDEPS:=	${BMAKE_SRC}/make.1 ${.PARSEDIR:tA}/Makefile

${.OBJDIR:tA}/man/man1/bmake.1:
	@mkdir -p ${.TARGET:H}
	sed -e '/^\.Dt/s/MAKE/BMAKE/' -e '/^\.Nm/s/make/bmake/' \
	    -e '/^\.Sh HISTORY/,$$s/^\.Nm$$/.Nm make/' \
	    ${BMAKE_SRC}/make.1 > ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}

.include <sunos.prog.mk>
