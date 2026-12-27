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
	hexdump_basic

DATAFILES = \
	_input		\
	addr1		\
	addr2		\
	address		\
	address+header	\
	align1		\
	ascii		\
	basic		\
	dedup		\
	default		\
	doublespace	\
	group2		\
	group4		\
	group8		\
	header		\
	indent		\
	marker1		\
	narrow1		\
	narrow2		\
	wide1		\
	width12

PROGS64 = $(PROGS:%=%.64)

COMOBJS = hexdump.o ilstr.o
COMOBJS64 = $(COMOBJS:.o=.64.o)

ROOTOPTDIR = $(ROOT)/opt/os-tests/tests
ROOTOPTHEXDUMP = $(ROOTOPTDIR)/hexdump
ROOTOPTDATADIR = $(ROOTOPTHEXDUMP)/data
ROOTOPTPROGS = $(PROGS64:%=$(ROOTOPTHEXDUMP)/%)
ROOTOPTDATA = $(DATAFILES:%=$(ROOTOPTDATADIR)/%)

$(ROOTOPTDATA) := FILEMODE = 0444

include $(SRC)/cmd/Makefile.cmd
include $(SRC)/cmd/Makefile.ctf

LDLIBS += -lumem

CTF_MODE = link

CSTD = $(CSTD_GNU17)

.KEEP_STATE:

all: $(PROGS64)

install: $(ROOTOPTPROGS) $(ROOTOPTDATA)

clean:
	$(RM) $(COMOBJS64)

$(ROOTOPTPROGS): $(PROGS64) $(ROOTOPTHEXDUMP)

$(ROOTOPTDATA): $(ROOTOPTDATADIR)

$(ROOTOPTDIR):
	$(INS.dir)

$(ROOTOPTHEXDUMP): $(ROOTOPTDIR)
	$(INS.dir)

$(ROOTOPTDATADIR): $(ROOTOPTHEXDUMP)
	$(INS.dir)

$(ROOTOPTHEXDUMP)/%: %
	$(INS.file)

%.64: %.c $(COMOBJS64)
	$(LINK.c) -o $@ $^ $(LDLIBS)
	$(POST_PROCESS)

%.64.o: $(SRC)/common/hexdump/%.c
	$(COMPILE.c) $< -o $@
	$(POST_PROCESS_O)

%.64.o: $(SRC)/common/ilstr/%.c
	$(COMPILE.c) $< -o $@
	$(POST_PROCESS_O)

clobber: clean
	$(RM) $(PROGS64)

FRC:
