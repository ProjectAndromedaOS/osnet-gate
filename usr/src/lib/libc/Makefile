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
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
# Copyright (c) 1989, 2010, Oracle and/or its affiliates. All rights reserved.
#
# Copyright 2010 Nexenta Systems, Inc.  All rights reserved.
# Use is subject to license terms.
# Copyright 2019 OmniOS Community Edition (OmniOSce) Association.
# Copyright 2026 Oxide Computer Company
#

LIBBASENAME=	libc
LIBRARY=	$(LIBBASENAME:%=%.a)
VERS=		.1

# Note that we build libc_pic.a for the benefit of building
# ld.so.1, but we do not install it.  Only ld.so.1 needs it
# and it must be built in the same workspace as libc.
LIB_PIC= libc_pic.a

ROOTLIB=	$(ROOT)/usr/lib
ROOTFS_LIB=	$(ROOT)/lib

# include common library definitions
include ../Makefile.lib
include ../Makefile.rootfs

SUBDIRS=	$(MACH64)

LIBS =		$(DYNLIB)

ROOTLIBS=	$(ROOTLIB)/$(DYNLIB)
MACHLIBS=	$(MACH64)/$(DYNLIB)

# definitions for install_h target
BASEHDRS=	getxby_door.h
CHECKHDRS=	$(BASEHDRS:%.h=port/gen/%.check)
HDRS=		$(BASEHDRS)

CLOBBERFILES += THIRDPARTYLICENSE extract-copyright

# install rules for install_h target
$(ROOTHDRDIR)/%: port/gen/%
	$(INS.file)

$(ROOTLIB)/$(DYNLIB)	:=	FILEMODE = 755
$(ROOTFS_LIBDIR)/$(DYNLIB)	:=	FILEMODE = 755

.KEEP_STATE:

all:	all_h lib .WAIT THIRDPARTYLICENSE

THIRDPARTYLICENSE: extract-copyright
	$(RM) $@
	./extract-copyright . > $@

lib:	$(MACHLIBS) $(MACH64)/$(LIB_PIC)
	@if $(ELFDUMP) -r $(MACH64)/$(DYNLIB) | $(GREP) -w environ ; then \
		$(ECHO) "Error: Invalid reference to environ" ; \
		$(ECHO) "Error: See comments in port/gen/env_data.c" ; \
		exit 1; \
	fi

$(MACH64)/assym.h:
	@cd $(@D); $(MAKE) assym.h

install:	all			\
		inslib			\
		$(ROOTCOMPATLINKS)

inslib:	$(ROOTFS_LIBS) $(ROOTFS_LINKS)

install_h: all_h $(ROOTHDRS)

all_h:	$(MACH64)/assym.h

check:	$(CHECKHDRS)

$(MACH64)/$(LIB_PIC): FRC
	@cd $(MACH64); pwd; VERSION='$(VERSION)' $(MAKE) $(LIB_PIC)

all	:=	TARGET= all
install	:=	TARGET= install
clean	:=	TARGET= clean
clobber	:=	TARGET= clobber

.PARALLEL:	$(SUBDIRS)

$(SUBDIRS): FRC
	@cd $@; pwd; VERSION='$(VERSION)' $(MAKE) $(TARGET)

clean: $(SUBDIRS)
clobber: $(SUBDIRS) clobber_local
clobber_local:
	$(RM) $(CLOBBERFILES)

FRC:

_msg:	$(MSGDOMAIN) catalog

catalog:
	sh ./makelibccatalog.sh $(MSGDOMAIN)

$(MSGDOMAIN):
	$(INS.dir)

include ../../Makefile.xref

# include MACH-specific library targets
include ../Makefile.mach
