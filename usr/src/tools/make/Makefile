.POSIX:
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
# Bootstrap of the host make: NetBSD make(1) (bmake) from
# usr/src/contrib/bmake, built with a POSIX make(1) and installed as
# ${TOOLDIR}/bin/nbmake.
#
# The shell commands read MAKEOBJDIR, TOOLDIR, HOST_CC, HOST_CFLAGS,
# HOST_LDFLAGS and HOST_SH from the environment; make(1) does not expand
# them, so a value is used as it is, with its blanks and quotes.
# MAKEOBJDIR must be a directory: a POSIX make cannot evaluate the
# ${.CURDIR:...} form that BSD make takes.
#
# The default MACHINE of the built bmake is the output of uname -m; its
# default MACHINE_ARCH is derived from it with the NetBSD names.  MACHINE
# in the environment is the target and is not used.  uname -p is not
# used: POSIX does not specify it.
#
# inputs records the checked inputs in host.in, which is rewritten only
# when they change; the host checks of bmake.boot.mk run again only then.
# host.cfg holds the resulting Makefile.boot variables and is rewritten
# only when they change.  The upstream files are symbolic links in the
# object directory; nothing is written through them.  The system makefile
# directory of nbmake (_PATH_DEFSYSPATH) is usr/src/share/mk; it never
# reads /usr/share/mk.
#

all install: inputs
	@set -e; LC_ALL=C; export LC_ALL; \
	die() { echo "tools/make: $$*" >&2; exit 1; }; \
	here=`pwd -P`; \
	top=`cd "$$here/../.." && pwd -P`; \
	src=$$top/contrib/bmake; \
	bootmk=$$here/bmake.boot.mk; \
	tooldir=$${TOOLDIR-}; \
	if [ $@ = install ] && [ -z "$$tooldir" ]; then \
		die "TOOLDIR is required for install"; \
	fi; \
	cd "$$MAKEOBJDIR"; \
	obj=`pwd -P`; \
	get() { sed -n "s/^$$1=//p" host.in; }; \
	cc=`get HOST_CC`; cflags=`get HOST_CFLAGS`; \
	ldflags=`get HOST_LDFLAGS`; hsh=`get HOST_SH`; \
	machine=`get MACHINE`; arch=`get MACHINE_ARCH`; \
	sharemk=`get SHAREMK`; \
	for f in "$$src"/*.c "$$src"/*.h "$$src"/Makefile.boot; do \
		n=$${f##*/}; \
		if [ -h "$$n" ]; then \
			case `ls -ld "$$n"` in \
			*" -> $$f") continue;; \
			esac; \
		elif [ -e "$$n" ]; then \
			die "$$obj/$$n exists and is not a symbolic link"; \
		fi; \
		ln -s "$$f" "$$n.new"; \
		mv -f "$$n.new" "$$n"; \
	done; \
	$(MAKE) -f Makefile.boot -f "$$bootmk" \
	    BOOTMK="$$bootmk" HOST_CC="$$cc" HOST_CFLAGS="$$cflags" \
	    HOST_LDFLAGS="$$ldflags" probes; \
	defs="-DDEFSHELL_CUSTOM=\\\"$$hsh\\\""; \
	for p in poll setenv strerror vsnprintf setpgid setrlimit; do \
		v=`cat probe/$$p`; \
		[ -z "$$v" ] || defs="$$defs $$v"; \
	done; \
	defs="$$defs -DMAKE_MACHINE_ARCH=\\\"$$arch\\\""; \
	defs="$$defs -D_PATH_DEFSYSPATH=\\\"$$sharemk\\\""; \
	v=`cat probe/nowarn`; [ -z "$$v" ] || defs="$$defs $$v"; \
	libs="$$ldflags `cat probe/regex`"; \
	printf '%s\n' "CC=$$cc" "CFLAGS=$$cflags" "MACHINE=$$machine" \
	    "MACHINE_ARCH=$$arch" "EXTRA_CFLAGS=$$defs" \
	    "EXTRA_LIBS=$$libs" > host.cfg.new; \
	if cmp -s host.cfg.new host.cfg; then \
		rm -f host.cfg.new; \
	else \
		mv -f host.cfg.new host.cfg; \
	fi; \
	hdrs=`cd "$$src" && echo *.h`; \
	if [ $@ = install ]; then t=install; else t=bmake; fi; \
	$(MAKE) -f Makefile.boot -f "$$bootmk" \
	    BOOTMK="$$bootmk" CC="$$cc" CFLAGS="$$cflags" \
	    MACHINE="$$machine" MACHINE_ARCH="$$arch" \
	    EXTRA_CFLAGS="$$defs" EXTRA_LIBS="$$libs" \
	    HDRS="$$hdrs" TOOLDIR="$$tooldir" $$t; \
	echo "bmake: $$obj/bmake"; \
	if [ $@ = install ]; then \
		echo "installed: $$tooldir/bin/nbmake"; \
	fi

inputs: FRC
	@set -e; LC_ALL=C; export LC_ALL; \
	die() { echo "tools/make: $$*" >&2; exit 1; }; \
	here=`pwd -P`; \
	[ -f "$$here/bmake.boot.mk" ] && \
	    [ -f "$$here/../../contrib/bmake/Makefile.boot" ] || \
	    die "run make in usr/src/tools/make"; \
	top=`cd "$$here/../.." && pwd -P`; \
	sharemk=$$top/share/mk; \
	obj=$${MAKEOBJDIR-}; \
	case $$obj in \
	*'$$'*) die "MAKEOBJDIR is a make(1) expression; the POSIX" \
	    "bootstrap needs the directory itself";; \
	'') die "no object directory: set MAKEOBJDIR";; \
	esac; \
	cc=$${HOST_CC:-cc}; \
	cflags=$${HOST_CFLAGS:-}; [ -n "$$cflags" ] || cflags=-O2; \
	ldflags=$${HOST_LDFLAGS-}; \
	hsh=$${HOST_SH:-/bin/sh}; \
	[ -x "$$hsh" ] || die "HOST_SH=$$hsh is not executable"; \
	case $$hsh in \
	*[!A-Za-z0-9_./+-]*) die "unsupported character in HOST_SH";; \
	esac; \
	machine=`uname -m`; \
	case $$machine in \
	x86_64|amd64|i86pc) arch=x86_64;; \
	i[3-6]86) arch=i386;; \
	aarch64|arm64) arch=aarch64;; \
	*) die "no MACHINE_ARCH is known for the host machine" \
	    "$$machine";; \
	esac; \
	for v in "$$machine" "$$arch"; do \
		case $$v in \
		*[!A-Za-z0-9_.+-]*|'') die "unsupported MACHINE or" \
		    "MACHINE_ARCH value \"$$v\"";; \
		esac; \
	done; \
	mkdir -p "$$obj"; \
	cd "$$obj"; \
	printf '%s\n' "HOST_CC=$$cc" "HOST_CFLAGS=$$cflags" \
	    "HOST_LDFLAGS=$$ldflags" "HOST_SH=$$hsh" "MACHINE=$$machine" \
	    "MACHINE_ARCH=$$arch" "SHAREMK=$$sharemk" > host.in.new; \
	if cmp -s host.in.new host.in; then \
		rm -f host.in.new; \
	else \
		mv -f host.in.new host.in; \
	fi

FRC:
