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
# CMake configure_file() equivalent, run by the configuration rules of
# llvm.config.mk (the LLVM host build) and by usr/src/lib/libcxx (the
# libc++ configuration headers).
#
# Usage: awk -f configure-file.awk [-v ONLY=1] VARS TEMPLATE > OUTPUT
#
# VARS holds NAME=VALUE lines.  In TEMPLATE, "#cmakedefine01 NAME" becomes
# "#define NAME 1" or "#define NAME 0"; "#cmakedefine NAME rest" becomes
# "#define NAME rest" when NAME is true and "/* #undef NAME */" otherwise;
# ${NAME} and @NAME@ are replaced by the value of NAME (empty if unset);
# with ONLY set, as configure_file(@ONLY), only @NAME@ is.
# A literal "\n" in a value stands for a newline.  Truth follows CMake:
# empty, 0, OFF, NO, FALSE, N, IGNORE, NOTFOUND and *-NOTFOUND are false.
#

BEGIN {
	# configure_file(@ONLY) leaves ${NAME} alone.
	if (ONLY != "")
		REF = "@[A-Za-z0-9_]+@"
	else
		REF = "[$][{][A-Za-z0-9_]+[}]|@[A-Za-z0-9_]+@"
}

function truth(name,    v) {
	if (!(name in val))
		return 0
	v = toupper(val[name])
	if (v == "" || v == "0" || v == "OFF" || v == "NO" || v == "FALSE" ||
	    v == "N" || v == "IGNORE" || v == "NOTFOUND" || v ~ /-NOTFOUND$/)
		return 0
	return 1
}

function subst(s,    out, m, name) {
	out = ""
	while (match(s, REF)) {
		m = substr(s, RSTART, RLENGTH)
		if (substr(m, 1, 1) == "$")
			name = substr(m, 3, RLENGTH - 3)
		else
			name = substr(m, 2, RLENGTH - 2)
		out = out substr(s, 1, RSTART - 1) \
		    ((name in val) ? val[name] : "")
		s = substr(s, RSTART + RLENGTH)
	}
	return out s
}

FNR == NR {
	i = index($0, "=")
	if (i == 0)
		next
	v = substr($0, i + 1)
	gsub(/\\n/, "\n", v)
	val[substr($0, 1, i - 1)] = v
	next
}

/^#cmakedefine01[ \t]/ {
	split($0, f, /[ \t]+/)
	print "#define " f[2] " " (truth(f[2]) ? 1 : 0)
	next
}

/^#cmakedefine[ \t]/ {
	line = $0
	sub(/^#cmakedefine[ \t]+/, "", line)
	name = line
	sub(/[ \t].*$/, "", name)
	rest = substr(line, length(name) + 1)
	if (truth(name))
		print "#define " name subst(rest)
	else
		print "/* #undef " name " */"
	next
}

{ print subst($0) }
