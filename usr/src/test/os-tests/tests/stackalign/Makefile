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
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
# Copyright 2020 Oxide Computer Company
# Copyright 2021 Tintri by DDN, Inc. All rights reserved.
#

PROGS = stackalign

PROGS64 = $(PROGS:%=%.64)

OBJS = $(PROGS64:%=%.o)
$(INTEL_BLD)OBJS += stack_amd64.o

ROOTOPTDIR = $(ROOT)/opt/os-tests/tests
ROOTOPTSTACK = $(ROOTOPTDIR)/stackalign
ROOTOPTPROGS = $(PROGS64:%=$(ROOTOPTSTACK)/%)

include $(SRC)/cmd/Makefile.cmd

ASFLAGS += -D_ASM
CFLAGS += -D_REENTRANT
$(INTEL_BLD)LDFLAGS += -Wl,-zinitarray=get_stack_at_init

.KEEP_STATE:

all: $(PROGS64)

install: $(ROOTOPTPROGS)

clean:
	-$(RM) $(OBJS)

$(ROOTOPTPROGS): $(PROGS64) $(ROOTOPTSTACK)

$(ROOTOPTDIR):
	$(INS.dir)

$(ROOTOPTSTACK): $(ROOTOPTDIR)
	$(INS.dir)

$(ROOTOPTSTACK)/%: %
	$(INS.file)

%.64.o: %.c
	$(COMPILE.c) $< -o $@

stack_$(MACH64).o: stack_$(MACH64).S
	$(COMPILE.s) $< -o $@

%.64: %.64.o stack_$(MACH64).o
	$(LINK.c) -o $@ $^ $(LDLIBS)
	$(POST_PROCESS)

clobber: clean
	$(RM) $(PROGS64)

FRC:
