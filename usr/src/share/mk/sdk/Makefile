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
# Installs the public system makefiles of the SDK make, SDK_MK, into
# /usr/sdk/share/mk, its default system makefile directory (package
# developer/build/make/macros), with mode 0444.  The makefiles of
# usr/src/share/mk itself are internal to the OS/NET build.
#
#   build.sh build=share/mk/sdk install=share/mk/sdk
#

.include <sunos.obj.mk>

.MAIN: all

SDK_MK=		sys.mk
SDK_MKDIR=	/usr/sdk/share/mk

_SDK_SRCDIR:=	${.PARSEDIR:tA}
.for f in ${SDK_MK}
_SDK_INST+=	${DESTDIR}${SDK_MKDIR}/${f}
${DESTDIR}${SDK_MKDIR}/${f}: ${_SDK_SRCDIR}/${f}
	@mkdir -p ${.TARGET:H}
	cp ${_SDK_SRCDIR}/${f} ${.TARGET}.tmp && chmod 444 ${.TARGET}.tmp && \
	    mv -f ${.TARGET}.tmp ${.TARGET}
.endfor

all:
install: ${_SDK_INST}
clean:

.PHONY: all install clean
