#!/usr/bin/env python3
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
# Andromeda LLVM import: deterministic inventory of the verified upstream
# archive or of the maintained source tree.
#
# Usage:
#   inventory.py archive ZIP SHA256 OUT.csv
#   inventory.py tree DIR OUT.csv
#
# Columns: path,type,mode,size_bytes,sha256,symlink_target
# Rows are sorted by path; the output contains no timestamps, so identical
# inputs give byte-identical inventories.  In tree mode the Andromeda-owned
# subtree "andromeda/" is not part of the upstream inventory and is skipped.
# Nothing is written below DIR and no Git command is run.
#

import csv
import hashlib
import os
import stat
import sys
import zipfile

OWNED = ("andromeda",)
HDR = ["path", "type", "mode", "size_bytes", "sha256", "symlink_target"]


def sha256_file(path):
	h = hashlib.sha256()
	with open(path, "rb") as f:
		for b in iter(lambda: f.read(1 << 20), b""):
			h.update(b)
	return h.hexdigest()


def from_archive(zpath, want):
	if sha256_file(zpath) != want:
		sys.exit("inventory: archive identity mismatch")
	z = zipfile.ZipFile(zpath)
	prefix = z.namelist()[0].split("/", 1)[0] + "/"
	rows = []
	for i in z.infolist():
		if i.is_dir() or not i.filename.startswith(prefix):
			continue
		rel = i.filename[len(prefix):]
		data = z.read(i)
		m = i.external_attr >> 16
		if stat.S_ISLNK(m):
			rows.append([rel, "symlink", "0o%o" % stat.S_IMODE(m),
			    str(len(data)), hashlib.sha256(data).hexdigest(),
			    data.decode()])
		else:
			# The upstream zip records a Unix mode only for
			# executable entries; others extract as ordinary 0644
			# files.
			mode = 0o644
			if i.create_system == 3:
				mode = stat.S_IMODE(m)
			rows.append([rel, "file", "0o%o" % mode,
			    str(len(data)),
			    hashlib.sha256(data).hexdigest(), ""])
	return rows


def from_tree(root):
	root = os.path.realpath(root)
	rows = []
	for dp, dns, fns in os.walk(root, followlinks=False):
		rel_dp = os.path.relpath(dp, root)
		if rel_dp == ".":
			dns[:] = [d for d in dns if d not in OWNED]
		names = list(fns) + [d for d in dns
		    if os.path.islink(os.path.join(dp, d))]
		for n in names:
			full = os.path.join(dp, n)
			rel = os.path.relpath(full, root).replace(os.sep, "/")
			st = os.lstat(full)
			if stat.S_ISLNK(st.st_mode):
				t = os.readlink(full)
				rows.append([rel, "symlink",
				    "0o%o"
				    % stat.S_IMODE(st.st_mode), str(len(t)),
				    hashlib.sha256(t.encode()).hexdigest(), t])
			elif stat.S_ISREG(st.st_mode):
				rows.append([rel, "file",
				    "0o%o" % stat.S_IMODE(st.st_mode),
				    str(st.st_size), sha256_file(full), ""])
			else:
				sys.exit("inventory: unexpected entry type: "
				    + rel)
	return rows


def main():
	if len(sys.argv) == 5 and sys.argv[1] == "archive":
		rows = from_archive(sys.argv[2], sys.argv[3])
	elif len(sys.argv) == 4 and sys.argv[1] == "tree":
		rows = from_tree(sys.argv[2])
	else:
		sys.exit(__doc__ or "usage: inventory.py archive ZIP SHA OUT | "
		    "tree DIR OUT")
	rows.sort(key=lambda r: r[0])
	with open(sys.argv[-1], "w", newline="") as f:
		w = csv.writer(f, lineterminator="\n")
		w.writerow(HDR)
		w.writerows(rows)
	print("%d entries; %d bytes" % (len(rows),
	    sum(int(r[3]) for r in rows)))


if __name__ == "__main__":
	main()
