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
# llvm.build.mk: the LLVM host build.
#
# Every rule names absolute paths below OBJDIR, GENDIR, LLVM_BINDIR and
# (install) TOOLDIR, so the build works from any working directory and
# never writes below LLVM_SRC, LLVM_TOOLS or TOOLS_MK.
#

.include "${LLVM_TOOLS}/llvm.defs.mk"

# The component descriptions.  The bootstrap descriptions are written by
# hand; compiler.mk and toolchain.mk by andromeda/scripts/components.py,
# tablegen.mk by andromeda/scripts/tblgen_rules.py.
LLVM_DESCRIPTIONS=	${BOOTSTRAP_DESCRIPTIONS:@d@${_CD}/${d}.mk@} \
			${_CD}/compiler.mk ${_CD}/toolchain.mk \
			${_CD}/tablegen.mk
_CD=			${LLVM_TOOLS}/components
BOOTSTRAP_DESCRIPTIONS=	LLVMDemangle LLVMSupport LLVMTableGen \
			LLVMTableGenBasic LLVMTableGenCommon LLVMCodeGenTypes \
			clangSupport llvm-min-tblgen llvm-tblgen clang-tblgen
.for d in ${LLVM_DESCRIPTIONS}
.include "${d}"
.endfor

# Every component; COMPONENTS.compiler and COMPONENTS.toolchain also
# define the compiler and toolchain targets (llvm.targets.mk).
LLVM_COMPONENTS=	${COMPONENTS.bootstrap} ${COMPONENTS.compiler} \
			${COMPONENTS.toolchain}

.include "${LLVM_TOOLS}/llvm.config.mk"
.include "${LLVM_TOOLS}/llvm.tablegen.mk"
.include "${LLVM_TOOLS}/llvm.compile.mk"
.include "${LLVM_TOOLS}/llvm.lib.mk"
.include "${LLVM_TOOLS}/llvm.prog.mk"
.include "${LLVM_TOOLS}/llvm.headers.mk"
.include "${LLVM_TOOLS}/llvm.install.mk"
.include "${LLVM_TOOLS}/llvm.targets.mk"
