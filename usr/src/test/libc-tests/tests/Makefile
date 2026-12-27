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
# Copyright (c) 2012 by Delphix. All rights reserved.
# Copyright 2015 Garrett D'Amore <garrett@damore.org>
# Copyright 2019 Joyent, Inc.
# Copyright 2026 OmniOS Community Edition (OmniOSce) Association.
# Copyright 2023 Bill Sommerfeld <sommerfeld@alum.mit.edu>
# Copyright 2026 Oxide Computer Company
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

SUBDIRS = \
	catopen \
	clocklock \
	err \
	fexecve \
	fpround \
	i18n \
	newlocale \
	nl_langinfo \
	printf-intmax \
	priv_gettext \
	qsort \
	posix_spawn \
	random \
	regex \
	select \
	stdio \
	threads \
	wcsrtombs \
	wctype

PROGS = \
	aio_cancel \
	aligned_alloc \
	ascftime \
	asprintf-14933 \
	c11_threads \
	c11_tss \
	call_once \
	closefrom \
	crypt_bsdbf \
	dprintf \
	endian \
	env-7076 \
	fnmatch \
	getlocname \
	isatty \
	localeconv \
	memchr \
	memset_s \
	mutex_attr \
	mutex-16200 \
	posix_memalign \
	printf-15294 \
	printf-9511 \
	printf-altp \
	psignal-5097 \
	ptsname \
	quick_exit_order \
	quick_exit_status \
	set_constraint_handler_s \
	strcoll-strxfrm-6907 \
	stdbit \
	strerror \
	strtonum \
	strtox \
	swprintf-17781 \
	timespec_get \
	timespec_getres \
	wcslcat \
	wcslcpy \
	wcsftime \
	wcsftime_old \
	wcsncasecmp \
	wcsncasecmp-7344 \
	wcsncasecmp-7350 \
	uchar \
	utimes

SCRIPTS = \
	aligned_alloc \
	quick_exit \
	psignal

CPPFLAGS += -D_REENTRANT

PROGS64 = \
	$(PROGS:%=%.64) \
	printf-6961.64

aio_cancel.64 :=	CSTD=$(CSTD_GNU17)
aio_cancel.64 :=	LDLIBS += -lproc

aligned_alloc.64 :=	CSTD=$(CSTD_GNU17)
aligned_alloc.64 :=	LDLIBS += -lproc
posix_memalign.64 :=	LDLIBS += -lproc

asprintf-14933.64 :=	CSTD=$(CSTD_GNU17)

crypt_bsdbf.64 :=	CSTD=$(CSTD_GNU17)

dprintf.64 :=	CSTD=$(CSTD_GNU17)
dprintf.64 :=	CPPFLAGS += -D_XOPEN_SOURCE=700 -D__EXTENSIONS__

memset_s.64 :=	CPPFLAGS += -D__STDC_WANT_LIB_EXT1__=1
set_constraint_handler_s.64 := CPPFLAGS += -D__STDC_WANT_LIB_EXT1__=1

getlocname.64 := CSTD=$(CSTD_GNU17)

isatty.64 :=	CSTD=$(CSTD_GNU17)

localeconv.64 :=	CSTD=$(CSTD_GNU17)

mutex-16200.64 :=	LDLIBS += -lproc
mutex-16200.64 :=	CSTD=$(CSTD_GNU17)
mutex_attr.64 :=	CSTD=$(CSTD_GNU17)

ptsname.64 :=		LDLIBS += -lsocket

stdbit.64 :=	CSTD=$(CSTD_GNU17)

strtonum.64 :=		CSTD=$(CSTD_GNU17)

strtox.64 :=		CSTD=$(CSTD_GNU17)

timespec_get.64 :=	CSTD=$(CSTD_GNU17)
timespec_getres.64 :=	CSTD=$(CSTD_GNU17)

uchar.64 :=		CSTD=$(CSTD_GNU17)

wcsftime.64 :=		CSTD=$(CSTD_GNU17)

# This tests the XPG4 wcsftime(), so build it with XPG4-era C.
wcsftime_old.64 :=	CSTD=$(CSTD_GNU89)

wcslcat.64 :=		CSTD=$(CSTD_GNU17)
wcslcpy.64 :=		CSTD=$(CSTD_GNU17)

ROOTOPTDIR = $(ROOT)/opt/libc-tests/tests
ROOTOPTPROGS = \
	$(PROGS64:%=$(ROOTOPTDIR)/%) \
	$(SCRIPTS:%=$(ROOTOPTDIR)/%)

include $(SRC)/cmd/Makefile.cmd

all     :=      TARGET = all
install :=      TARGET = install
clean   :=      TARGET = clean
clobber :=      TARGET = clobber
lint    :=      TARGET = lint

.KEEP_STATE:

install: $(SUBDIRS) $(ROOTOPTPROGS)

all: $(SUBDIRS) $(PROGS64)

clean lint: $(SUBDIRS)

$(ROOTOPTPROGS): $(PROGS64) $(ROOTOPTDIR)

$(ROOTOPTDIR):
	$(INS.dir)

$(ROOTOPTDIR)/%: %
	$(INS.file)

$(ROOTOPTDIR)/%: %.ksh
	$(INS.rename)

%.64: %.c
	$(LINK.c) -o $@ $< $(LDLIBS)
	$(POST_PROCESS)

clobber: $(SUBDIRS)
	$(RM) $(PROGS64)

$(SUBDIRS): FRC
	@cd $@; pwd; $(MAKE) $(TARGET)

FRC:
