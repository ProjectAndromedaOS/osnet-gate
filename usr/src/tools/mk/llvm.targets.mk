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
# llvm.targets.mk: the public targets of the LLVM host build.
#
# Required inputs: the outputs of the other rules files (PRODUCTS.C,
# PROG.C, TABLES.G, RESOURCE_HEADERS, LLVM_CONFIG_PRODUCTS, INSTALL_FILES,
# the CLEANFILES lists), the GROUP.C of the descriptions and
# COMPONENTS.compiler.
#
# Targets (all phony):
#   all            bootstrap and compiler (the default)
#   config         the host checks, the build record and the
#                  configuration headers (llvm.config.mk); every other
#                  target depends on it
#   bootstrap      tblgen and tables
#   bootstrap-min  llvm-min-tblgen;  tables-min: the tables it generates
#   llvm-tblgen clang-tblgen   the generators;  tblgen: all three
#   tables-llvm tables-clang tables   the tables of llvm-tblgen, of
#                  clang-tblgen, of every generator
#   compiler       the programs (with their aliases) and the resource
#                  headers of COMPONENTS.compiler: clang, clang++, ...
#   C              for each component C with a GROUP: its products
#   G              for each GROUP G (lld, utilities): its products; a
#                  group named after its only component is that target
#   toolchain      bootstrap, compiler and every group
#   install        the toolchain installed into TOOLDIR: its programs,
#                  their aliases and the resource headers
#                  (llvm.install.mk)
#   clean          removes the build products only: objects, dependency
#                  files, archives, stamps, TableGen outputs, executables,
#                  aliases and resource headers; the host checks, the
#                  records and the configuration headers stay.  It first
#                  requires OBJDIR/config/vars, so it never runs on a
#                  directory this build did not set up.  No other target
#                  removes anything.
#   obj, print-objdir   sunos.obj.mk
#
# The descriptions, the rules files and the options are read at every
# run: a change takes effect without any separate configuration step.
#

all: config bootstrap compiler
config: ${LLVM_CONFIG_PRODUCTS}
bootstrap: config tblgen tables
bootstrap-min: config ${PROG.llvm-min-tblgen}
tables-min: config ${TABLES.llvm-min-tblgen}
llvm-tblgen: config ${PROG.llvm-tblgen}
clang-tblgen: config ${PROG.clang-tblgen}
tblgen: config ${PROG.llvm-min-tblgen} ${PROG.llvm-tblgen} \
    ${PROG.clang-tblgen}
tables-llvm: config ${TABLES.llvm-tblgen}
tables-clang: config ${TABLES.clang-tblgen}
tables: tables-min tables-llvm tables-clang

.for c in ${COMPONENTS.compiler}
.if ${KIND.${c}} == "program"
compiler: ${PRODUCTS.${c}}
.elif ${KIND.${c}} == "headers"
compiler: ${RESOURCE_HEADERS}
.endif
.endfor
compiler: config

.for c in ${LLVM_COMPONENTS}
.if !empty(GROUP.${c}:U)
${c}: config ${PRODUCTS.${c}}
_GROUPS+=		${GROUP.${c}}
_MEMBERS.${GROUP.${c}}+=	${c}
_PHONY_COMPONENTS+=	${c}
.endif
.endfor
.for g in ${_GROUPS:O:u}
.if defined(KIND.${g})
.if ${_MEMBERS.${g}} != ${g}
.error group ${g} is a component
.endif
.else
${g}: config ${_MEMBERS.${g}}
.endif
toolchain: ${g}
.endfor
toolchain: config bootstrap compiler
install: config ${INSTALL_FILES}

CLEANFILES=	${LIB_CLEANFILES} ${PROG_CLEANFILES} ${TBLGEN_CLEANFILES} \
		${RESOURCE_HEADERS}
clean:
	test -f ${OBJDIR}/config/vars
	cd ${OBJDIR} && rm -rf obj lib tblgen
	rm -f ${CLEANFILES}

.PHONY: all config bootstrap bootstrap-min tables-min llvm-tblgen \
    clang-tblgen tblgen tables-llvm tables-clang tables compiler toolchain \
    install clean ${_GROUPS:O:u} ${_PHONY_COMPONENTS}
