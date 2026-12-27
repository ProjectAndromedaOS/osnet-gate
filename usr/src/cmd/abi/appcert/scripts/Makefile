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
# Copyright 2008 Sun Microsystems, Inc.  All rights reserved.
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
# Use is subject to license terms.
#
#ident	"%Z%%M%	%I%	%E% SMI"
#
# cmd/abi/appcert/scripts/Makefile
#

PROG= appcert
APPCERT_SUBCMDS= symcheck symprof symreport abi_index
MODULES= AppcertUtil.pm

SCRIPTS= 	$(PROG) $(APPCERT_SUBCMDS)
MESSAGES=	$(SCRIPTS:%=%.po) $(MODULES:%.pm=%.po)


CLEANFILES=	$(SCRIPTS) $(MESSAGES)
CLOBBERFILES=	$(SCRIPTS) $(MESSAGES)

include $(SRC)/cmd/Makefile.cmd

ROOTBIN=	$(ROOT)/usr/sdk/bin

ROOTLIBAPPCERT = $(ROOT)/usr/sdk/lib/appcert
ROOTAPPCERTFILES = $(APPCERT_SUBCMDS:%=$(ROOTLIBAPPCERT)/%)	\
		  $(MODULES:%=$(ROOTLIBAPPCERT)/%)

.KEEP_STATE:

all: $(SCRIPTS) $(MODULES)

install: all .WAIT $(ROOTPROG) $(ROOTAPPCERTFILES)

_msg: $(MSGDOMAIN) $(MESSAGES)
	$(CP) $(MESSAGES) $(MSGDOMAIN)

$(MSGDOMAIN):
	$(INS.dir)

clean:
	-$(RM) $(CLEANFILES)

$(ROOTBIN)/%: %
	$(INS.file)

$(ROOTLIBAPPCERT)/%: %
	$(INS.file)

lint:

clobber:	clean
	-$(RM) $(CLOBBERFILES)
