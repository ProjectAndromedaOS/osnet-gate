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
# Copyright (c) 2018, Joyent, Inc.
# Copyright 2026 Oxide Computer Company
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

include $(SRC)/Makefile.master

ROOTOPTPKG = $(ROOT)/opt/util-tests
TESTDIR = $(ROOTOPTPKG)/tests/

SRCS =	smbios.c \
	smbios_test_addinfo.c \
	smbios_test_bboard.c \
	smbios_test_boot.c \
	smbios_test_chassis.c \
	smbios_test_errors.c \
	smbios_test_extmemdevice.c \
	smbios_test_extport.c \
	smbios_test_extproc.c \
	smbios_test_fwinfo.c \
	smbios_test_memdevice.c \
	smbios_test_mgmtdev.c \
	smbios_test_proc.c \
	smbios_test_pinfo.c \
	smbios_test_slot.c \
	smbios_test_strings.c \
	smbios_test_strprop.c \
	smbios_test_system.c \
	smbios_test_tpm.c
PROGS = smbios

PROGS64 = $(PROGS:%=%.64)

OBJS64 = $(SRCS:%.c=%.64.o)

include $(SRC)/cmd/Makefile.cmd
include $(SRC)/cmd/Makefile.ctf
include $(SRC)/test/Makefile.com

CMDS = $(PROGS64:%=$(TESTDIR)/%)
$(CMDS) := FILEMODE = 0555
CSTD = $(CSTD_GNU17)
CTF_MODE = link

#
# Since this program uses quite a number of variables declared on the
# stack that are then written to by libsmbios, we opt to pay the cost
# of always have the stack protector on every function as an additional
# means of checking ourselves.
#
STACKPROTECT = all

LDLIBS += -lsmbios -lumem
CFLAGS += -_gcc=-Wall -_gcc=-Wextra

all: $(PROGS64)

install: all $(CMDS)

clobber: clean
	-$(RM) $(PROGS64)

clean:
	-$(RM) $(OBJS64)

$(CMDS): $(TESTDIR) $(PROGS64)

$(TESTDIR):
	$(INS.dir)

$(TESTDIR)/%: %
	$(INS.file)

%.64.o: %.c
	$(COMPILE.c) -o $@ $<
	$(POST_PROCESS_O)

$(PROGS64): $(OBJS64)
	$(LINK.c) -o $@ $(OBJS64) $(LDLIBS)
	$(POST_PROCESS)
