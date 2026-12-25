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
# sunos.own.mk: build policy.
#
# Every build description includes this file first, directly or through
# sunos.obj.mk.  The configuration comes from the environment, which
# build.sh sets from mk.conf; a make without it is refused.
#
# Defined here:
#   GATE_ROOT          the gate root, two directories above _SRC_TOP_.
#   _SRC_TOP_          the source tree, usr/src.
#   _GATE_OBJDIR_      the object directory of the gate root, which holds
#                      the build metadata: the configured MAKEOBJDIR.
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

# The configuration of build.sh.  MACHINE is not checked: make(1) always
# defines it.
.for v in VERSION BUILD MKRELEASE MAKEOBJDIR TOOLDIR DESTDIR PKGARCHIVE \
    MKDIAGNOSTIC MKDEBUG MKSMBPRINTING MKTESTS HOST_CC HOST_CXX \
    HOST_CPPFLAGS HOST_CFLAGS HOST_CXXFLAGS HOST_LDFLAGS HOST_LIBS HOST_AR \
    HOST_RANLIB HOST_SH MAKE_JOBS MAKEVERBOSE MKCCACHE CCACHE_DIR \
    PKGPUBLISHER
.if !defined(${v})
.error ${v} is not set: the build runs with the configuration that\
    build.sh exports
.endif
.endfor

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
# The build identifier follows a scheme similar, but not identical,
# to the one Apple uses for its operating systems, although the
# exact rules governing Apple's scheme are not fully documented
# publicly.
#
# <easter_egg>
# Why H instead of D for the development branch? Because without the
# immense effort of the OpenIndiana Hipster developers, there would
# be no Andromeda at all. So this is a tribute to you guys. :)
# </easter_egg>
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

# Metadata comes from build.sh on the command line, never from the
# environment.
.if defined(BUILDINFO) && empty(.MAKEOVERRIDES:MBUILDINFO)
.error BUILDINFO comes from the environment or a makefile; the build\
    metadata is established by build.sh
.endif

# The object directory of the gate root.  MAKEOBJDIR is the expression
# of .CURDIR that build.sh exports, or a directory: it is evaluated with
# .CURDIR set to the gate root.
_CURDIR_SAVED:=	${.CURDIR}
.CURDIR:=	${GATE_ROOT}
_GATE_OBJDIR_:=	${MAKEOBJDIR}
.CURDIR:=	${_CURDIR_SAVED}
.undef _CURDIR_SAVED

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

.if !exists(${TOOL_MAKE}) && ${NATIVE_BUILD} == "yes"
.error ${TOOL_MAKE} does not exist: a native build needs the installed\
    Andromeda SDK (developer/build/make)
.elif !exists(${TOOL_MAKE})
.error ${TOOL_MAKE} does not exist: build.sh builds it\
    (usr/src/tools/make)
.elif ${_MAKE_PATH:tA} != ${TOOL_MAKE:tA}
.error this build runs with ${TOOL_MAKE}, not ${_MAKE_PATH}
.endif

.endif	# !defined(_SUNOS_OWN_MK_)
