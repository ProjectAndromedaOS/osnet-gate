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
# Copyright (c) 2018, Joyent, Inc.
# Copyright 2025 OmniOS Community Edition (OmniOSce) Association.
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>

PROG= ed

EDOBJ= ed.o compile.o
OBJS= $(EDOBJ)
SRCS= ./ed.c ../expr/compile.c

POFILES= $(EDOBJ:%.o=%.po)

include ../Makefile.cmd
include ../Makefile.ctf

CFLAGS += $(CCVERBOSE)
CERRWARN += -_gcc=-Wno-parentheses
CERRWARN += -_gcc=-Wno-unused-variable
CERRWARN += -_gcc=-Wno-unused-function
CERRWARN += $(CNOWARN_UNINIT)

CTF_MODE = link

# not linted
SMATCH=off

LDLIBS += -lmapmalloc -lgen -lcrypt_i
XGETFLAGS += -a -x ed.xcl

MAPFILE.INT =	../expr/mapfile-intf
LDFLAGS +=	$(MAPFILE.INT:%=-Wl,-M%)

POFILE= ed_cmd.po

%.po: ../expr/%.c
	$(COMPILE.cpp) $< > $*.c.i
	$(XGETTEXT) $(XGETFLAGS) $*.c.i
	$(MV) messages.po $@

.KEEP_STATE:

all:	$(PROG)

$(PROG): $(EDOBJ) $(MAPFILE.INT)
	$(LINK.c) $(EDOBJ) -o $@ $(LDLIBS)
	$(POST_PROCESS)

compile.o:	../expr/compile.c
	$(COMPILE.c) -o $@ ../expr/compile.c
	$(POST_PROCESS_O)

$(POFILE): $(POFILES)
	$(RM) $@
	cat $(POFILES) > $@

install: all $(ROOTPROG)
	$(RM) $(ROOTBIN)/red
	$(LN) $(ROOTBIN)/ed $(ROOTBIN)/red

clean:
	$(RM) $(OBJS) compile.c.i

include ../Makefile.targ
