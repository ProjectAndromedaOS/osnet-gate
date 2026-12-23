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
# sys.mk: system makefile of the Andromeda host make (nbmake), read
# before every makefile.
#
# nbmake finds this directory, usr/src/share/mk, because
# usr/src/tools/bmake compiles its path into the binary as the default
# system makefile directory (_PATH_DEFSYSPATH), as NetBSD build.sh does
# with ${NETBSDSRCDIR}/share/mk.  The same directory holds the shared
# makefiles that the build descriptions include with .include <...>
# (sunos.own.mk, sunos.host.mk, sunos.obj.mk).
#
# It defines no suffix or implicit rules and no compiler variables: the
# descriptions built with nbmake state every rule and tool explicitly, so
# the host's /usr/share/mk can never change them.  The global policy and
# the user configuration (MAKECONF) are read by sunos.own.mk, which every
# build description includes first; NetBSD sys.mk does not read them
# either.
#

.SUFFIXES:
