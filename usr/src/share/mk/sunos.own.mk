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
# sunos.own.mk: global build policy and the build configuration.
#
# Every BSD make build description includes this file first, directly or
# through sunos.obj.mk.  The reference is NetBSD share/mk/bsd.own.mk; the
# variables keep their NetBSD names and meanings where NetBSD has them.
#
# Configuration.  The only configuration file is mk.conf in the root of
# the gate, named by MAKECONF; build.sh, the public entry point, sets
# MAKECONF to its absolute path.  A missing MAKECONF, or one that names
# any other file, is an error: /etc/mk.conf, /dev/null or another file is
# never read.  The values of a build come, highest precedence first, from:
#   1. make command-line assignments: the overrides of build.sh (-M -O -T
#      -D -m -a -j -N -P -V) and the values build.sh derives;
#   2. mk.conf, which assigns with "=";
#   3. the internal defaults below, assigned with "=" before mk.conf is
#      read.
# Because every default is a global assignment, a variable of the
# environment never replaces a default or a value of mk.conf (make(1)
# gives global assignments precedence over the environment); the
# environment override mode (make -e, MAKEFLAGS=e) is refused.  mk.conf
# documents every public variable (PUBLIC_VARS) and its values.
#
# Defined here:
#   GATE_ROOT     the root of the gate: two directories above _SRC_TOP_.
#                 build.sh passes the same value on the command line, so
#                 that MAKEOBJDIR can refer to it when make(1) selects the
#                 object directory, before any makefile is read.
#   _SRC_TOP_     the top of the source tree (usr/src), two directories
#                 above this file, which nbmake reads from its compiled-in
#                 system directory usr/src/share/mk.
#   PUBLIC_VARS   the public configuration variables; build.sh -V accepts
#                 only these names (VERSION and MKRELEASE excepted, which
#                 only mk.conf sets), and refuses to run when its own copy
#                 of the list differs from this one.
#   _GATE_OBJDIR_ the object directory of the gate root: the directory
#                 that MAKEOBJDIRPREFIX or MAKEOBJDIR selects for
#                 ${GATE_ROOT}.  The defaults of TOOLDIR, DESTDIR and
#                 PKGARCHIVE, and build.sh's build metadata, are below it.
#   TARGET_TRIPLE the LLVM target triple of MACHINE_ARCH
#                 (x86_64-unknown-andromeda); TARGET_DATA_MODEL: LP64.
#                 Recorded for the target toolchain: no compiler of this
#                 tree recognises the Andromeda triple yet.
#   _TOOL_PREFIX  prefix of the host tools installed into ${TOOLDIR}/bin
#                 (NetBSD: nb, as in ${TOOLDIR}/bin/nbmake).
#   TOOL_MAKE     ${TOOLDIR}/bin/${_TOOL_PREFIX}make, the BSD make that
#                 runs every build after the bootstrap
#                 (usr/src/tools/bmake installs it).  A description that
#                 includes this file is refused when TOOL_MAKE is missing
#                 or when another make runs it.
#
# The build metadata (SOURCE_REVISION, SOURCE_TREE_STATE,
# SOURCE_TREE_DIGEST, SOURCE_DATE_EPOCH, BUILDINFO) is established once
# per invocation by build.sh and passed on the command line; no makefile
# derives it.  A SOURCE_DATE_EPOCH that comes from the environment
# instead is refused.
#
# MAKEVERBOSE (NetBSD): 0 and 1 do not echo commands (.SILENT), 2 echoes
# them, 3 also echoes the commands marked "@" (-dl), 4 also traces the
# shell commands (-dx).
#
# sunos.host.mk (the host toolchain) is included from here, as in NetBSD.
#

.if !defined(_SUNOS_OWN_MK_)
_SUNOS_OWN_MK_=	1

