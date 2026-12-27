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

#
# Makefile for various libsocket tests.
#

PROGS = \
	getifaddrs_dl \
	inet6_opt \
	nametoindex

PROGS64 += $(PROGS:%=%.64)

ROOTOPTDIR = $(ROOT)/opt/os-tests/tests
ROOTOPTSOCK = $(ROOTOPTDIR)/libsocket
ROOTOPTPROGS = $(PROGS64:%=$(ROOTOPTSOCK)/%)

include $(SRC)/cmd/Makefile.cmd
include $(SRC)/cmd/Makefile.ctf

CPPFLAGS += -D_REENTRANT
CSTD = $(CSTD_GNU17)
CTF_MODE = link
LDLIBS += -lsocket

getifaddrs_dl.64 := LDLIBS += -ldladm -ldlpi

.KEEP_STATE:

all: $(PROGS64)

clobber: clean
	-$(RM) $(PROGS64)

clean:
	-$(RM) *.o.64

install: $(ROOTOPTSOCK) .WAIT $(ROOTOPTPROGS)

$(ROOTOPTSOCK): $(ROOTOPTTESTS)
	$(INS.dir)

$(ROOTOPTSOCK)/%: %
	$(INS.file)

%.o.64: %.c
	$(COMPILE.c) -o $@ -c $<
	$(POST_PROCESS_O)

%.64: %.o.64
	$(LINK.c) -o $@ $< $(LDLIBS)
	$(POST_PROCESS)
