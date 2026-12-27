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
# sys.mk: system makefile of make(1) in the Andromeda SDK.
#
# It provides the default rules of POSIX make(1) with the SDK toolchain.
# Every variable is assigned with ?=: values from the command line, the
# environment or the makefile take precedence.  It refers to no directory
# of the OS/NET source tree or of a build, so that it works on any
# Andromeda system with the SDK.
#

.SUFFIXES:
.SUFFIXES: .o .c .cc .cpp .cxx .C .s .S .y .l .a .sh

CC?=		/usr/sdk/bin/clang
CFLAGS?=	-O2
CXX?=		/usr/sdk/bin/clang++
CXXFLAGS?=	${CFLAGS}
CPP?=		/usr/sdk/bin/clang-cpp
CPPFLAGS?=
AFLAGS?=
LD?=		/usr/sdk/bin/ld
LDFLAGS?=
LDLIBS?=
AR?=		/usr/sdk/bin/llvm-ar
ARFLAGS?=	-rv
LEX?=		/usr/sdk/bin/lex
LFLAGS?=
YACC?=		/usr/sdk/bin/yacc
YFLAGS?=

.c:
	${CC} ${CFLAGS} ${CPPFLAGS} ${LDFLAGS} -o ${.TARGET} ${.IMPSRC} \
	    ${LDLIBS}
.cc .cpp .cxx .C:
	${CXX} ${CXXFLAGS} ${CPPFLAGS} ${LDFLAGS} -o ${.TARGET} ${.IMPSRC} \
	    ${LDLIBS}
.sh:
	rm -f ${.TARGET}
	cp ${.IMPSRC} ${.TARGET}
	chmod a+x ${.TARGET}

.c.o:
	${CC} ${CFLAGS} ${CPPFLAGS} -c ${.IMPSRC}
.cc.o .cpp.o .cxx.o .C.o:
	${CXX} ${CXXFLAGS} ${CPPFLAGS} -c ${.IMPSRC}
.s.o .S.o:
	${CC} ${AFLAGS} ${CPPFLAGS} -c ${.IMPSRC}

.c.a:
	${CC} ${CFLAGS} ${CPPFLAGS} -c ${.IMPSRC}
	${AR} ${ARFLAGS} ${.TARGET} ${.PREFIX}.o
	rm -f ${.PREFIX}.o

.l.c:
	${LEX} ${LFLAGS} ${.IMPSRC}
	mv lex.yy.c ${.TARGET}
.y.c:
	${YACC} ${YFLAGS} ${.IMPSRC}
	mv y.tab.c ${.TARGET}
.l.o:
	${LEX} ${LFLAGS} ${.IMPSRC}
	${CC} ${CFLAGS} ${CPPFLAGS} -c lex.yy.c
	rm -f lex.yy.c
	mv lex.yy.o ${.TARGET}
.y.o:
	${YACC} ${YFLAGS} ${.IMPSRC}
	${CC} ${CFLAGS} ${CPPFLAGS} -c y.tab.c
	rm -f y.tab.c
	mv y.tab.o ${.TARGET}
