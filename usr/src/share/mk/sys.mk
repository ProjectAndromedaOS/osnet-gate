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
# sys.mk: system makefile of the OS/NET build, read before every makefile.
#
# The make bootstrap (usr/src/tools/make) compiles this directory into
# nbmake as its default system makefile directory; in a native build,
# build.sh passes it to the SDK make with -m.  The shared makefiles,
# sunos.*.mk, are in the same directory.
#
# No suffix rules, implicit rules or tool variables are defined: the
# build descriptions state every rule and tool explicitly, so that the
# system makefiles of the host and of the SDK cannot affect them.  The
# configuration comes from build.sh, in the environment (sunos.own.mk).
#

.SUFFIXES:
