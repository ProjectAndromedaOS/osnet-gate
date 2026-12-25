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
# sunos.host.mk: host toolchain, for programs that run on the build host.
# Included by sunos.own.mk after mk.conf.
#
# HOST_CC, HOST_CXX, HOST_CPPFLAGS, HOST_CFLAGS, HOST_CXXFLAGS,
# HOST_LDFLAGS, HOST_LIBS, HOST_AR, HOST_RANLIB, HOST_SH, MKCCACHE and
# CCACHE_DIR are public variables, documented in mk.conf.
#
# Derived here:
#   HOST_LAUNCHER      absolute path of ccache when MKCCACHE=yes, else
#                      empty.  It prefixes host compilations only, never
#                      links or archives, and is not recorded, so a change
#                      does not invalidate objects.  A command-line value
#                      is used as given.
#   HOST_MACHINE, HOST_MACHINE_ARCH
#                      the host machine and architecture compiled into
#                      this make, for instance arm64 and aarch64.  uname -p
#                      is not used: POSIX does not specify it.
#   HOST_OSTYPE        OS-RELEASE-ARCH of the build host, from uname -s,
#                      uname -r and HOST_MACHINE_ARCH, for instance
#                      Darwin-27.2.0-aarch64.
#   NATIVE_BUILD       yes on a SunOS host, which is taken to be an
#                      Andromeda build host (uname -o prints illumos and
#                      cannot tell them apart), no otherwise.  A native
#                      build uses the make and the toolchain of the
#                      installed SDK, never TOOLDIR.  It cannot be set.
# HOST_MACHINE, HOST_MACHINE_ARCH and HOST_OSTYPE are computed once and
# passed to sub-makes on their command line; values from the environment
# are ignored.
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

.if !empty(.MAKEOVERRIDES:MNATIVE_BUILD)
.error NATIVE_BUILD is derived from the build host and cannot be set
.endif
.if ${HOST_OSTYPE:C/-.*//} == "SunOS"
NATIVE_BUILD=	yes
.else
NATIVE_BUILD=	no
.endif

.endif	# !defined(_SUNOS_HOST_MK_)