_SRC_TOP_:=	${.PARSEDIR:tA:H:H}
_GATE_ROOT_:=	${_SRC_TOP_:H:H}
.if defined(GATE_ROOT) && ${GATE_ROOT:tA} != ${_GATE_ROOT_}
.error GATE_ROOT=${GATE_ROOT} is not the gate of these makefiles\
    (${_GATE_ROOT_})
.endif
GATE_ROOT:=	${_GATE_ROOT_}

.if !empty(.MAKEFLAGS:M-e)
.error the environment override mode (make -e, MAKEFLAGS=e) is not\
    supported: set the configuration in mk.conf or with build.sh
.endif

_GATE_MKCONF_:=	${GATE_ROOT}/mk.conf
.if empty(MAKECONF:U)
.error MAKECONF is not set: the build configuration is ${_GATE_MKCONF_}\
    (build.sh sets MAKECONF)
.elif !exists(${MAKECONF})
.error MAKECONF=${MAKECONF}: no such file
.elif ${MAKECONF:tA} != ${_GATE_MKCONF_:tA}
.error MAKECONF=${MAKECONF}: the only build configuration is\
    ${_GATE_MKCONF_}
.endif

# --- internal defaults (mk.conf documents each one) --------------------
PUBLIC_VARS=	VERSION MKRELEASE MACHINE MACHINE_ARCH \
		MAKEOBJDIRPREFIX MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE \
		MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS \
		HOST_CC HOST_CXX HOST_CPPFLAGS HOST_CFLAGS HOST_CXXFLAGS \
		HOST_LDFLAGS HOST_LIBS HOST_AR HOST_RANLIB HOST_SH \
		LLVM_HOST_TRIPLE MAKE_JOBS MAKEVERBOSE MKCCACHE CCACHE_DIR \
		PKGPUBLISHER

VERSION=
MKRELEASE=	no
MACHINE=	amd64
MACHINE_ARCH=	x86_64
MAKEOBJDIRPREFIX=
MAKEOBJDIR=	${.CURDIR:S,^${GATE_ROOT},${GATE_ROOT}.obj,}
TOOLDIR=	${_GATE_OBJDIR_}/tooldir
DESTDIR=	${_GATE_OBJDIR_}/destdir.${MACHINE}
PKGARCHIVE=	${_GATE_OBJDIR_}/packages.${MACHINE}
MKDIAGNOSTIC=	yes
MKDEBUG=	yes
MKSMBPRINTING=	yes
MKTESTS=	yes
HOST_CC=	cc
HOST_CXX=	c++
HOST_CPPFLAGS=
HOST_CFLAGS=
HOST_CXXFLAGS=
HOST_LDFLAGS=
HOST_LIBS=
HOST_AR=	ar
HOST_RANLIB=	ranlib
HOST_SH=	/bin/sh
LLVM_HOST_TRIPLE=
MAKE_JOBS=	1
MAKEVERBOSE=	2
MKCCACHE=	no
CCACHE_DIR=
PKGPUBLISHER=	andromeda

.include "${MAKECONF}"

# --- validation --------------------------------------------------------
.for v in MKRELEASE MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS MKCCACHE
.if ${${v}:U} != "yes" && ${${v}:U} != "no"
.error ${v} must be yes or no, not "${${v}:U}"
.endif
.endfor

