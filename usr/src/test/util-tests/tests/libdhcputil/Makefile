#
# This file and its contents are supplied under the terms of the
# Common Development and Distribution License ("CDDL"), version 1.0.
# You may only use this file in accordance with the terms of version
# 1.0 of the CDDL.
#
# A full copy of the text of the CDDL should have accompanied this
# source.  A copy of the CDDL is also available via the Internet at
# http://www.illumos.org/license/CDDL.
#

#
# Copyright 2026 Oxide Computer Company
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

include $(SRC)/Makefile.master

ROOTOPTPKG = $(ROOT)/opt/util-tests
TESTDIR = $(ROOTOPTPKG)/tests

SRCS = libdhcputil.c
PROG = libdhcputil

PROG64 = $(PROG:%=%.64)

OBJS64 = $(SRCS:%.c=%.64.o)

include $(SRC)/cmd/Makefile.cmd
include $(SRC)/cmd/Makefile.ctf
include $(SRC)/test/Makefile.com

CMDS = $(PROG64:%=$(TESTDIR)/%)
$(CMDS) := FILEMODE = 0555

CSTD = $(CSTD_GNU17)
CTF_MODE = link

LDLIBS += -ldhcputil
CFLAGS += -_gcc=-Wall -_gcc=-Wextra

all: $(PROG64)

install: all $(CMDS)

clobber: clean
	-$(RM) $(PROG64)

clean:
	-$(RM) $(OBJS64)

%.64.o: %.c
	$(COMPILE.c) -o $@ -c $<
	$(POST_PROCESS_O)

$(PROG64): $(OBJS64)
	$(LINK.c) $(OBJS64) -o $@ $(LDLIBS)
	$(POST_PROCESS)

$(CMDS): $(TESTDIR) $(PROG64)

$(TESTDIR):
	$(INS.dir)

$(TESTDIR)/%: %
	$(INS.file)
