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
#

#
# bmake.boot.mk: POSIX make(1) rules that the bmake bootstrap adds to the
# upstream NetBSD usr.bin/make/Makefile.boot.
#
# Makefile (in this directory) runs, in the object directory, where
# Makefile.boot and the upstream sources are symbolic links:
#
#   make -f Makefile.boot -f .../bmake.boot.mk VARIABLE=value ... probes
#   make -f Makefile.boot -f .../bmake.boot.mk VARIABLE=value ... \
#       bmake | install
#
# Makefile.boot compiles and links ${PROG} (bmake) from ${OBJS} with its
# own suffix rule; this file adds no compile rule and no object list.  It
# adds:
#   probes        the host checks of the bootstrap (below), one target
#                 each, rerun when host.in (the host inputs, which
#                 Makefile rewrites only when they change) or this file
#                 changes
#   dependencies  every object on every upstream header (HDRS) and on
#                 host.cfg, the host configuration Makefile writes from
#                 the probe results (rewritten only when it changes);
#                 ${PROG} on host.cfg (EXTRA_LIBS)
#   install       ${TOOLDIR}/bin/${_TOOL_PREFIX}make from ${PROG}, when
#                 their contents differ
#
# Command-line variables: BOOTMK (this file), HOST_CC, HOST_CFLAGS,
# HOST_LDFLAGS (probes); HDRS, TOOLDIR (build, install), and the
# Makefile.boot variables CC, CFLAGS, MACHINE, MACHINE_ARCH, EXTRA_CFLAGS
# and EXTRA_LIBS from host.cfg.
#
# The probes are those of NetBSD tools/make/configure.ac for the sources
# of usr.bin/make (USE_SELECT, the HAVE_ macros of Makefile.boot, the
# regex library), compiled and linked as host programs; their results go
# to probe/NAME and their logs to probe/NAME.log.  A failed probe of a
# required facility (a working compiler, POSIX regex) stops the build.
#

_TOOL_PREFIX = nb

PROBES = probe/cc probe/poll probe/setenv probe/strerror probe/vsnprintf \
	probe/setpgid probe/setrlimit probe/regex probe/nowarn

probes: $(PROBES)

$(OBJS): $(HDRS) host.cfg
$(PROG): host.cfg

PROBE_CC = $(HOST_CC) $(HOST_CFLAGS) $(HOST_LDFLAGS)

probe/cc: host.in $(BOOTMK)
	@mkdir -p probe
	@printf '%s\n' 'int main(void) { return 0; }' > probe/cc.c
	@if $(PROBE_CC) -o probe/cc.out probe/cc.c > probe/cc.log 2>&1; \
	then : > $@; else \
		echo "bmake bootstrap: the C compiler $(HOST_CC) does not" \
		    "work (see `pwd`/probe/cc.log)" >&2; exit 1; \
	fi

probe/poll: host.in $(BOOTMK) probe/cc
	@printf '%s\n' '#include <poll.h>' \
	    'int main(void) { struct pollfd p; p.fd = 0;' \
	    '    return poll(&p, 0, 0); }' > probe/poll.c
	@if $(PROBE_CC) -o probe/poll.out probe/poll.c > probe/poll.log 2>&1; \
	then : > $@; else echo -DUSE_SELECT > $@; fi

probe/setenv: host.in $(BOOTMK) probe/cc
	@printf '%s\n' '#include <stdlib.h>' \
	    'int main(void) { setenv("A", "b", 1); return 0; }' \
	    > probe/setenv.c
	@if $(PROBE_CC) -o probe/setenv.out probe/setenv.c \
	    > probe/setenv.log 2>&1; \
	then echo -DHAVE_SETENV > $@; else : > $@; fi

probe/strerror: host.in $(BOOTMK) probe/cc
	@printf '%s\n' '#include <string.h>' \
	    'int main(void) { (void)strerror(0); return 0; }' \
	    > probe/strerror.c
	@if $(PROBE_CC) -o probe/strerror.out probe/strerror.c \
	    > probe/strerror.log 2>&1; \
	then echo -DHAVE_STRERROR > $@; else : > $@; fi

