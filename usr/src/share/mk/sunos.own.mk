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
# sunos.own.mk: build policy and configuration.
#
# Every build description includes this file first, directly or through
# sunos.obj.mk.  It assigns the built-in defaults of the public variables
# and then reads MAKECONF, which must name mk.conf in the gate
# root: mk.conf and command-line assignments override the defaults, the
# environment does not.  make -e is refused.
#
# Defined here:
#   GATE_ROOT          the gate root, two directories above _SRC_TOP_.
#                      build.sh also passes it on the command line.
#   _SRC_TOP_          the source tree, usr/src.
#   PUBLIC_VARS        the public configuration variables; build.sh keeps
#                      an identical list.
#   _GATE_OBJDIR_      the object directory of the gate root, which holds
#                      the default TOOLDIR, DESTDIR and PKGARCHIVE and the
#                      build metadata: the configured MAKEOBJDIR.
#   MACHINE_ARCH       the processor architecture of MACHINE: x86_64.
#   TARGET_TRIPLE      the LLVM target triple of MACHINE, which
#                      sunos.target.mk passes to the target compiler.
#   TARGET_DATA_MODEL  LP64.
#   KERNEL_RELEASE     the SunOS kernel release, 6.0, independent of
#                      VERSION.
#   VERSION_YEAR, VERSION_MINOR
#                      the year and the minor version of VERSION.
#   BUILD_ID           the build identifier (see below), made of
#                      BUILD_ID_YEAR, BUILD_ID_MINOR, BUILD and
#                      BUILD_ID_SUFFIX.
#   UTS_RELEASE, UTS_VERSION
#                      the release and version fields of the UTS
#                      identification.
#   PKGVERS            the IPS version of the system packages, made of
#                      PKGVERS_COMPONENT, PKGVERS_BUILTON and
#                      PKGVERS_BRANCH.
#   _SDK_BINDIR_       /usr/sdk/bin, the commands of the installed SDK.
#   _TOOL_PREFIX       prefix of the host tools in ${TOOLDIR}/bin (nb).
#   TOOL_MAKE          the make that runs the build: ${_SDK_BINDIR_}/make
#                      in a native build, ${TOOLDIR}/bin/nbmake otherwise.
#                      A build run by another make is refused.  A native
#                      build targets the host architecture only.
#
# MACHINE_ARCH, LLVM_HOST_TRIPLE (llvm.config.mk), MAKEOBJDIRPREFIX and
# the version attributes above cannot be set: mk.conf or the command line
# that assigns one is refused.
# BUILDINFO, the build record, comes from build.sh on the command line;
# a value from the environment or a makefile is refused.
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

# Built-in defaults of the public variables (documented in mk.conf).
PUBLIC_VARS=	VERSION BUILD MKRELEASE MACHINE \
		MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE \
		MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS \
		HOST_CC HOST_CXX HOST_CPPFLAGS HOST_CFLAGS HOST_CXXFLAGS \
		HOST_LDFLAGS HOST_LIBS HOST_AR HOST_RANLIB HOST_SH \
		MAKE_JOBS MAKEVERBOSE MKCCACHE CCACHE_DIR PKGPUBLISHER

VERSION=
BUILD=
MKRELEASE=	no
MACHINE=	amd64
MAKEOBJDIR:=	${GATE_ROOT}.obj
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
MAKE_JOBS=	1
MAKEVERBOSE=	2
MKCCACHE=	no
CCACHE_DIR=
PKGPUBLISHER=	andromeda

.include "${MAKECONF}"

# Variables that cannot be set, and the reason.
_UNSET_VARS_=			MACHINE_ARCH LLVM_HOST_TRIPLE MAKEOBJDIRPREFIX
_UNSET_MACHINE_ARCH=		it is derived from MACHINE
_UNSET_LLVM_HOST_TRIPLE=	it is derived from the build host
_UNSET_MAKEOBJDIRPREFIX=	the object directory is set with MAKEOBJDIR
.for v in KERNEL_RELEASE VERSION_YEAR VERSION_MINOR BUILD_ID_YEAR \
    BUILD_ID_MINOR BUILD_ID_SUFFIX BUILD_ID UTS_RELEASE UTS_VERSION \
    PKGVERS_COMPONENT PKGVERS_BUILTON PKGVERS_BRANCH PKGVERS
