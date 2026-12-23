#!/bin/sh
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
# Andromeda LLVM import: reproduce the selective source reduction of
# usr/src/contrib/llvm from the verified upstream archive.
#
# Usage: reduce.sh ARCHIVE OUTDIR [--apply]
#
# ARCHIVE is llvm-project-llvmorg-23.1.8.zip (see ../UPSTREAM).  OUTDIR
# receives the archive inventory, the CMake graph and closure, and the
# selection manifests; it must be outside the source tree.  Without
# --apply the run is a dry run and the tree is not modified.  With --apply
# the tree is reduced (select.py --apply) and the downstream patches are
# applied (apply-patches.sh).  To reconstruct the tree from nothing,
# extract the archive's llvm-project-llvmorg-23.1.8/ directory to
# usr/src/contrib/llvm (keeping andromeda/) and run with --apply.
#
# Requires python3 and patch(1).  CMake is not run: its files are read
# as data from the archive.  No Git command is run.
#

set -eu

ARCHIVE_SHA256=53d0d711388bec3990e8dce874210374e1fe9700c0e2d6eaf16a51a28ac66682
INV_SHA256=60dc0b2cc4db3db64bd2a37d5f8c2d1de428e9556d33ea87319a82ded7b463d6
TARGETS=X86,AArch64,AMDGPU

if [ $# -lt 2 ]; then
	echo "usage: reduce.sh ARCHIVE OUTDIR [--apply]" >&2
	exit 2
fi
archive=$1
out=$2
shift 2
apply=
if [ $# -gt 0 ]; then
	if [ "$1" != --apply ]; then
		echo "reduce.sh: unknown option $1" >&2
		exit 2
	fi
	apply=--apply
fi

here=$(cd "$(dirname "$0")" && pwd)
top=$(cd "$here/.." && pwd)
tree=$(cd "$top/.." && pwd)
mkdir -p "$out"
out=$(cd "$out" && pwd)
case $out/ in
"$tree"/*) echo "reduce.sh: OUTDIR must be outside $tree" >&2; exit 2 ;;
esac

python3 -I "$here/inventory.py" archive "$archive" "$ARCHIVE_SHA256" \
    "$out/inventory-upstream.csv"
got=$(python3 -I -c 'import hashlib, sys
print(hashlib.sha256(open(sys.argv[1], "rb").read()).hexdigest())' \
    "$out/inventory-upstream.csv")
if [ "$got" != "$INV_SHA256" ]; then
	echo "reduce.sh: upstream inventory identity mismatch ($got)" >&2
	exit 1
fi

roots=$(grep -v '^#' "$here/closure-roots" | grep . | paste -s -d, -)
python3 -I "$here/cmake_graph.py" "$archive" "$ARCHIVE_SHA256" \
    "$out/inventory-upstream.csv" "$out/cmake" "ratified=$roots@$TARGETS"

python3 -I "$here/select.py" --tree "$tree" --archive "$archive" \
    --archive-sha256 "$ARCHIVE_SHA256" \
    --inventory "$out/inventory-upstream.csv" \
    --closure "$out/cmake/closure-ratified.json" \
    --nodes "$out/cmake/cmake-nodes.json" \
    --import "$top/IMPORT" --out "$out/selection" $apply

if [ -n "$apply" ]; then
	sh "$here/apply-patches.sh" "$tree"
fi
