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
# Andromeda LLVM import: apply the downstream patches listed in
# ../patches/series to an LLVM tree reconstructed from the upstream archive.
#
# Usage: apply-patches.sh [LLVM_TREE]
#
# LLVM_TREE defaults to the tree containing this andromeda/ directory.
# For every patch, the files it modifies are taken from the "modified"
# records of ../IMPORT, and the files it adds from the "added" records
# (upstream digest "-": the file does not exist upstream).  A patch whose
# files already carry the recorded patched content is skipped; a patch
# whose files carry the recorded upstream content (for an added file, its
# absence) is applied with "patch -p1"; any other content is an error and
# nothing further is changed.  The script never runs Git.
#

set -eu

here=$(cd "$(dirname "$0")/.." && pwd)
tree=$(cd "${1:-$here/..}" && pwd)
patches=$here/patches

die() {
	echo "apply-patches: $*" >&2
	exit 1
}

if command -v sha256sum >/dev/null 2>&1; then
	sha256() { sha256sum "$1" | cut -d' ' -f1; }
elif command -v shasum >/dev/null 2>&1; then
	sha256() { shasum -a 256 "$1" | cut -d' ' -f1; }
elif command -v sha256 >/dev/null 2>&1; then
	sha256() { sha256 -q "$1"; }
elif command -v digest >/dev/null 2>&1; then
	sha256() { digest -a sha256 "$1"; }
else
	die "no SHA-256 utility found"
fi
command -v patch >/dev/null 2>&1 || die "patch(1) not found"

# Verify the patch set itself.
while read -r sum name; do
	[ "$(sha256 "$patches/$name")" = "$sum" ] ||
	    die "checksum mismatch: patches/$name"
done < "$patches/SHA256SUMS"

grep -v '^#' "$patches/series" | while read -r p; do
	[ -n "$p" ] || continue
	recs=$(awk -v p="$p" '($1 == "modified" || $1 == "added") &&
	    $5 == p' "$here/IMPORT")
	[ -n "$recs" ] || die "no IMPORT record for $p"
	state=
	echo "$recs" | {
		while read -r _ f up pa _; do
			if [ "$up" = - ] && [ ! -e "$tree/$f" ]; then
				h=-
			else
				h=$(sha256 "$tree/$f")
			fi
			if [ "$h" = "$pa" ]; then
				s=patched
			elif [ "$h" = "$up" ]; then
				s=upstream
			else
				die "$f: content is neither upstream" \
				    "nor patched"
			fi
			[ -z "$state" ] || [ "$state" = "$s" ] ||
			    die "$p: files in mixed states"
			state=$s
		done
		if [ "$state" = patched ]; then
			echo "apply-patches: $p already applied"
			exit 0
		fi
		(cd "$tree" && patch -p1 -N -s --dry-run < "$patches/$p") ||
		    die "$p does not apply"
		(cd "$tree" && patch -p1 -N -s < "$patches/$p")
		echo "$recs" | while read -r _ f up pa _; do
			[ "$(sha256 "$tree/$f")" = "$pa" ] ||
			    die "$f: unexpected content after $p"
			rm -f "$tree/$f.orig"
		done
		echo "apply-patches: applied $p"
	}
done
