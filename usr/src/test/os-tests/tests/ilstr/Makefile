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

PROGS = \
	ilstr_basic

PROGS64 = $(PROGS:%=%.64)

COMOBJS = ilstr.o
COMOBJS64 = $(COMOBJS:.o=.64.o)

ROOTOPTDIR = $(ROOT)/opt/os-tests/tests
ROOTOPTILSTR = $(ROOTOPTDIR)/ilstr
ROOTOPTPROGS = $(PROGS64:%=$(ROOTOPTILSTR)/%)

include $(SRC)/cmd/Makefile.cmd
include $(SRC)/cmd/Makefile.ctf

LDLIBS += -lumem

CTF_MODE = link

CSTD = $(CSTD_GNU17)

.KEEP_STATE:

all: $(PROGS64)

install: $(ROOTOPTPROGS)

clean:
	$(RM) $(COMOBJS64)

$(ROOTOPTPROGS): $(PROGS64) $(ROOTOPTILSTR)

$(ROOTOPTDIR):
	$(INS.dir)

$(ROOTOPTILSTR): $(ROOTOPTDIR)
	$(INS.dir)

$(ROOTOPTILSTR)/%: %
	$(INS.file)

%.64: %.c $(COMOBJS64)
	$(LINK.c) -o $@ $^ $(LDLIBS)
	$(POST_PROCESS)

%.64.o: $(SRC)/common/ilstr/%.c
	$(COMPILE.c) $< -o $@
	$(POST_PROCESS_O)

clobber: clean
	$(RM) $(PROGS64)

FRC:
