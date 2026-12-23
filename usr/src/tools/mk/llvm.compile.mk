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
# llvm.compile.mk: C and C++ compilation of the components.
#
# Required inputs: LLVM_COMPONENTS and, for each component C of a kind
# other than "headers" (components/*.mk):
#   KIND.C        library (static archive, llvm.lib.mk), objects (object
#                 set linked directly into programs, as a CMake OBJECT
#                 library) or program (llvm.prog.mk)
#   DIR.C         source directory, relative to LLVM_SRC
# Optional inputs, for each component C:
#   SRCS.C        C++ (or C) sources, relative to DIR.C
#   CSRCS.C       C sources, relative to LLVM_SRC, compiled with CDEFS.C
#   CDEFS.C       extra preprocessor flags of CSRCS.C
#   GSRCS.C       C++ sources relative to GENDIR, written by llvm.config.mk
#   SRCFLAGS.C.S  extra compiler flags of source S of SRCS.C (the CMake
#                 COMPILE_OPTIONS source property)
#   INCLUDES.C    the complete include directory list; without it the
#                 defaults are GENDIR/<binary dir of DIR.C>, LLVM_SRC/DIR.C,
#                 the project directories (clang/, lld/: source before
#                 binary, as include_directories(BEFORE) orders them) and
#                 CPPFLAGS_BASE
#   CPPFLAGS.C    extra preprocessor flags of the component
#   DEFS.C        compile definitions the CMake target adds (-D flags)
#   NEEDS.C       CMake TableGen targets whose outputs must exist before
#                 any object of C is compiled (CMake DEPENDS)
#   OBJECTS.C     object components linked into C (program)
#   LIBS.C        archives linked into C, in link order (program); for a
#                 library, the libraries it is linked with
# Outputs:
#   OBJS.C        the objects of C
#   CPPFLAGS_ALL.C  the preprocessor flags of C
#   READY_TABLES.C  the TableGen outputs the objects of C are ordered
#                 after (see below)
#   rules: OBJDIR/obj/<source without .cpp or .c>.o for each source
#   (OBJDIR/obj/gen/... for GSRCS) and the flag record of each component
#
# Non-obvious decisions:
# - Flag records.  OBJDIR/config/flags/C holds the effective flags of C
#   and is rewritten only when they change; the objects of C depend on it,
#   so a flag change rebuilds the objects of that component alone.  The
#   record is written by OBJDIR/config/flags/C.chk, which depends on the
#   build record and the input record (llvm.config.mk), the descriptions
#   and the rules files.  The input record holds HOST_CPPFLAGS, which
#   enters every flag record but not the build record: a changed option is
#   seen through it.  The record itself has no commands, so an unchanged
#   record keeps its time and the objects stay up to date (bmake re-reads
#   the time of a target after making it).
#   The record is marked .MAKE: under make -n bmake then reads its time
#   too, instead of taking it as new, so a dry run lists the objects of a
#   component only when they are out of date.  (A dry run cannot know
#   whether a record that would be rewritten changes: it lists the .chk
#   target, not the objects behind it.)
# - Ordering after generated headers.  READY_TABLES.C is the set of
#   TableGen outputs of the transitive NEEDS of C (its own and those of its
#   OBJECTS and LIBS, as CMake orders a target after the dependencies of
#   what it links).  An object without a dependency file (never built, or
#   built by an interrupted run) depends on READY_TABLES.C and on the
#   configuration files (LLVM_CONFIG_FILES, llvm.config.mk), so a
#   parallel build never compiles it before a table or configuration
#   header it may include; once built, its dependency file names the
#   files it really includes, and it no longer depends on the others.
# - Dependency files.  The compiler writes OBJ.d (-MD -MP); they are read
#   with .dinclude, which ignores sources that no longer exist.
# - Each object is built by one rule: a source listed for two components
#   is an error of the descriptions.
#

.for c in ${LLVM_COMPONENTS}
.if empty(KIND.${c}:U:Mlibrary) && empty(KIND.${c}:U:Mobjects) && \
    empty(KIND.${c}:U:Mprogram) && empty(KIND.${c}:U:Mheaders)
.error component ${c}: unknown KIND "${KIND.${c}:U}"
.endif
.if ${KIND.${c}} != "headers"
_COMPILED+=	${c}
.endif
.endfor

# Transitive NEEDS: a fixed point over OBJECTS and LIBS, which converges
# in at most the depth of the component graph (the descriptions list only
# components, so the bound below is far above it).
.for c in ${_COMPILED}
_ALLNEEDS.${c}:=	${NEEDS.${c}:U:O:u}
.endfor
_NEEDS_SIG:=
.for pass in ${:U:range=64}
.if !defined(_NEEDS_DONE)
.for c in ${_COMPILED}
_ALLNEEDS.${c}:=	${_ALLNEEDS.${c}} \
			${OBJECTS.${c}:U:@l@${_ALLNEEDS.${l}:U}@} \
			${LIBS.${c}:U:@l@${_ALLNEEDS.${l}:U}@}
_ALLNEEDS.${c}:=	${_ALLNEEDS.${c}:O:u}
.endfor
_NEEDS_NEW:=	${_COMPILED:@c@${c}=${_ALLNEEDS.${c}:ts,}@}
.if "${_NEEDS_NEW}" == "${_NEEDS_SIG}"
_NEEDS_DONE=	${pass}
.endif
_NEEDS_SIG:=	${_NEEDS_NEW}
.endif
.endfor
.if !defined(_NEEDS_DONE)
.error the transitive NEEDS do not converge
.endif

.for c in ${_COMPILED}
_BINDIR.${c}:=	${DIR.${c}:S,^llvm/,,:S,^llvm$,,}
_BINDIR.${c}:=	${_BINDIR.${c}:S,^clang/,tools/clang/,}
_BINDIR.${c}:=	${_BINDIR.${c}:S,^lld/,tools/lld/,}
.if !empty(INCLUDES.${c}:U)
CPPFLAGS_ALL.${c}=	${INCLUDES.${c}:@i@-I${i}@} ${DEFS} ${HOST_CPPFLAGS}
.else
CPPFLAGS_ALL.${c}=	-I${GENDIR}/${_BINDIR.${c}} -I${LLVM_SRC}/${DIR.${c}}
.if !empty(DIR.${c}:Mclang/*)
CPPFLAGS_ALL.${c}+=	-I${LLVM_SRC}/clang/include\
			-I${GENDIR}/tools/clang/include
.elif !empty(DIR.${c}:Mlld/*)
CPPFLAGS_ALL.${c}+=	-I${LLVM_SRC}/lld/include\
			-I${GENDIR}/tools/lld/include
.endif
CPPFLAGS_ALL.${c}+=	${CPPFLAGS_BASE}
.endif
CPPFLAGS_ALL.${c}+=	${CPPFLAGS.${c}:U} ${DEFS.${c}:U}

OBJS.${c}=	${SRCS.${c}:U:@s@${OBJDIR}/obj/${DIR.${c}}/${s:R}.o@} \
		${CSRCS.${c}:U:@s@${OBJDIR}/obj/${s:R}.o@} \
		${GSRCS.${c}:U:@s@${OBJDIR}/obj/gen/${s:R}.o@}
_ALLOBJS+=	${OBJS.${c}}

# The flag record (see above).
_FLAGREC.${c}=	cppflags: ${CPPFLAGS_ALL.${c}}
.if !empty(CDEFS.${c}:U)
_FLAGREC.${c}+=	; cdefs: ${CDEFS.${c}}
.endif
.for s in ${SRCS.${c}:U}
.if !empty(SRCFLAGS.${c}.${s}:U)
_FLAGREC.${c}+=	; ${s}: ${SRCFLAGS.${c}.${s}}
.endif
.endfor
${OBJDIR}/config/flags/${c}.chk: ${OBJDIR}/config/build \
    ${OBJDIR}/config/inputs ${LLVM_DESCRIPTIONS} ${LLVM_RULES}
	@mkdir -p ${.TARGET:H}
	@printf '%s\n' ${_FLAGREC.${c}:Q} > ${.TARGET:R}.tmp; \
	if cmp -s ${.TARGET:R}.tmp ${.TARGET:R}; then \
		rm -f ${.TARGET:R}.tmp; \
	else \
		mv ${.TARGET:R}.tmp ${.TARGET:R}; \
	fi; \
	touch ${.TARGET}
${OBJDIR}/config/flags/${c}: ${OBJDIR}/config/flags/${c}.chk .MAKE

READY_TABLES.${c}=	${_ALLNEEDS.${c}:@t@${TBLGEN_OUTPUTS.${t}:U}@}
_PRE.${c}=	${OBJDIR}/config/build ${OBJDIR}/config/flags/${c}

.for s in ${SRCS.${c}:U}
.if ${s:M*.c} != ""
${OBJDIR}/obj/${DIR.${c}}/${s:R}.o: ${LLVM_SRC}/${DIR.${c}}/${s} ${_PRE.${c}}
	@mkdir -p ${.TARGET:H}
	${LAUNCH} ${HOST_CC} ${CFLAGS_ALL} ${CPPFLAGS_ALL.${c}} \
	    ${SRCFLAGS.${c}.${s}:U} ${DEPFLAGS} -MF ${.TARGET}.d \
	    -MT ${.TARGET} -c ${LLVM_SRC}/${DIR.${c}}/${s} -o ${.TARGET}
.else
${OBJDIR}/obj/${DIR.${c}}/${s:R}.o: ${LLVM_SRC}/${DIR.${c}}/${s} ${_PRE.${c}}
	@mkdir -p ${.TARGET:H}
	${LAUNCH} ${HOST_CXX} ${CXXFLAGS_ALL} ${CPPFLAGS_ALL.${c}} \
	    ${SRCFLAGS.${c}.${s}:U} ${DEPFLAGS} -MF ${.TARGET}.d \
	    -MT ${.TARGET} -c ${LLVM_SRC}/${DIR.${c}}/${s} -o ${.TARGET}
.endif
.endfor
.for s in ${CSRCS.${c}:U}
${OBJDIR}/obj/${s:R}.o: ${LLVM_SRC}/${s} ${_PRE.${c}}
	@mkdir -p ${.TARGET:H}
	${LAUNCH} ${HOST_CC} ${CFLAGS_ALL} ${CPPFLAGS_ALL.${c}} \
	    ${CDEFS.${c}:U} ${DEPFLAGS} -MF ${.TARGET}.d -MT ${.TARGET} \
	    -c ${LLVM_SRC}/${s} -o ${.TARGET}
.endfor
.for s in ${GSRCS.${c}:U}
${OBJDIR}/obj/gen/${s:R}.o: ${GENDIR}/${s} ${_PRE.${c}}
	@mkdir -p ${.TARGET:H}
	${LAUNCH} ${HOST_CXX} ${CXXFLAGS_ALL} ${CPPFLAGS_ALL.${c}} \
	    ${DEPFLAGS} -MF ${.TARGET}.d -MT ${.TARGET} \
	    -c ${GENDIR}/${s} -o ${.TARGET}
.endfor
.endfor

.if ${_ALLOBJS:[#]} != ${_ALLOBJS:O:u:[#]}
_DUPOBJS!=	printf '%s\n' ${_ALLOBJS} | sort | uniq -d | tr '\n' ' '
.error objects built twice: ${_DUPOBJS}
.endif

.for o in ${_ALLOBJS}
.dinclude "${o}.d"
.endfor

# The ordering after generated headers (see above).
.for c in ${_COMPILED}
.for o in ${OBJS.${c}}
.if !exists(${o}.d)
${o}: ${READY_TABLES.${c}} ${LLVM_CONFIG_FILES}
.endif
.endfor
.endfor
