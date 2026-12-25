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
# usr/src/cmd/llvm: LLVM, Clang and LLD for the target, the native
# toolchain of the developer/llvm, developer/llvm/clang and
# developer/llvm/lld packages.  It is separate from the host toolchain of
# usr/src/tools/llvm, which installs into TOOLDIR and is never
# distributed; both build from the imported tree usr/src/contrib/llvm.
#
#   build.sh build=cmd/llvm install=cmd/llvm
#
# Target construction is not available yet (sunos.target.mk): build.sh
# refuses both operations before a build number is taken, and all and
# install fail with the reason.  The compilation rules come with the
# target toolchain work.  What this file maintains now:
#   - the distribution inventory below (LLVM_DIST_*), which the package
#     manifests usr/src/pkg/manifests/developer-llvm*.p5m follow;
#   - the manual pages (llvm.man.mk, the rules of this component, in this
#     directory): "man" converts the command guides into the object
#     directory, "install-man" installs them into
#     ${DESTDIR}/usr/sdk/share/man/man1; neither needs the target
#     toolchain.
#
# Inventory decisions:
#   - The toolchain is part of the SDK and is installed into its
#     hierarchy, /usr/sdk (LLVM_DIST_BINDIR, LLVM_DIST_RESDIR, MANDIR);
#     nothing is installed below /usr/bin, /usr/lib or /usr/share/man.
#   - The programs and the aliases are those of the host toolchain
#     (usr/src/tools/llvm/components), installed into /usr/sdk/bin under
#     their LLVM names, except the driver names for other object formats
#     (clang-cl, llvm-lib, llvm-dlltool: COFF; llvm-otool,
#     llvm-install-name-tool, llvm-bitcode-strip: Mach-O;
#     llvm-extract-bundle-entry: offload bundles), which the ELF target
#     does not use.  clang-23 is the executable, clang, clang++ and
#     clang-cpp link to it; ld.lld links to lld, and ld, the canonical
#     linker command of Andromeda, links to ld.lld: LLD is the official
#     linker.  No program is installed as cc, ar or another system
#     name.
#   - The resource headers of clang go to
#     /usr/sdk/lib/clang/MAJOR/include, where clang looks for them from
#     /usr/sdk/bin (BINDIR/../lib/clang/MAJOR, its default resource
#     directory), except unwind.h: the resource directory is searched
#     before /usr/sdk/include, and the one public unwind.h of the SDK
#     is LLVM libunwind's, /usr/sdk/include/unwind.h (usr/src/lib/libunwind).
#   - No runtime library (libc++, libc++abi, libunwind, compiler-rt) is
#     distributed by this component: libc++, libc++abi and libunwind are
#     operating system libraries, built by usr/src/lib/libcxx,
#     usr/src/lib/libcxxabi and usr/src/lib/libunwind.
#   - Manual pages: one per distributed command that has a command
#     guide; clang++.1 and clang-cpp.1 link to clang.1, which documents
#     them; ld.lld.1 is LLD's own page, and ld.1 links to it.
#

.include <sunos.obj.mk>
.include <sunos.target.mk>

LLVM_SRC:=	${_SRC_TOP_}/contrib/llvm

# The imported release; must equal Version of [llvm] in
# usr/src/contrib/CONTRIB.  The page date is the commit date of that
# release (llvmorg-23.1.8, 8bd1f7f0e771, 2026-12-15).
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

# The distribution, by package: executables, then aliases (ALIAS:TARGET,
# relative symbolic links in LLVM_DIST_BINDIR).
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
LLVM_DIST_LINKS.lld=	ld.lld:lld ld:ld.lld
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
LLVM_MAN_LINKS=		clang++.1:clang.1 clang-cpp.1:clang.1 ld.1:ld.lld.1
LLVM_MAN_DEPS:=		${.PARSEDIR:tA}/Makefile

.include "${.PARSEDIR}/llvm.man.mk"

# Every distributed command has a manual page, and every page documents
# a distributed command.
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
