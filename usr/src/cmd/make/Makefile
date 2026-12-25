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
# usr/src/cmd/make: make(1), BSD make for the target, the make of
# Andromeda, in the developer/build/make package.  It is built from the
# sources of usr/src/contrib/bmake, the sources of the host bootstrap
# (usr/src/tools/make, which installs ${TOOLDIR}/bin/nbmake for the build
# host); the two builds share nothing else, and nbmake is never installed
# into DESTDIR.
#
# Installed into the SDK hierarchy: ${DESTDIR}/usr/sdk/bin/make, the
# executable, and bmake, a relative symbolic link to it; the manual page
# ${DESTDIR}/usr/sdk/share/man/man1/make.1, and bmake.1, a link to it.
# The page is generated in the object directory from the upstream make.1:
# only the system makefile directory it names becomes the one of this
# build.  The system makefiles themselves (sys.mk) are installed by
# usr/src/share/mk/sdk, the developer/build/make/macros package that
# developer/build/make requires.
#
# Compilation, as Makefile.boot describes it: the sources and the
# definitions of the target C library (setenv, setpgid, setrlimit,
# strerror and vsnprintf exist; poll is used, regex is in libc), the
# target MACHINE and MACHINE_ARCH as the defaults of the program, /bin/sh
# as its shell and the SDK system makefile directory, /usr/sdk/share/mk,
# as its default system include path (_PATH_DEFSYSPATH, which the
# upstream pathnames.h defines only when the build does not, as the
# --with-default-sys-path option of the bmake distribution sets it).
# The host bootstrap (usr/src/tools/make) is not affected.
#
#   build.sh build=cmd/make install=cmd/make
#
# Target construction needs the target toolchain and sysroot
# (sunos.target.mk): when they are not available build.sh refuses both
# operations, and this description fails with the reason; "man" and
# "install-man" build and install the manual page alone.
#

.include <sunos.obj.mk>

BMAKE_SRC=	${_SRC_TOP_}/contrib/bmake
_BMAKE_SRCS=	arch buf compat cond dir for hash job lst main make \
		make_malloc metachar parse str suff targ trace var util

BMAKE_SYSPATH=	/usr/sdk/share/mk

PROG=		make
SRCS=		${_BMAKE_SRCS:@s@${BMAKE_SRC}/${s}.c@}
BINDIR=		/usr/sdk/bin
MANDIR=		/usr/sdk/share/man
CPPFLAGS=	-DTARGET_MACHINE=\"${MACHINE}\" \
		-DTARGET_MACHINE_ARCH=\"${MACHINE_ARCH}\" \
		-DMAKE_MACHINE=\"${MACHINE}\" \
		-DMAKE_MACHINE_ARCH=\"${MACHINE_ARCH}\" \
		-DHAVE_SETENV -DHAVE_SETPGID -DHAVE_SETRLIMIT \
		-DHAVE_STRERROR -DHAVE_VSNPRINTF \
		-DDEFSHELL_CUSTOM=\"/bin/sh\" \
		-D_PATH_DEFSYSPATH=\"${BMAKE_SYSPATH}\"
MAN=		${.OBJDIR:tA}/man/man1/make.1
MANDEPS:=	${BMAKE_SRC}/make.1 ${.PARSEDIR:tA}/Makefile

${.OBJDIR:tA}/man/man1/make.1:
	@mkdir -p ${.TARGET:H}
	sed -e 's,/usr/share/mk,${BMAKE_SYSPATH},g' \
	    ${BMAKE_SRC}/make.1 > ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}

.include <sunos.prog.mk>

# bmake, the alias, and its page: relative links.
${DESTDIR}${BINDIR}/bmake: ${DESTDIR}${BINDIR}/${PROG}
	rm -f ${.TARGET} && ln -s ${PROG} ${.TARGET}
${DESTDIR}${MANDIR}/man1/bmake.1: ${DESTDIR}${MANDIR}/man1/make.1
	rm -f ${.TARGET} && ln -s make.1 ${.TARGET}
install: ${DESTDIR}${BINDIR}/bmake
install-man: ${DESTDIR}${MANDIR}/man1/bmake.1
