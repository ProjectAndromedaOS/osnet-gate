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
# Bootstrap of the Andromeda host make: NetBSD make(1) (bmake) from
# usr/src/contrib/bmake, built with a POSIX make(1).  This is the only
# description run by a POSIX make; every later build runs with the make
# it installs, ${TOOLDIR}/bin/nbmake.
#
# Usage, in this directory (as NetBSD build.sh runs make in a tool's
# directory):
#
#   make [MAKEOBJDIRPREFIX=/dir | MAKEOBJDIR=/dir] [HOST_CC=...] [all]
#   make [MAKEOBJDIRPREFIX=/dir | MAKEOBJDIR=/dir] TOOLDIR=/dir install
#
# The variables may also come from the environment.  They keep their
# make(1) meaning:
#   MAKEOBJDIRPREFIX  the object directory is MAKEOBJDIRPREFIX followed by
#                  the physical path of this directory; MAKEOBJDIRPREFIX
#                  must exist.  Only this bootstrap accepts it: the build
#                  configuration refuses it (sunos.own.mk)
#   MAKEOBJDIR     the object directory itself (build.sh passes the
#                  directory that the configuration selects for this
#                  one: a POSIX make cannot evaluate the ${.CURDIR:...}
#                  form that BSD make takes, so a value that contains "$"
#                  is refused)
#   TOOLDIR        the host tool directory (build.sh -T); install puts
#                  the bmake there as ${TOOLDIR}/bin/nbmake
#   HOST_CC        host C compiler (default cc)
#   HOST_CFLAGS    its flags (default -O2 when empty)
#   HOST_LDFLAGS   its link flags (default empty)
#   HOST_SH        absolute path of the shell bmake runs commands with
#                  (default /bin/sh)
#   MACHINE        the host machine, the built bmake's default MACHINE
#                  (default: the output of uname -m)
#   MACHINE_ARCH   the host processor architecture, its default
#                  MACHINE_ARCH (MAKE_MACHINE_ARCH).  Default: derived
#                  from MACHINE with the NetBSD names (x86_64, amd64 and
#                  i86pc: x86_64; i386 to i686: i386; aarch64 and arm64:
#                  aarch64); for another MACHINE it must be given.
#                  The -p option of uname(1) is not used: POSIX does not
#                  specify it.
# A MACHINE or MACHINE_ARCH that is given is used as it is.  (A BSD make
# that runs this file supplies its own MACHINE and MACHINE_ARCH.)
# MAKEOBJDIRPREFIX takes precedence over MAKEOBJDIR, as in make(1); one of
# them is required.  The object and tool directories must be absolute,
# outside the gate (the directory above usr/src), made of letters, digits
# and _ . / + - (they are written into C strings and make(1) command
# lines), and distinct.
#
# The public entry point is build.sh in the root of the gate: it runs
# this description with the values of the build configuration (mk.conf)
# and a cleared environment, before any other step.
#
# Targets:
#   all (default)  builds bmake in the object directory
#   install        all, then installs ${TOOLDIR}/bin/nbmake when the
#                  built bmake differs from it (and runs)
#
# In the object directory, the upstream *.c and *.h files and
# Makefile.boot are symbolic links to usr/src/contrib/bmake (created,
# or corrected when they point elsewhere; never copied, and nothing is
# written through them).  host.in records the host inputs and is
# rewritten only when they change; the host checks of bmake.boot.mk run
# again only then; host.cfg holds the resulting Makefile.boot variables
# and is rewritten only when they change.  Makefile.boot then builds
# bmake, with the dependencies of bmake.boot.mk, which is in
# usr/src/tools/mk with the other host-tool rules files.  The binary's
# system makefile directory (_PATH_DEFSYSPATH) is usr/src/share/mk, as
# NetBSD build.sh compiles ${NETBSDSRCDIR}/share/mk into nbmake; it never
# reads /usr/share/mk.
# Nothing is removed: this description has no clean target.
#

