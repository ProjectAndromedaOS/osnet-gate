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
# llvm.headers.mk: the clang resource headers.
#
# Required inputs: LLVM_COMPONENTS; for each component C of KIND
# "headers" (clang-resource-headers, components/compiler.mk):
#   DIR.C        source directory of the headers, relative to LLVM_SRC
#   HDRS.C       headers of DIR.C, relative to it
#   GHDRS.C      generated headers, relative to GENDIR (TableGen outputs,
#                llvm.tablegen.mk)
#   RESDIR       the resource include directory (llvm.defs.mk): clang finds
#                it at ../lib/clang/MAJOR/include from its executable
# Outputs:
#   RESOURCE_HEADERS  every copied header
#   rules: RESDIR/H from DIR.C/H; RESDIR/H from GENDIR/tools/clang/lib/
#   Headers/H (CMake copy_header_to_output_dir)
#

.for c in ${LLVM_COMPONENTS}
.if ${KIND.${c}} == "headers"
.for h in ${HDRS.${c}:U}
RESOURCE_HEADERS+=	${RESDIR}/${h}
${RESDIR}/${h}: ${LLVM_SRC}/${DIR.${c}}/${h}
	@mkdir -p ${.TARGET:H}
	cp ${LLVM_SRC}/${DIR.${c}}/${h} ${.TARGET}.tmp && \
	    mv ${.TARGET}.tmp ${.TARGET}
.endfor
.for h in ${GHDRS.${c}:U}
RESOURCE_HEADERS+=	${RESDIR}/${h:S,^tools/clang/lib/Headers/,,}
${RESDIR}/${h:S,^tools/clang/lib/Headers/,,}: ${GENDIR}/${h}
	@mkdir -p ${.TARGET:H}
	cp ${GENDIR}/${h} ${.TARGET}.tmp && mv ${.TARGET}.tmp ${.TARGET}
.endfor
.endif
.endfor