_UNSET_VARS_+=			${v}
_UNSET_${v}=			it is a version attribute of sunos.own.mk
.endfor

# mk.conf assigns none of them, and gives MAKEOBJDIR as a literal
# directory.  The assignments are read from the file, before any
# expansion.
_MKCONF_UNSET_!=	grep -n -E \
	'^[[:blank:]]*(${_UNSET_VARS_:ts|})[[:blank:]]*(::|[!:?+])?=' \
	${MAKECONF:Q} | sed 's/^\([0-9]*\):[[:blank:]]*\([A-Z_]*\).*/\1:\2/'
.for l in ${_MKCONF_UNSET_}
.error ${MAKECONF}:${l:C/:.*//}: ${l:C/.*://} cannot be set:\
    ${_UNSET_${l:C/.*://}}
.endfor
_MKCONF_OBJEXPR_!=	grep -n -E \
	'^[[:blank:]]*MAKEOBJDIR[[:blank:]]*(!=|(::|[:?+])?=.*([$$]|\\$$))' \
	${MAKECONF:Q} | sed 's/:.*//'
.for l in ${_MKCONF_OBJEXPR_}
.error ${MAKECONF}:${l}: MAKEOBJDIR must be a literal directory, without\
    make expressions or shell commands
.endfor

# The command line cannot set them, nor give make(1) a MAKEOBJDIRPREFIX
# (it ignores an empty one).
.for v in ${_UNSET_VARS_:NMAKEOBJDIRPREFIX}
.if !empty(.MAKEOVERRIDES:M${v})
.error ${v} cannot be set: ${_UNSET_${v}}
.endif
.endfor
.if !empty(MAKEOBJDIRPREFIX:U)
.error MAKEOBJDIRPREFIX cannot be set: ${_UNSET_MAKEOBJDIRPREFIX}
.endif

# Validation.
.for v in MKRELEASE MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS MKCCACHE
.if ${${v}:U} != "yes" && ${${v}:U} != "no"
.error ${v} must be yes or no, not "${${v}:U}"
.endif
.endfor

# VERSION is a four-digit year and a minor version digit, YYYY.N.
# BUILD is a positive decimal integer without leading zeros.
.if empty(VERSION) || ${VERSION:[#]} != 1 || \
    !empty(VERSION:C/^[0-9][0-9][0-9][0-9]\.[0-9]$//)
.error VERSION=${VERSION} is not an operating system version YYYY.N\
    (a four-digit year and a minor version digit)
.endif
.if empty(BUILD) || ${BUILD:[#]} != 1 || !empty(BUILD:C/^[1-9][0-9]*$//)
.error BUILD=${BUILD} is not a positive decimal integer without leading\
    zeros
.endif

# Version attributes.  The build identifier is the last two digits of
# the year of VERSION, the encoded minor version, BUILD and the branch
# suffix.  The minor version is encoded as a letter:
#
#	minor version	0 1 2 3 4 5 6 7 8 9
#	encoding    	A B C D E F G H J K
#
# The branch suffix is H for a development build (MKRELEASE=no) and R
# for a release (MKRELEASE=yes).  VERSION=2027.2 and BUILD=1000 give
# 27C1000H and 27C1000R.
#
# The UTS release is the kernel release.  The UTS version is the build
# identifier of a development build and VERSION in a release.
#
# PKGVERS is 0.BUILD,KERNEL_RELEASE-0.BUILD for a development build and
# VERSION,KERNEL_RELEASE-VERSION.BUILD for a release.  The packages of
# the SDK have the same version.  A package with its own component
# version keeps it, followed by ,PKGVERS_BUILTON-PKGVERS_BRANCH.
KERNEL_RELEASE=		6.0
VERSION_YEAR=		${VERSION:R}
VERSION_MINOR=		${VERSION:E}
BUILD_ID_YEAR=		${VERSION_YEAR:C/^..//}
.for d c in 0 A 1 B 2 C 3 D 4 E 5 F 6 G 7 H 8 J 9 K
.if ${VERSION_MINOR} == ${d}
BUILD_ID_MINOR=		${c}
.endif
.endfor
.if ${MKRELEASE} == "yes"
BUILD_ID_SUFFIX=	R
UTS_VERSION=		${VERSION}
PKGVERS_COMPONENT=	${VERSION}
PKGVERS_BRANCH=		${VERSION}.${BUILD}
.else
BUILD_ID_SUFFIX=	H
UTS_VERSION=		${BUILD_ID}
PKGVERS_COMPONENT=	0.${BUILD}
PKGVERS_BRANCH=		0.${BUILD}
.endif
BUILD_ID=	${BUILD_ID_YEAR}${BUILD_ID_MINOR}${BUILD}${BUILD_ID_SUFFIX}
UTS_RELEASE=		${KERNEL_RELEASE}
PKGVERS_BUILTON=	${KERNEL_RELEASE}
PKGVERS=	${PKGVERS_COMPONENT},${PKGVERS_BUILTON}-${PKGVERS_BRANCH}

# The target, selected by MACHINE: amd64 (x86_64, LP64) only.
.if ${MACHINE:U} == "amd64"
MACHINE_ARCH=		x86_64
TARGET_TRIPLE=		x86_64-unknown-andromeda
TARGET_DATA_MODEL=	LP64
.else
.error MACHINE=${MACHINE:U} is not a supported target (supported: amd64)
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
.if defined(BUILDINFO) && empty(.MAKEOVERRIDES:MBUILDINFO)
.error BUILDINFO comes from the environment or a makefile; the build\
    metadata is established by build.sh
.endif

# Directories.  A path is absolute, made of letters, digits and
# _ . / + - (it is written into make(1) command lines and patterns), has
# no . or .. component, and is outside the gate.
.for v in TOOLDIR DESTDIR PKGARCHIVE CCACHE_DIR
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
.for v in MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE
.if empty(${v})
.error ${v} is empty
.endif
.endfor

# The object directory of the gate root.  The configured MAKEOBJDIR is a
# literal directory.  MAKEOBJDIR on the make command line is the object
# directory make selects at startup, an expression of .CURDIR that
# build.sh derives from the configured one: it is evaluated with .CURDIR
# set to the gate root.
_CURDIR_SAVED:=	${.CURDIR}
.CURDIR:=	${GATE_ROOT}
_GATE_OBJDIR_:=	${MAKEOBJDIR}
.CURDIR:=	${_CURDIR_SAVED}
.undef _CURDIR_SAVED
.if ${_GATE_OBJDIR_:[#]} != 1 || empty(_GATE_OBJDIR_:M/*) || \
    !empty(_GATE_OBJDIR_:C/[-A-Za-z0-9_.\/+]//g) || \
    !empty(_GATE_OBJDIR_:M*/./*) || !empty(_GATE_OBJDIR_:M*/../*) || \
    !empty(_GATE_OBJDIR_:M*/.) || !empty(_GATE_OBJDIR_:M*/..)
.error the object directory of the gate, ${_GATE_OBJDIR_}, is not an\
    absolute path made of letters, digits and _ . / + - without . or ..\
    components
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

# Verbosity.
.if ${MAKEVERBOSE} < 2
.SILENT:
.endif
.if ${MAKEVERBOSE} >= 3
.MAKEFLAGS:	-dl
.endif
.if ${MAKEVERBOSE} >= 4
.MAKEFLAGS:	-dx
.endif

# The make of the build.
_SDK_BINDIR_=	/usr/sdk/bin
_TOOL_PREFIX=	nb
.if ${NATIVE_BUILD} == "yes"
TOOL_MAKE=	${_SDK_BINDIR_}/make
.if ${HOST_MACHINE_ARCH} != ${MACHINE_ARCH}
.error a native build on ${HOST_OSTYPE} builds for its own architecture\
    ${HOST_MACHINE_ARCH}, not MACHINE_ARCH=${MACHINE_ARCH}
.endif
.else
TOOL_MAKE=	${TOOLDIR}/bin/${_TOOL_PREFIX}make
.endif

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
.if !exists(${TOOL_MAKE}) && ${NATIVE_BUILD} == "yes"
.error ${TOOL_MAKE} does not exist: a native build needs the installed\
    Andromeda SDK (developer/build/make)
.elif !exists(${TOOL_MAKE})
.error ${TOOL_MAKE} does not exist: build it with build.sh\
    (usr/src/tools/make)
.elif ${_MAKE_PATH:tA} != ${TOOL_MAKE:tA}
.error this build runs with ${TOOL_MAKE}, not ${_MAKE_PATH}
.endif
.endif

.endif	# !defined(_SUNOS_OWN_MK_)
