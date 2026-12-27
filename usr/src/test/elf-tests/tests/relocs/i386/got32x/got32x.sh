#!/bin/ksh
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

# Copyright 2021, Richard Lowe.
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>

# The object is linked into a shared object without startup objects or the C
# library, which are not delivered for ELFCLASS32.  The link-editor must
# resolve the R_386_GOT32X reference to foo through a GOT entry that the
# runtime linker fills in, so the output carries an R_386_GLOB_DAT relocation
# against foo.

TESTDIR=$(dirname $0)

tmpdir=/tmp/test.$$
mkdir $tmpdir
cd $tmpdir

cleanup() {
	cd /
	rm -fr $tmpdir
}

trap 'cleanup' EXIT

if [[ $PWD != $tmpdir ]]; then
	print -u2 "Failed to create temporary directory: $tmpdir"
	exit 1;
fi

if [[ -n $PROTO ]]; then
	export LD_ALTEXEC=$PROTO/bin/ld
fi

gas -32 --mrelax-relocations=yes -c ${TESTDIR}/got32x.s -o got32x.o
if (( $? != 0 )); then
	print -u2 "Couldn't assemble ${TESTDIR}/got32x.s with relocation relaxation"
	exit 1;
fi

$PROTO/bin/elfdump -rN.rel.text got32x.o | \
	awk '$4 == "foo" {
		if ($1 == "R_386_GOT32X") {
			exit(0)
		} else {
			exit(1)
		}
	     }'
if (( $? != 0 )); then
	print -u2 "Assembled ${TESTDIR}/got32x.s did not result in relaxed relocation"
	exit 1;
fi

ld -G got32x.o -o got32x.so
if (( $? != 0 )); then
	print -u2 "Couldn't link ${TESTDIR}/got32x.s"
	exit 1;
fi

$PROTO/bin/elfdump -r got32x.so | \
	awk '$1 == "R_386_GLOB_DAT" && $NF == "foo" { found = 1 }
	     END { exit(found ? 0 : 1) }'
if (( $? != 0 )); then
	print -u2 "Linked ${TESTDIR}/got32x.s has no GOT relocation for foo"
	exit 1;
fi

exit 0