all install: FRC
	@set -e; LC_ALL=C; export LC_ALL; \
	die() { echo "tools/make: $$*" >&2; exit 1; }; \
	here=`pwd -P`; \
	[ -f "$$here/../mk/bmake.boot.mk" ] && \
	    [ -f "$$here/../../contrib/bmake/Makefile.boot" ] || \
	    die "run make in usr/src/tools/make"; \
	top=`cd "$$here/../.." && pwd -P`; \
	gate=`cd "$$top/../.." && pwd -P`; \
	src=$$top/contrib/bmake; \
	sharemk=$$top/share/mk; \
	bootmk=$$top/tools/mk/bmake.boot.mk; \
	[ -f "$$sharemk/sys.mk" ] || die "$$sharemk/sys.mk is missing"; \
	case $$top in \
	*[!A-Za-z0-9_./+-]*) die "unsupported character in $$top";; \
	esac; \
	chkdir() { \
		case $$2 in \
		/*) ;; \
		*) die "$$1=$$2 is not an absolute path";; \
		esac; \
		case $$2 in \
		*[!A-Za-z0-9_./+-]*) die "$$1=$$2: only letters, digits" \
		    "and _ . / + - are supported";; \
		esac; \
		case /$$2/ in \
		*/./*|*/../*) die "$$1=$$2 has . or .. components";; \
		esac; \
		d=$$2; rest=; \
		while [ ! -d "$$d" ]; do \
			rest=/$${d##*/}$$rest; d=$${d%/*}; \
			[ -n "$$d" ] || d=/; \
		done; \
		case `cd "$$d" && pwd -P`$$rest/ in \
		"$$gate"/*|//"$$gate"/*) die "$$1=$$2 is inside $$gate";; \
		esac; \
	}; \
	prefix='$(MAKEOBJDIRPREFIX)'; \
	if [ -n "$$prefix" ]; then \
		chkdir MAKEOBJDIRPREFIX "$$prefix"; \
		[ -d "$$prefix" ] || \
		    die "MAKEOBJDIRPREFIX $$prefix does not exist"; \
		obj=$$prefix$$here; \
	else \
		case $${MAKEOBJDIR-} in \
		*'$$'*) die "MAKEOBJDIR is a make(1) expression; the POSIX" \
		    "bootstrap needs the directory itself" \
		    "(for build.sh -O OBJ:" \
		    "MAKEOBJDIR=OBJ/usr/src/tools/make)";; \
		esac; \
		obj='$(MAKEOBJDIR)'; \
		[ -n "$$obj" ] || die "no object directory: set" \
		    "MAKEOBJDIRPREFIX or MAKEOBJDIR"; \
	fi; \
	chkdir "object directory" "$$obj"; \
	tooldir='$(TOOLDIR)'; \
	if [ $@ = install ]; then \
		[ -n "$$tooldir" ] || die "TOOLDIR is required for install"; \
		chkdir TOOLDIR "$$tooldir"; \
	fi; \
	cc='$(HOST_CC)'; [ -n "$$cc" ] || cc=cc; \
	cflags='$(HOST_CFLAGS)'; [ -n "$$cflags" ] || cflags=-O2; \
	ldflags='$(HOST_LDFLAGS)'; \
	hsh='$(HOST_SH)'; [ -n "$$hsh" ] || hsh=/bin/sh; \
	case $$hsh in \
	/*) [ -x "$$hsh" ] || die "HOST_SH=$$hsh is not executable";; \
	*) die "HOST_SH=$$hsh is not an absolute path";; \
	esac; \
	case $$hsh in \
	*[!A-Za-z0-9_./+-]*) die "unsupported character in HOST_SH";; \
	esac; \
	machine='$(MACHINE)'; [ -n "$$machine" ] || machine=`uname -m`; \
	arch='$(MACHINE_ARCH)'; \
	if [ -z "$$arch" ]; then \
		case $$machine in \
		x86_64|amd64|i86pc) arch=x86_64;; \
		i[3-6]86) arch=i386;; \
		aarch64|arm64) arch=aarch64;; \
		*) die "no MACHINE_ARCH is known for MACHINE=$$machine:" \
		    "set MACHINE_ARCH";; \
		esac; \
	fi; \
	for v in "$$machine" "$$arch"; do \
		case $$v in \
		*[!A-Za-z0-9_.+-]*|'') die "unsupported MACHINE or" \
		    "MACHINE_ARCH value \"$$v\"";; \
		esac; \
	done; \
	mkdir -p "$$obj"; \
	obj=`cd "$$obj" && pwd -P`; \
	if [ -n "$$tooldir" ]; then \
		case $$tooldir/ in \
		"$$obj"/*) die "TOOLDIR must not be inside the object" \
		    "directory $$obj";; \
		esac; \
		case $$obj/ in \
		"$$tooldir"/*) die "the object directory must not be" \
		    "inside TOOLDIR";; \
		esac; \
	fi; \
	cd "$$obj"; \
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
	printf '%s\n' "HOST_CC=$$cc" "HOST_CFLAGS=$$cflags" \
	    "HOST_LDFLAGS=$$ldflags" "HOST_SH=$$hsh" "MACHINE=$$machine" \
	    "MACHINE_ARCH=$$arch" "SHAREMK=$$sharemk" > host.in.new; \
	if cmp -s host.in.new host.in; then \
		rm -f host.in.new; \
	else \
		mv -f host.in.new host.in; \
	fi; \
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
	libs=`cat probe/regex`; \
	libs=`echo $$ldflags $$libs`; \
	printf '%s\n' "CC='$$cc'" "CFLAGS='$$cflags'" \
	    "MACHINE='$$machine'" "MACHINE_ARCH='$$arch'" \
	    "EXTRA_CFLAGS='$$defs'" "EXTRA_LIBS='$$libs'" > host.cfg.new; \
	if cmp -s host.cfg.new host.cfg; then \
		rm -f host.cfg.new; \
	else \
		mv -f host.cfg.new host.cfg; \
	fi; \
	. ./host.cfg; \
	hdrs=`cd "$$src" && echo *.h`; \
	if [ $@ = install ]; then t=install; else t=bmake; fi; \
	$(MAKE) -f Makefile.boot -f "$$bootmk" \
	    BOOTMK="$$bootmk" CC="$$CC" CFLAGS="$$CFLAGS" \
	    MACHINE="$$MACHINE" MACHINE_ARCH="$$MACHINE_ARCH" \
	    EXTRA_CFLAGS="$$EXTRA_CFLAGS" EXTRA_LIBS="$$EXTRA_LIBS" \
	    HDRS="$$hdrs" TOOLDIR="$$tooldir" $$t; \
	echo "bmake: $$obj/bmake"; \
	if [ $@ = install ]; then \
		echo "installed: $$tooldir/bin/nbmake"; \
	fi

FRC:
