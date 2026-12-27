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
# Copyright 2010 Sun Microsystems, Inc.  All rights reserved.
# Use is subject to license terms.
#
# Copyright (c) 2018, Joyent, Inc.
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>

# cmd/vi/port/Makefile

PROG= ex
LIBPROGS= expreserve exrecover

EXOBJS=	bcopy.o ex.o ex_addr.o ex_cmds.o ex_cmds2.o \
	ex_cmdsub.o ex_data.o ex_extern.o ex_get.o \
	ex_io.o ex_put.o ex_re.o ex_set.o ex_subr.o \
	ex_temp.o ex_tty.o ex_unix.o ex_v.o ex_vadj.o \
	ex_vget.o ex_vmain.o ex_voper.o ex_vops.o \
	ex_vops2.o ex_vops3.o ex_vput.o ex_vwind.o \
	printf.o
VIOBJS=	$(EXOBJS) compile.o
EXRECOVEROBJS=	exrecover.o ex_extern.o
OBJS= $(VIOBJS) expreserve.o exrecover.o
SRCS= $(EXOBJS:%.o=%.c) expreserve.c exrecover.c
TXTS = READ_ME makeoptions ex.news

include ../../Makefile.cmd

CERRWARN += -_gcc=-Wno-implicit-function-declaration
CERRWARN += -_gcc=-Wno-clobbered
CERRWARN += -_gcc=-Wno-parentheses
CERRWARN += -_gcc=-Wno-unused-variable
CERRWARN += -_gcc=-Wno-unused-value
CERRWARN += $(CNOWARN_UNINIT)
CERRWARN += -_gcc=-Wno-address

# way too old
SMATCH=off

#
# For message catalogue files
#
POFILES= $(EXOBJS:%.o=%.po) expreserve.po exrecover.po
POFILE= port.po

CPPFLAGS +=  -DUSG -DSTDIO -DVMUNIX -DTABS=8 -DSINGLE -DTAG_STACK

# vi maintains its own versions of various routines from libc and libcurses,
# so localize all symbols to avoid name space collisions.
LDFLAGS +=	$(MAPFILE.NGB:%=-Wl,-M%)

CLOBBERFILES += $(LIBPROGS)
ex :=		LDLIBS += -lmapmalloc -lcurses -lgen -lcrypt_i
exrecover :=	LDLIBS += -lmapmalloc -lcrypt_i

ROOTLIBPROGS= $(LIBPROGS:%=$(ROOTLIB)/%)

# hard links to ex
ROOTLINKS= $(ROOTBIN)/edit $(ROOTHASBIN)/edit $(ROOTBIN)/vedit \
	$(ROOTHASBIN)/vedit $(ROOTHASBIN)/vi $(ROOTHASBIN)/view \

.KEEP_STATE:

.PARALLEL: $(OBJS)

all: $(PROG) $(LIBPROGS)

$(PROG): $(VIOBJS)
	$(LINK.c) $(VIOBJS) -o $@ $(LDLIBS)
	$(POST_PROCESS)

compile.o: ../../expr/compile.c
	$(COMPILE.c) -o $@ ../../expr/compile.c

exrecover:	$(EXRECOVEROBJS)
	$(LINK.c) $(EXRECOVEROBJS) -o $@ $(LDLIBS)
	$(POST_PROCESS)

catalog: $(MSGDOMAIN) $(POFILE)

$(POFILE): $(POFILES)
	$(RM) $@
	cat $(POFILES) > $@

install: all $(ROOTHASBINPROG) $(ROOTLIBPROGS) $(ROOTLINKS)

$(ROOTLINKS): $(ROOTHASBINPROG)
	-$(RM) $@
	-$(LN) -f $(ROOTHASBINPROG) $@

clean:
	$(RM) $(OBJS)

include ../../Makefile.targ
