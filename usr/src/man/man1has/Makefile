#
# This file and its contents are supplied under the terms of the
# Common Development and Distribution License ("CDDL"), version 1.0.
# You may only use this file in accordance with the terms of version
# 1.0 of the CDDL.
#
# A full copy of the text of the CDDL should have accompanied this
# source.  A copy of the CDDL is also available via the Internet
# at http://www.illumos.org/license/CDDL.
#

#
# Copyright 2011, Richard Lowe
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
# Copyright 2013 Nexenta Systems, Inc.  All rights reserved.
#

include		$(SRC)/Makefile.master

MANSECT=	1has

MANFILES=			\
		csh.1has	\
		edit.1has	\
		file.1has	\
		ex.1has		\
		sh.1has		\
		vi.1has

.KEEP_STATE:

SDKMANFILES=	ctags.1has

include		$(SRC)/man/Makefile.man

ROOTMAN=	$(ROOTHASMAN)

install:	$(ROOTMANFILES) $(ROOTSDKMANFILES) $(ROOTSDKMAN)/man1/ctags.1

$(ROOTSDKMAN)/man1/ctags.1: $(ROOTSDKMANFILES)
	$(RM) $@; $(SYMLINK) ../man1has/ctags.1has $@
