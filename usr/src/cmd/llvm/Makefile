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

.include <sunos.obj.mk>
.include <sunos.target.mk>

LLVM_SRC:=	${_SRC_TOP_}/contrib/llvm

# LLVM_MAN_DATE is the commit date of llvmorg-23.1.8 (8bd1f7f0e771).
LLVM_MAN_VERSION=	23.1.8
LLVM_MAN_DATE=		December 15, 2026
_LLVM_CONTRIB!=	awk '/^\[/ { s = $$0 } s == "[llvm]" && \
		    /^Version=/ { print substr($$0, 9) }' \
		    ${_SRC_TOP_}/contrib/CONTRIB
.if ${_LLVM_CONTRIB} != ${LLVM_MAN_VERSION}
.error LLVM_MAN_VERSION ${LLVM_MAN_VERSION} is not the imported release\
    ${_LLVM_CONTRIB} (usr/src/contrib/CONTRIB)
.endif
LLVM_VERSION_MAJOR=	${LLVM_MAN_VERSION:C/\..*//}

# LLVM_DIST_LINKS entries are ALIAS:TARGET relative symbolic links.
LLVM_DIST_BINDIR=	/usr/sdk/bin
LLVM_DIST_BIN.llvm=	llc llvm-ar llvm-as llvm-cov llvm-cxxfilt \
			llvm-dis llvm-dwarfdump llvm-link llvm-mc llvm-nm \
			llvm-objcopy llvm-objdump llvm-profdata llvm-readobj \
			llvm-size llvm-strings llvm-symbolizer opt
LLVM_DIST_LINKS.llvm=	llvm-addr2line:llvm-symbolizer \
			llvm-ranlib:llvm-ar llvm-readelf:llvm-readobj \
			llvm-strip:llvm-objcopy
LLVM_DIST_BIN.clang=	clang-${LLVM_VERSION_MAJOR}
LLVM_DIST_LINKS.clang=	clang:clang-${LLVM_VERSION_MAJOR} \
			clang++:clang-${LLVM_VERSION_MAJOR} \
			clang-cpp:clang-${LLVM_VERSION_MAJOR}
LLVM_DIST_BIN.lld=	lld
LLVM_DIST_LINKS.lld=	ld.lld:lld
LLVM_DIST_RESDIR=	/usr/sdk/lib/clang/${LLVM_VERSION_MAJOR}/include
MANDIR=			/usr/sdk/share/man

LLVM_MAN_RST=		clang/docs/CommandGuide/clang.rst
.for p in llc llvm-addr2line llvm-ar llvm-as llvm-cov llvm-cxxfilt \
    llvm-dis llvm-dwarfdump llvm-link llvm-mc llvm-nm llvm-objcopy \
    llvm-objdump llvm-profdata llvm-ranlib llvm-readelf llvm-readobj \
    llvm-size llvm-strings llvm-strip llvm-symbolizer opt
LLVM_MAN_RST+=		llvm/docs/CommandGuide/${p}.rst
.endfor
LLVM_MAN_PAGES=		lld/docs/ld.lld.1
LLVM_MAN_LINKS=		clang++.1:clang.1 clang-cpp.1:clang.1
LLVM_MAN_DEPS:=		${.PARSEDIR:tA}/Makefile

.include "${.PARSEDIR}/llvm.man.mk"

_LLVM_CMDS=	${LLVM_DIST_BIN.llvm} ${LLVM_DIST_LINKS.llvm:C/:.*//} \
		${LLVM_DIST_LINKS.clang:C/:.*//} ${LLVM_DIST_LINKS.lld:C/:.*//}
_LLVM_PAGES=	${LLVM_MAN_RST:T:R} ${LLVM_MAN_PAGES:T:R} \
		${LLVM_MAN_LINKS:C/:.*//:R}
.if ${_LLVM_CMDS:O} != ${_LLVM_PAGES:O}
.error the manual pages (${_LLVM_PAGES:O}) are not those of the\
    distributed commands (${_LLVM_CMDS:O})
.endif

all install: target-check
man: llvm-man
install-man: llvm-install-man

.PHONY: all install man install-man
