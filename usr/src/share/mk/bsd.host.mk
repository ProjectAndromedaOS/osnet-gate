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
# bsd.host.mk: the host toolchain, for programs that run on the build host
# (host tools).  Included by bsd.own.mk, after the user configuration
# (MAKECONF), so every ?= default below can be set in mk.conf, in the
# environment or on the command line.
#
# The reference is NetBSD share/mk/bsd.host.mk; the names and meanings
# are NetBSD's.  Host values never describe the target: target
# properties (code-generation targets, default triple) belong to the
# components that define them.
#
#   HOST_CC        host C compiler (default cc)
#   HOST_CXX       host C++ compiler (default c++)
#   HOST_CPPFLAGS  host preprocessor flags (default empty)
#   HOST_CFLAGS    host C compiler flags (default empty; NetBSD: -O).  The
#                  components add their own optimisation flags, so the
#                  default adds nothing to them.
#   HOST_CXXFLAGS  host C++ compiler flags (default empty; NetBSD: -O)
#   HOST_LDFLAGS   host link flags (default empty)
#   HOST_LIBS      libraries appended to every host link (default empty;
#                  not in NetBSD)
#   HOST_AR        host archiver (default ar)
#   HOST_RANLIB    host archive indexer (default ranlib)
#   HOST_SH        absolute path of the host POSIX shell (default /bin/sh)
#   HOST_LAUNCHER  absolute path of a command that runs every host C and
#                  C++ compilation, with the compiler and its arguments as
#                  its arguments, for instance ccache (default: none; not
#                  in NetBSD).  It must run the command it is given
#                  unchanged; it never takes part in linking or archiving.
#   CCACHE_DIR     cache directory of HOST_LAUNCHER when it is ccache;
#                  exported to the commands when set (default: unset, the
#                  launcher's own default)
#   HOST_MACHINE   the build host's machine and processor architecture:
#   HOST_MACHINE_ARCH  the MACHINE and MACHINE_ARCH that the bootstrap
#                  compiled into this make (usr/src/tools/bmake: MACHINE
#                  from uname -m, MACHINE_ARCH derived from it with the
#                  NetBSD names, or both given to the bootstrap), for
#                  instance arm64 and aarch64.  Derived values (not in
#                  NetBSD), computed once and passed to sub-makes; a
#                  MACHINE or MACHINE_ARCH in the environment or on the
#                  command line, which may name a target, does not
#                  change them.  uname -p is not used: POSIX does not
#                  specify it.
#   HOST_OSTYPE    OS-RELEASE-ARCH of the build host, as in NetBSD: OS and
#                  RELEASE from uname(1), ARCH HOST_MACHINE_ARCH (for
#                  instance Darwin-27.2.0-aarch64); computed once and
#                  passed to sub-makes.
# A value given for one of them (mk.conf, environment, command line) is
# used as it is.
#

.if !defined(_BSD_HOST_MK_)
_BSD_HOST_MK_=	1

HOST_CC?=	cc
HOST_CXX?=	c++
HOST_CPPFLAGS?=
HOST_CFLAGS?=
HOST_CXXFLAGS?=
HOST_LDFLAGS?=
HOST_LIBS?=
HOST_AR?=	ar
HOST_RANLIB?=	ranlib
HOST_SH?=	/bin/sh
HOST_LAUNCHER?=

.if empty(HOST_SH:M/*)
.error HOST_SH=${HOST_SH} is not an absolute path
.endif
.if !empty(HOST_LAUNCHER)
.if empty(HOST_LAUNCHER:M/*)
.error HOST_LAUNCHER=${HOST_LAUNCHER} is not an absolute path
.elif !exists(${HOST_LAUNCHER})
.error HOST_LAUNCHER=${HOST_LAUNCHER} does not exist
.endif
.endif
.if !empty(CCACHE_DIR:U)
.if empty(CCACHE_DIR:M/*)
.error CCACHE_DIR=${CCACHE_DIR} is not an absolute path
.endif
.export CCACHE_DIR
.endif

# The host machine and architecture are the defaults compiled into this
# make, read from a make started without MACHINE, MACHINE_ARCH and
# MAKEFLAGS in its environment and without makefiles.
.if !defined(HOST_MACHINE) || !defined(HOST_MACHINE_ARCH)
_HOST_MA!=	unset MACHINE MACHINE_ARCH MAKEFLAGS; \
		${.MAKE} -r -f /dev/null -V '$${MACHINE}' -V '$${MACHINE_ARCH}'
.if !defined(HOST_MACHINE)
HOST_MACHINE:=		${_HOST_MA:[1]}
.endif
.if !defined(HOST_MACHINE_ARCH)
HOST_MACHINE_ARCH:=	${_HOST_MA:[2]}
.endif
.endif
.for v in HOST_MACHINE HOST_MACHINE_ARCH
.if empty(${v}) || ${${v}:[#]} != 1 || \
    !empty(${v}:M*[^-_.+A-Za-z0-9]*)
.error ${v}=${${v}} is not a machine name
.endif
.endfor
.MAKEOVERRIDES+=	HOST_MACHINE HOST_MACHINE_ARCH

.if !defined(HOST_OSTYPE)
_HOST_OSNAME!=	uname -s
_HOST_OSREL!=	uname -r
_HOST_OSREL_W:=	${_HOST_OSREL:C/\([^\)]*\)//g:[*]:C/ /_/g}
HOST_OSTYPE:=	${_HOST_OSNAME}-${_HOST_OSREL_W}-${HOST_MACHINE_ARCH}
.MAKEOVERRIDES+=	HOST_OSTYPE
.endif

.endif	# !defined(_BSD_HOST_MK_)
