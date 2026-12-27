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
# Copyright 2008 Sun Microsystems, Inc.  All rights reserved.
# Use is subject to license terms.
#
# Copyright 2019 OmniOS Community Edition (OmniOSce) Association.
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

PROG=		m4

include		../../../Makefile.cmd

COBJS=		m4.o  m4ext.o  m4macs.o

YOBJS=		m4objs/m4y.o

OBJS=		$(COBJS:%=m4objs/%) $(YOBJS)

YBLTSRCS=	../common/m4y.c
BLTSRCS=	$(YBLTSRCS)

YSRCS=		$(COBJS:%.o=../common/%.c) $(YBLTSRCS)
SRCS=		$(COBJS:%.o=../common/%.c) $(BLTSRCS)

INCLIST=	-I../common
DEFLIST=	-DELF
CPPFLAGS=	$(INCLIST) $(DEFLIST) $(CPPFLAGS.master)
CFLAGS +=	$(CCVERBOSE)
CSTD=	$(CSTD_GNU99)

CERRWARN +=	-_gcc=-Wno-parentheses
CERRWARN +=	$(CNOWARN_UNINIT)

# because of labels from yacc
m4objs/m4y.o := CERRWARN += -_gcc=-Wno-unused-label

CLEANFILES +=	$(BLTSRCS)

m4objs/%.o: ../common/%.c
		$(COMPILE.c) -o $@ $<

.KEEP_STATE:

all:		$(PROG)

$(PROG):	$(OBJS)
		$(LINK.c) $(OBJS) -o $@ $(LDLIBS)
		$(POST_PROCESS)

$(OBJS):	m4objs

m4objs:
		-@mkdir -p $@

install:	all $(ROOTPROG) $(ROOTCCSBINLINK)

clean:
		$(RM) $(OBJS) $(CLEANFILES)

include		../../../Makefile.targ
