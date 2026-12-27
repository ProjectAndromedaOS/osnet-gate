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
# Copyright 2025 Oxide Computer Company
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

PROGS = statvfs \
	syncfs

PROGS64 = $(PROGS:%=%.64)

OBJS64 = $(PROGS:%=%.64.o)

ROOTOPTDIR =	$(ROOT)/opt/os-tests/tests
ROOTOPTPROGS = \
		$(PROGS64:%=$(ROOTOPTDIR)/%)

include $(SRC)/cmd/Makefile.cmd
include $(SRC)/cmd/Makefile.ctf

CSTD = $(CSTD_GNU17)
CTF_MODE = link

statvfs.64	:= LDLIBS += -lsocket

syncfs.64	:= LDLIBS += -lsocket

.KEEP_STATE:

all: $(PROGS64)

install: $(ROOTOPTPROGS)

clean:
	$(RM) $(OBJS64)

$(PROGS64): $(OBJS64)

$(ROOTOPTPROGS): $(PROGS64) $(ROOTOPTDIR)

$(ROOTOPTDIR):
	$(INS.dir)

$(ROOTOPTDIR)/%: %
	$(INS.file)

%.64.o: %.c
	$(COMPILE.c) -o $@ $<
	$(POST_PROCESS_O)

%.64: %.64.o
	$(LINK.c) -o $@ $< $(LDLIBS)
	$(POST_PROCESS)

clobber: clean
	$(RM) $(PROGS64)

FRC:
