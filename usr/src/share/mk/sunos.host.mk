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
# sunos.host.mk: the host toolchain, for programs that run on the build host
# (host tools).  Included by sunos.own.mk, after the build configuration
# (mk.conf).
#
# The reference is NetBSD share/mk/bsd.host.mk; the names and meanings
# are NetBSD's.  Host values never describe the target: the target is
# MACHINE and MACHINE_ARCH (sunos.own.mk), and target properties
# (code-generation targets, default triple) belong to the components
# that define them.
#
# Public variables (mk.conf; defaults in sunos.own.mk):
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
#   MKCCACHE       yes: every host C and C++ compilation runs through
#                  ccache, found in PATH; no (default): no launcher
#   CCACHE_DIR     the ccache cache directory, exported to the
#                  compilations when MKCCACHE=yes (default empty: ccache's
#                  own default)
#
# Derived here:
#   HOST_LAUNCHER  the absolute path of ccache when MKCCACHE=yes, else
#                  empty: a command that runs every host C and C++
#                  compilation, with the compiler and its arguments as its
#                  arguments.  It never takes part in linking or
#                  archiving, and it is not part of any build record, so
#                  enabling or disabling it never invalidates an object.
#                  A value given on the make command line (qualification
#                  suites) is used as it is.
#   HOST_MACHINE   the build host's machine and processor architecture:
#   HOST_MACHINE_ARCH  the MACHINE and MACHINE_ARCH that the bootstrap
#                  compiled into this make (usr/src/tools/bmake: MACHINE
#                  from uname -m, MACHINE_ARCH derived from it with the
#                  NetBSD names), for instance arm64 and aarch64.  Not in
#                  NetBSD; computed once and passed to sub-makes on their
#                  command line.  The target MACHINE and MACHINE_ARCH
#                  never change them.  uname -p is not used: POSIX does
#                  not specify it.
#   HOST_OSTYPE    OS-RELEASE-ARCH of the build host, as in NetBSD: OS and
#                  RELEASE from uname(1), ARCH HOST_MACHINE_ARCH (for
#                  instance Darwin-27.2.0-aarch64); computed once and
#                  passed to sub-makes.
# A derived value is taken from the make command line only (a sub-make
# receives it there); a value in the environment is ignored.
#

.if !defined(_SUNOS_HOST_MK_)
_SUNOS_HOST_MK_=	1

.if empty(HOST_SH:M/*)
.error HOST_SH=${HOST_SH} is not an absolute path
.endif
.for v in HOST_CC HOST_CXX HOST_AR HOST_RANLIB
.if empty(${v})
.error ${v} is empty
.endif
.endfor

.if empty(.MAKEOVERRIDES:MHOST_LAUNCHER)
.if ${MKCCACHE} == "yes"
_HOST_CCACHE!=	command -v ccache 2>/dev/null || :
.if empty(_HOST_CCACHE:M/*)
.error MKCCACHE=yes, but no ccache is found in PATH
.endif
HOST_LAUNCHER:=	${_HOST_CCACHE}
.else
HOST_LAUNCHER=
.endif
.endif
.if !empty(HOST_LAUNCHER)
.if empty(HOST_LAUNCHER:M/*)
.error HOST_LAUNCHER=${HOST_LAUNCHER} is not an absolute path
.elif !exists(${HOST_LAUNCHER})
.error HOST_LAUNCHER=${HOST_LAUNCHER} does not exist
.endif
.if !empty(CCACHE_DIR)
.if exists(${CCACHE_DIR}) && !exists(${CCACHE_DIR}/)
.error CCACHE_DIR=${CCACHE_DIR} is not a directory
.elif !exists(${CCACHE_DIR}/) && !exists(${CCACHE_DIR:H}/)
.error CCACHE_DIR=${CCACHE_DIR}: neither it nor its parent directory\
    exists
.endif
.export CCACHE_DIR
.endif
.endif

# The host machine and architecture are the defaults compiled into this
# make, read from a make started without MACHINE, MACHINE_ARCH and
# MAKEFLAGS in its environment and without makefiles.
.if empty(.MAKEOVERRIDES:MHOST_MACHINE) || \
    empty(.MAKEOVERRIDES:MHOST_MACHINE_ARCH)
_HOST_MA!=	unset MACHINE MACHINE_ARCH MAKEFLAGS; \
		${.MAKE} -r -f /dev/null -V '$${MACHINE}' -V '$${MACHINE_ARCH}'
HOST_MACHINE:=		${_HOST_MA:[1]}
HOST_MACHINE_ARCH:=	${_HOST_MA:[2]}
.endif
.for v in HOST_MACHINE HOST_MACHINE_ARCH
.if empty(${v}) || ${${v}:[#]} != 1 || \
    !empty(${v}:M*[^-_.+A-Za-z0-9]*)
.error ${v}=${${v}} is not a machine name
.endif
.endfor
.MAKEOVERRIDES+=	HOST_MACHINE HOST_MACHINE_ARCH

.if empty(.MAKEOVERRIDES:MHOST_OSTYPE)
_HOST_OSNAME!=	uname -s
_HOST_OSREL!=	uname -r
_HOST_OSREL_W:=	${_HOST_OSREL:C/\([^\)]*\)//g:[*]:C/ /_/g}
HOST_OSTYPE:=	${_HOST_OSNAME}-${_HOST_OSREL_W}-${HOST_MACHINE_ARCH}
.MAKEOVERRIDES+=	HOST_OSTYPE
.endif

.endif	# !defined(_SUNOS_HOST_MK_)
