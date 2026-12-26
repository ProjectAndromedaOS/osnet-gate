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
# clean removes the build products only; the host checks, the records and
# the configuration headers stay.  It first requires OBJDIR/config/vars,
# so it never runs on a directory this build did not set up.
#
# test runs the suites of tests/ on OBJDIR and TOOLDIR, which must hold a
# built and installed toolchain; it builds nothing.  The toolchain suite
# runs before the compiler suite, which relinks programs of OBJDIR that
# the toolchain suite requires to match their installed copies.  The
# suites read the "--- target ---" lines of verbosity 2, and take the
# configuration from the environment without the make state and the
# BUILDINFO of this make.  Their work directories are below a new
# directory in TMPDIR.  After a signal, no further suite runs.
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

test:
	@for f in ${OBJDIR}/config/vars ${OBJDIR}/config/build \
	    ${INSTALL_FILES}; do \
		[ -e "$$f" ] || { echo "test: $$f does not exist: the" \
		    "suites need a built and installed toolchain" \
		    "(build.sh tools=llvm)" >&2; exit 1; }; \
	done
	@trap 'exit 129' HUP; trap 'exit 130' INT; trap 'exit 143' TERM; \
	w=`mktemp -d "$${TMPDIR:-/tmp}/llvm-tests.XXXXXX"` || exit 1; \
	echo "test: work directories in $$w"; \
	unset MAKEFLAGS MAKELEVEL BUILDINFO; \
	NBM_FLAGS=MAKEVERBOSE=2; export NBM_FLAGS; \
	t=${LLVM_TOOLS}/tests j="-j ${MAKE_JOBS}" st=0; \
	${HOST_SH} $$t/run-tests.sh $$j -p $$w/policy || st=1; \
	${HOST_SH} $$t/toolchain-tests.sh $$j ${OBJDIR} $$w/toolchain || st=1; \
	${HOST_SH} $$t/compiler-tests.sh $$j ${OBJDIR} $$w/compiler || st=1; \
	${HOST_SH} $$t/run-tests.sh $$j -r ${OBJDIR} $$w/build-system || \
	    st=1; \
	exit $$st

.PHONY: all config bootstrap bootstrap-min tables-min llvm-tblgen \
    clang-tblgen tblgen tables-llvm tables-clang tables compiler toolchain \
    install clean test ${_GROUPS:O:u} ${_PHONY_COMPONENTS}
