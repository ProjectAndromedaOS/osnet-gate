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
# Copyright 2016 Joyent, Inc.
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

include $(SRC)/cmd/Makefile.cmd
include $(SRC)/test/Makefile.com

OBJECTS=util.o runtests.64.o acquire-lock.64.o

PROGS = \
	runtests \
	acquire-lock

CSTD = $(CSTD_GNU99)

SRCS = $(PROGS:%=%.c) $(UTILS:%.o=%.c)
PROGS64 = $(PROGS:%=%.64)

ROOTOPTDIR = $(ROOT)/opt/os-tests/tests/file-locking
ROOTOPTPROGS = \
	$(PROGS64:%=$(ROOTOPTDIR)/%)

.KEEP_STATE:

install: $(ROOTOPTPROGS)

all: $(PROGS64)

clean:
	-rm $(PROGS64)

$(ROOTOPTPROGS): $(PROGS64) $(ROOTOPTDIR)

$(ROOTOPTDIR):
	$(INS.dir)

$(ROOTOPTDIR)/%: %
	$(INS.file)

$(ROOTOPTDIR)/%: %.ksh
	$(INS.rename)

%.64.o: %.c
	$(COMPILE.c) $< -o $@

%.64: %.64.o util.64.o
	$(LINK.c) -o $@ $< util.64.o $(LDLIBS)
	$(POST_PROCESS)

clobber:
	$(RM) $(PROGS64)

FRC:
