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
# Andromeda LLVM host bootstrap: normalise a TableGen dependency file.
#
# Usage: awk -v stamp=STAMP -f tblgen-dep.awk TBLGEN.d > STAMP.d
#
# TableGen (-d) writes "OUTPUT: input include ..." on one line.  The rule
# that runs TableGen produces STAMP, so the dependencies are re-targeted to
# STAMP, and every input gets an empty rule (like -MP for compilers) so a
# removed .td file does not break later builds.
#

{
	line = line " " $0
}

END {
	sub(/^[ \t]*[^ \t]+:[ \t]*/, "", line)
	gsub(/\\[ \t]*/, " ", line)
	n = split(line, dep, /[ \t]+/)
	printf "%s:", stamp
	for (i = 1; i <= n; i++)
		if (dep[i] != "")
			printf " %s", dep[i]
	printf "\n"
	for (i = 1; i <= n; i++)
		if (dep[i] != "" && !(dep[i] in seen)) {
			seen[dep[i]] = 1
			printf "%s:\n", dep[i]
		}
}