# VERSION: build-NUM (NUM a positive decimal integer) for a development
# build, YEAR.NUM for a release.  build.sh numbers development builds:
# it passes the number it reserved on the command line (VERSION), and
# rewrites mk.conf with the next one.
.if empty(VERSION) || ${VERSION:[#]} != 1
.error VERSION must be set to one word in mk.conf (build-NUM or YEAR.NUM)
.elif ${MKRELEASE} == "no" && \
    !empty(VERSION:C/^build-[1-9][0-9]*$//)
.error VERSION=${VERSION}: a development build (MKRELEASE=no) has a\
    version of the form build-NUM, NUM a positive integer
.elif ${MKRELEASE} == "yes" && \
    !empty(VERSION:C/^[0-9][0-9][0-9][0-9]\.(0|[1-9][0-9]*)$//)
.error VERSION=${VERSION}: a release (MKRELEASE=yes) has a version of\
    the form YEAR.NUM
.endif

# The target.  AMD64 is the supported target, LP64 the only data model.
.if ${MACHINE:U} == "amd64" && ${MACHINE_ARCH:U} == "x86_64"
TARGET_TRIPLE=		x86_64-unknown-andromeda
TARGET_DATA_MODEL=	LP64
.elif ${MACHINE_ARCH:U} == "aarch64"
.error MACHINE_ARCH=aarch64: AArch64 is a future target of Andromeda; its\
    target infrastructure is not implemented
.else
.error MACHINE=${MACHINE:U} MACHINE_ARCH=${MACHINE_ARCH:U} is not a\
    supported target (supported: MACHINE=amd64 MACHINE_ARCH=x86_64)
.endif

.if ${MAKE_JOBS:[#]} != 1 || !empty(MAKE_JOBS:C/^[1-9][0-9]*$//)
.error MAKE_JOBS=${MAKE_JOBS} is not a positive integer
.endif
.if ${MAKEVERBOSE:[#]} != 1 || !empty(MAKEVERBOSE:C/^[0-4]$//)
.error MAKEVERBOSE=${MAKEVERBOSE} must be 0, 1, 2, 3 or 4
.endif
.if ${PKGPUBLISHER:[#]} != 1 || \
    !empty(PKGPUBLISHER:C/^[A-Za-z0-9][-A-Za-z0-9.]*$//)
.error PKGPUBLISHER=${PKGPUBLISHER} is not an IPS publisher name\
    (letters, digits, "-" and ".", beginning with a letter or digit)
.endif

# Metadata comes from build.sh on the command line, never from the
# environment.
.for v in SOURCE_REVISION SOURCE_TREE_STATE SOURCE_TREE_DIGEST \
    SOURCE_DATE_EPOCH BUILDINFO
.if defined(${v}) && empty(.MAKEOVERRIDES:M${v})
.error ${v} comes from the environment or a makefile; the build metadata\
    is established by build.sh
.endif
.endfor
.if defined(SOURCE_DATE_EPOCH) && \
    (${SOURCE_DATE_EPOCH:[#]} != 1 || \
    !empty(SOURCE_DATE_EPOCH:C/^[1-9][0-9]*$//))
.error SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH} is not a positive integer
.endif

# Directories.  A path is absolute, made of letters, digits and
# _ . / + - (it is written into make(1) command lines and patterns), has
# no . or .. component, and is outside the gate.
.for v in MAKEOBJDIRPREFIX TOOLDIR DESTDIR PKGARCHIVE CCACHE_DIR
.if !empty(${v})
.if ${${v}:[#]} != 1 || empty(${v}:M/*) || \
    !empty(${v}:C/[-A-Za-z0-9_.\/+]//g) || \
    !empty(${v}:M*/./*) || !empty(${v}:M*/../*) || \
    !empty(${v}:M*/.) || !empty(${v}:M*/..)
.error ${v}=${${v}} is not an absolute path made of letters, digits\
    and _ . / + - without . or .. components
.elif ${${v}:tA} == "/" || ${${v}:tA} == ${GATE_ROOT} || \
    !empty(${v}:tA:M${GATE_ROOT}/*)
.error ${v}=${${v}} is the root directory or lies inside the gate\
    ${GATE_ROOT}
.endif
.endif
.endfor
.for v in TOOLDIR DESTDIR PKGARCHIVE
.if empty(${v})
.error ${v} is empty
.endif
.endfor
.if empty(MAKEOBJDIRPREFIX) && empty(MAKEOBJDIR)
.error no object directory: set MAKEOBJDIRPREFIX or MAKEOBJDIR\
    (build.sh -M or -O)
.endif

# The object directory of the gate root: MAKEOBJDIR is an expression of
# .CURDIR, evaluated with .CURDIR set to the gate root.
.if !empty(MAKEOBJDIRPREFIX)
_GATE_OBJDIR_:=	${MAKEOBJDIRPREFIX}${GATE_ROOT}
.else
_CURDIR_SAVED:=	${.CURDIR}
.CURDIR:=	${GATE_ROOT}
_GATE_OBJDIR_:=	${MAKEOBJDIR}
.CURDIR:=	${_CURDIR_SAVED}
.undef _CURDIR_SAVED
.endif
.if ${_GATE_OBJDIR_:[#]} != 1 || empty(_GATE_OBJDIR_:M/*) || \
    !empty(_GATE_OBJDIR_:C/[-A-Za-z0-9_.\/+]//g)
.error the object directory of the gate, ${_GATE_OBJDIR_}, is not an\
    absolute path made of letters, digits and _ . / + -
.elif ${_GATE_OBJDIR_:tA} == "/" || ${_GATE_OBJDIR_:tA} == ${GATE_ROOT} || \
    !empty(_GATE_OBJDIR_:tA:M${GATE_ROOT}/*)
.error the object directory of the gate, ${_GATE_OBJDIR_}, is the root\
    directory or lies inside the gate ${GATE_ROOT}
.endif

# TOOLDIR, DESTDIR, PKGARCHIVE and the object directories are distinct
# and never nested in one another; the component object directories are
# below ${_GATE_OBJDIR_}/usr.
_OBJTREE_:=	${_GATE_OBJDIR_:tA}/usr
.for a in TOOLDIR DESTDIR PKGARCHIVE
.if ${${a}:tA} == ${_GATE_OBJDIR_:tA} || ${${a}:tA} == ${_OBJTREE_} || \
    !empty(${a}:tA:M${_OBJTREE_}/*) || \
    !empty(_GATE_OBJDIR_:tA:M${${a}:tA}/*)
.error ${a}=${${a}} overlaps the object directories\
    (${_GATE_OBJDIR_})
.endif
.for b in TOOLDIR DESTDIR PKGARCHIVE
.if ${a} != ${b} && (${${a}:tA} == ${${b}:tA} || \
    !empty(${a}:tA:M${${b}:tA}/*))
.error ${a}=${${a}} and ${b}=${${b}} must be distinct and not nested
.endif
.endfor
.endfor

.include <sunos.host.mk>

# --- verbosity (NetBSD MAKEVERBOSE) ------------------------------------
.if ${MAKEVERBOSE} < 2
.SILENT:
.endif
.if ${MAKEVERBOSE} >= 3
.MAKEFLAGS:	-dl
.endif
.if ${MAKEVERBOSE} >= 4
.MAKEFLAGS:	-dx
.endif

# --- the make of the build ---------------------------------------------
_TOOL_PREFIX=	nb
TOOL_MAKE=	${TOOLDIR}/bin/${_TOOL_PREFIX}make

# .MAKE is the make's argv[0].  A name without a directory was found
# through PATH and is located the same way; a relative path is relative
# to the directory make was started in (.CURDIR: make has already moved
# to the object directory).
.if !empty(.MAKE:M/*)
_MAKE_PATH:=	${.MAKE}
.elif !empty(.MAKE:M*/*)
_MAKE_PATH:=	${.CURDIR}/${.MAKE}
.else
_MAKE_PATH!=	command -v ${.MAKE} 2>/dev/null || echo ${.MAKE}
.endif

# build.sh evaluates the configuration (_CONFIG_QUERY=yes) before it
# knows which TOOLDIR it selects; only that evaluation skips the check.
.if ${_CONFIG_QUERY:Uno} != "yes"
.if !exists(${TOOL_MAKE})
.error ${TOOL_MAKE} does not exist: build it with build.sh\
    (usr/src/tools/bmake)
.elif ${_MAKE_PATH:tA} != ${TOOL_MAKE:tA}
.error this build runs with ${TOOL_MAKE}, not ${_MAKE_PATH}
.endif
.endif

.endif	# !defined(_SUNOS_OWN_MK_)