probe/vsnprintf: host.in $(BOOTMK) probe/cc
	@printf '%s\n' '#include <stdarg.h>' '#include <stdio.h>' \
	    'static int f(char *b, size_t n, const char *fmt, ...) {' \
	    '    va_list ap; int r; va_start(ap, fmt);' \
	    '    r = vsnprintf(b, n, fmt, ap); va_end(ap); return r; }' \
	    'int main(void) { char b[4];' \
	    '    return f(b, sizeof (b), "%d", 1) < 0; }' \
	    > probe/vsnprintf.c
	@if $(PROBE_CC) -o probe/vsnprintf.out probe/vsnprintf.c \
	    > probe/vsnprintf.log 2>&1; \
	then echo -DHAVE_VSNPRINTF > $@; else : > $@; fi

probe/setpgid: host.in $(BOOTMK) probe/cc
	@printf '%s\n' '#include <unistd.h>' \
	    'int main(void) { (void)setpgid(0, 0); return 0; }' \
	    > probe/setpgid.c
	@if $(PROBE_CC) -o probe/setpgid.out probe/setpgid.c \
	    > probe/setpgid.log 2>&1; \
	then echo -DHAVE_SETPGID > $@; else : > $@; fi

probe/setrlimit: host.in $(BOOTMK) probe/cc
	@printf '%s\n' '#include <sys/resource.h>' \
	    'int main(void) { struct rlimit r;' \
	    '    return getrlimit(RLIMIT_NOFILE, &r) ||' \
	    '    setrlimit(RLIMIT_NOFILE, &r); }' > probe/setrlimit.c
	@if $(PROBE_CC) -o probe/setrlimit.out probe/setrlimit.c \
	    > probe/setrlimit.log 2>&1; \
	then echo -DHAVE_SETRLIMIT > $@; else : > $@; fi

# configure.ac: regfree() from libregex, else from the C library, else
# from librx or libposix.  The result is the library option (or nothing).
probe/regex: host.in $(BOOTMK) probe/cc
	@printf '%s\n' '#include <sys/types.h>' '#include <regex.h>' \
	    'int main(void) { regex_t r;' \
	    '    if (regcomp(&r, "a", 0) == 0) regfree(&r); return 0; }' \
	    > probe/regex.c
	@: > probe/regex.log; \
	for l in -lregex '' -lrx -lposix; do \
		echo "## $$l" >> probe/regex.log; \
		if $(PROBE_CC) -o probe/regex.out probe/regex.c $$l \
		    >> probe/regex.log 2>&1; then \
			echo "$$l" > $@; exit 0; \
		fi; \
	done; \
	echo "bmake bootstrap: POSIX regex functions are required" \
	    "(see `pwd`/probe/regex.log)" >&2; exit 1

probe/nowarn: host.in $(BOOTMK) probe/cc
	@if $(HOST_CC) $(HOST_CFLAGS) -Werror -Wno-deprecated-declarations \
	    -o probe/nowarn.out probe/cc.c > probe/nowarn.log 2>&1; \
	then echo -Wno-deprecated-declarations > $@; else : > $@; fi

# install copies ${PROG} when its content differs from the installed
# tool, not when it is newer: a POSIX make may compare whole seconds (the
# make of macOS does), so a bmake relinked in the second of the last
# installation would not be newer than it.  The new bmake must run before
# it replaces the installed one; the copy is renamed into place, so the
# installed tool is never partial and stays as it was when anything
# fails.
install: $(PROG) bootfrc
	@t=$(TOOLDIR)/bin/$(_TOOL_PREFIX)make; \
	cmp -s $(PROG) $$t && exit 0; \
	set -ex; \
	./$(PROG) -f /dev/null -V .MAKE.OS > /dev/null; \
	mkdir -p $(TOOLDIR)/bin; \
	cp $(PROG) $(TOOLDIR)/bin/.$(_TOOL_PREFIX)make.tmp; \
	chmod 755 $(TOOLDIR)/bin/.$(_TOOL_PREFIX)make.tmp; \
	mv -f $(TOOLDIR)/bin/.$(_TOOL_PREFIX)make.tmp $$t

bootfrc:
