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
# llvm.build.mk: the LLVM host build (BSD make).
#
# Included by usr/src/tools/llvm/Makefile, the entry point, after the
# shared configuration (usr/src/share/mk: sunos.own.mk, sunos.host.mk,
# sunos.obj.mk).  Run it, in that directory, with the make installed by
# usr/src/tools/bmake:
#
#   cd usr/src/tools/llvm
#   ${TOOLDIR}/bin/nbmake obj                 (once: the object directory)
#   ${TOOLDIR}/bin/nbmake [-j N] [target ...]
#
# with TOOLDIR, MAKECONF and MAKEOBJDIRPREFIX or MAKEOBJDIR in the
# environment or on the command line (README.md).
#
# Inputs: the shared configuration, the owner options (llvm.defs.mk) and
# the component descriptions LLVM_DESCRIPTIONS
# (usr/src/tools/llvm/components), read directly: a changed description
# or option takes effect at the next make run.
#
# The rules files, in usr/src/tools/mk (TOOLS_MK), in inclusion order:
#   llvm.defs.mk      options, directories, flags, common variables
#   llvm.config.mk    host checks, the build record, the configuration
#                     headers
#   llvm.tablegen.mk  TableGen invocations and their outputs
#   llvm.compile.mk   C and C++ compilation, flag records, ordering after
#                     the generated headers, dependency files
#   llvm.lib.mk       static archives (host libraries)
#   llvm.prog.mk      host programs and their aliases
#   llvm.headers.mk   the clang resource headers
#   llvm.install.mk   installation into TOOLDIR
#   llvm.targets.mk   the public targets and clean
# Each documents its interface.  Every rule names absolute paths below
# OBJDIR, GENDIR, LLVM_BINDIR and (install) TOOLDIR, so the build works
# from any working directory and never writes below LLVM_SRC or
# LLVM_TOOLS.
#

.include "${TOOLS_MK}/llvm.defs.mk"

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

.include "${TOOLS_MK}/llvm.config.mk"
.include "${TOOLS_MK}/llvm.tablegen.mk"
.include "${TOOLS_MK}/llvm.compile.mk"
.include "${TOOLS_MK}/llvm.lib.mk"
.include "${TOOLS_MK}/llvm.prog.mk"
.include "${TOOLS_MK}/llvm.headers.mk"
.include "${TOOLS_MK}/llvm.install.mk"
.include "${TOOLS_MK}/llvm.targets.mk"
