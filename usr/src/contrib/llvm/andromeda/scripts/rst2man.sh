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
# rst2man.sh: converts an LLVM command guide page, reStructuredText for
# Sphinx (llvm/docs/CommandGuide/*.rst, clang/docs/CommandGuide/*.rst),
# into a section 1 manual page in man(7) format, for mandoc(1).
#
# Usage: rst2man.sh [-a awk] -r root -v version -d date -o output input
#   input    the .rst document, below root
#   root     the LLVM source tree (usr/src/contrib/llvm); the header of the
#            page names the document by its path relative to it
#   version  the LLVM release, for the .TH line
#   date     the .TH date (the build passes the date of the imported
#            release, so that the page does not depend on the build time)
#   output   the manual page; written as output.tmp, then renamed, so an
#            interrupted conversion never leaves a partial page
#   awk      the POSIX awk to run (default: awk)
#
# Part of the native LLVM build (usr/src/cmd/llvm, usr/src/contrib/mk/
# llvm.man.mk): POSIX sh, sed and awk only.  It is not a general
# reStructuredText processor: it converts the constructs that the
# documents of the LLVM distribution use, and stops with an error naming
# the line of anything else, so that no content is dropped silently.
#
# Supported, with their rendering:
#   document title "NAME - DESCRIPTION"    .TH, NAME section
#   section titles (underlined; levels in order of appearance)
#                                          level 1 .SH (upper case),
#                                          deeper levels .SS
#   paragraphs                             .PP, text filled by roff
#   bullet lists (-, *, +), nested         .IP \(bu
#   definition lists                       .TP term
#   block quotes                           .RS 4 ... .RE
#   line blocks (| text)                   one output line each (.br)
#   simple tables (=== ===)                tbl(1): .TS ... .TE
#   literal blocks (text:: and ::)         .nf ... .fi, indented
#   directives: program (sets nothing visible), option and envvar
#     (.TP with the bold signature), code-block (literal), note and
#     warning (a bold label and the indented content); hyperlink targets
#     (.. _name: and .. _name: url) and comments are not printed
#   inline: ``literal`` and **strong** in bold, *emphasis* and `default
#     role` in italics; roles :program: :option: :envvar: :c:func:
#     :c:data: :cpp:func: in bold, :manpage:`name(N)` as \fBname\fP(N),
#     :doc: and :ref: as their title (a :ref: without a title is
#     resolved to the title of the section its label precedes),
#     hyperlink references `text <url>`_ as "text <url>" for an absolute
#     URL and as the text otherwise, `name`_ as name; backslash escapes
# roff: backslashes become \e, hyphens \-, a line starting with . or '
# gets \&.  Tabs are expanded to columns of eight; trailing blanks are
# removed (sed) before the conversion.
#
# Exit status: 0 success, 1 an error (the message names the input line;
# no output file is left), 2 usage.
#

progname=rst2man.sh
AWK=awk
root= version= date= output=
while getopts ':a:r:v:d:o:' opt; do
	case $opt in
	a)	AWK=$OPTARG ;;
	r)	root=$OPTARG ;;
	v)	version=$OPTARG ;;
	d)	date=$OPTARG ;;
	o)	output=$OPTARG ;;
	*)	echo "usage: $progname [-a awk] -r root -v version -d date" \
		    "-o output input" >&2
		exit 2 ;;
	esac
done
shift $((OPTIND - 1))
if [ $# -ne 1 ] || [ -z "$root" ] || [ -z "$version" ] ||
    [ -z "$date" ] || [ -z "$output" ]; then
	echo "usage: $progname [-a awk] -r root -v version -d date" \
	    "-o output input" >&2
	exit 2
fi
input=$1
case $input in
"$root"/*)	rel=${input#"$root"/} ;;
*)	echo "$progname: $input is not below $root" >&2; exit 2 ;;
esac
[ -f "$input" ] || { echo "$progname: $input: no such file" >&2; exit 1; }
case $rel in
clang/*)	manual=Clang ;;
*)		manual=LLVM ;;
esac

tmp=$output.tmp
trap 'rm -f "$tmp"' 0
trap 'rm -f "$tmp"; exit 129' HUP
trap 'rm -f "$tmp"; exit 130' INT
trap 'rm -f "$tmp"; exit 143' TERM

# The converter.  Lines are read into L[1..N]; render() walks a range of
# lines block by block, by indentation, as docutils does.
prog='
function fatal(i, msg) {
	printf "%s: %s:%d: %s\n", PROG, SRC, i, msg > "/dev/stderr"
	FAILED = 1
	exit 1
}
function expand(s,	r, i, c, col) {
	r = ""
	col = 0
	for (i = 1; i <= length(s); i++) {
		c = substr(s, i, 1)
		if (c == "\t") {
			do {
				r = r " "
				col++
			} while (col % 8)
		} else {
			r = r c
			col++
		}
	}
	return (r)
}
function blank(i) {
	return (i > N || L[i] ~ /^ *$/)
}
function spaces(n,	r) {
	r = ""
	while (n-- > 0)
		r = r " "
	return (r)
}
function trim(s) {
	sub(/^ +/, "", s)
	sub(/ +$/, "", s)
	return (s)
}
# An underline: one punctuation character, repeated.
function isrule(s,	c, t) {
	if (length(s) < 2)
		return (0)
	c = substr(s, 1, 1)
	if (index("=-~^+\"#*`:.'"'"'_!$%&()<>?@[]{}|,;/\\", c) == 0)
		return (0)
	t = s
	while (substr(t, 1, 1) == c)
		t = substr(t, 2)
	return (t == "")
}
# A section title: line i at column 0, underlined by line i + 1.
function istitle(i) {
	return (i < N && IND[i] == 0 && !blank(i) && !isrule(L[i]) &&
	    isrule(L[i + 1]) && length(L[i + 1]) >= length(trim(L[i])))
}

# --- inline markup ----------------------------------------------------
function esc(c) {
	if (c == "\\")
		return ("\\e")
	if (c == "-")
		return ("\\-")
	return (c)
}
function escall(s,	r, i) {
	r = ""
	for (i = 1; i <= length(s); i++)
		r = r esc(substr(s, i, 1))
	return (r)
}
# The text of interpreted text: backslash escapes removed.
function unescape(s,	r, i, c) {
	r = ""
	for (i = 1; i <= length(s); i++) {
		c = substr(s, i, 1)
		if (c == "\\" && i < length(s)) {
			i++
			c = substr(s, i, 1)
		}
		r = r c
	}
	return (r)
}
function bold(s) {
	return ("\\fB" escall(s) "\\fP")
}
function ital(s) {
	return ("\\fI" escall(s) "\\fP")
}
# A start-string at position i of s: preceded by the start of the text,
# whitespace or opening punctuation, followed by non-whitespace, and not
# enclosed in a matching pair of quotes or brackets.
function startok(s, i, len,	p, n) {
	p = (i > 1) ? substr(s, i - 1, 1) : " "
	n = substr(s, i + len, 1)
	if (n == "" || n == " ")
		return (0)
	if (index(" '"'"'\"([{<-/:", p) == 0)
		return (0)
	if ((p == "'"'"'" && n == "'"'"'") || (p == "\"" && n == "\"") ||
	    (p == "(" && n == ")") || (p == "[" && n == "]") ||
	    (p == "{" && n == "}") || (p == "<" && n == ">"))
		return (0)
	return (1)
}
# The position (relative to from) of the end-string e in s, preceded by
# non-whitespace, or 0.
function endpos(s, from, e,	t, k, off) {
	off = 0
	t = substr(s, from)
	while ((k = index(t, e)) > 0) {
		if (k > 1 && substr(t, k - 1, 1) != " " &&
		    substr(t, k - 1, 1) != "\\")
			return (off + k)
		off += k
		t = substr(t, k + 1)
	}
	return (0)
}
# Splits "text <target>" into T_TEXT and T_TARGET.
function target(s,	k) {
	T_TEXT = s
	T_TARGET = ""
	if (s ~ />$/ && (k = lastlt(s)) > 1) {
		T_TEXT = trim(substr(s, 1, k - 1))
		T_TARGET = substr(s, k + 1, length(s) - k - 1)
	}
}
function lastlt(s,	i) {
	for (i = length(s); i > 0; i--)
		if (substr(s, i, 1) == "<" && substr(s, i - 1, 1) == " ")
			return (i)
	return (0)
}
function role(r, s, line,	t, k) {
	s = unescape(s)
	if (r == "program" || r == "option" || r == "envvar" ||
	    r == "c:func" || r == "c:data" || r == "cpp:func")
		return (bold(s))
	if (r == "manpage") {
		if (match(s, /\([0-9][a-zA-Z0-9]*\)$/))
			return (bold(substr(s, 1, RSTART - 1)) \
			    escall(substr(s, RSTART)))
		return (bold(s))
	}
	if (r == "doc") {
		target(s)
		if (T_TARGET == "") {
			t = s
			sub(/.*\//, "", t)
			return (ital(t))
		}
		return (ital(T_TEXT))
	}
	if (r == "ref") {
		target(s)
		if (T_TARGET != "")
			return (ital(T_TEXT))
		if (!(s in LABEL))
			fatal(line, "unresolved :ref:`" s "` (no section" \
			    " title follows its label)")
		return (ital(LABEL[s]))
	}
	fatal(line, "unsupported role :" r ":")
}
function inline(s, line,	r, i, n, c, k, j, x, rl) {
	r = ""
	n = length(s)
	i = 1
	while (i <= n) {
		c = substr(s, i, 1)
		if (c == "\\") {
			x = substr(s, i + 1, 1)
			if (x == "")
				r = r esc(c)
			else if (x != " ")
				r = r esc(x)
			i += 2
			continue
		}
		if (substr(s, i, 2) == "``" && startok(s, i, 2)) {
			k = index(substr(s, i + 2), "``")
			if (k > 1) {
				r = r bold(substr(s, i + 2, k - 1))
				i += k + 3
				continue
			}
		}
		if (c == ":" && match(substr(s, i), /^:[a-z]+(:[a-z]+)?:`/) &&
		    startok(s, i, 1)) {
			rl = substr(s, i + 1, RLENGTH - 3)
			j = i + RLENGTH
			k = index(substr(s, j), "`")
			if (k == 0)
				fatal(line, "unterminated role :" rl ":")
			r = r role(rl, substr(s, j, k - 1), line)
			i = j + k
			continue
		}
		if (c == "`" && substr(s, i + 1, 1) != "`" &&
		    startok(s, i, 1)) {
			k = endpos(s, i + 1, "`")
			if (k > 0) {
				x = substr(s, i + 1, k - 1)
				j = i + k + 1
				if (substr(s, j, 2) == "__") {
					j += 2
				} else if (substr(s, j, 1) == "_") {
					j++
				} else {
					r = r ital(unescape(x))
					i = j
					continue
				}
				target(unescape(x))
				if (T_TARGET ~ /^[a-z]+:\/\//)
					r = r ital(T_TEXT) " <" \
					    escall(T_TARGET) ">"
				else
					r = r ital(T_TEXT)
				i = j
				continue
			}
		}
		if (substr(s, i, 2) == "**" && startok(s, i, 2)) {
			k = endpos(s, i + 2, "**")
			if (k > 0) {
				r = r bold(unescape(substr(s, i + 2, k - 1)))
				i += k + 3
				continue
			}
		}
		if (c == "*" && startok(s, i, 1)) {
			k = endpos(s, i + 1, "*")
			if (k > 0) {
				r = r ital(unescape(substr(s, i + 1, k - 1)))
				i += k + 1
				continue
			}
		}
		r = r esc(c)
		i++
	}
	return (r)
}
# A text line: a leading . or apostrophe would be a control line.
function text(s) {
	if (s ~ /^[.'"'"']/)
		s = "\\&" s
	print s
}
function para() {
	if (!FRESH)
		print ".PP"
	FRESH = 0
}

# --- blocks -----------------------------------------------------------
# The end of the block that starts at i with indentation n: the last
# line before the first non-blank line indented by less than n (or by n
# or less when deeper is set), without trailing blank lines.
function blockend(i, e, n, deeper,	j) {
	j = i + 1
	while (j <= e && (blank(j) || IND[j] > n || (!deeper && IND[j] == n)))
		j++
	j--
	while (j > i && blank(j))
		j--
	return (j)
}
function literal(s, e,	i, m) {
	m = -1
	for (i = s; i <= e; i++)
		if (!blank(i) && (m < 0 || IND[i] < m))
			m = IND[i]
	para()
	print ".RS 4"
	print ".nf"
	for (i = s; i <= e; i++)
		if (blank(i))
			print ""
		else
			text(escall(substr(L[i], m + 1)))
	print ".fi"
	print ".RE"
}
function table(i, e,	j, k, c, ncol, start, nb, cell, hdr, out, rows, \
    r, raw) {
	ncol = 0
	for (k = 1; k <= length(L[i]); k++) {
		c = substr(L[i], k, 1)
		if (c == "=" && (k == 1 || substr(L[i], k - 1, 1) == " "))
			start[++ncol] = k
	}
	# The rows, between the borders: a header (rows before the second of
	# three borders) is optional.
	nb = 1
	rows = 0
	hdr = 0
	split("", raw)
	for (j = i + 1; j <= e; j++) {
		if (L[j] ~ /^ *=+( +=+)* *$/) {
			nb++
			if (nb == 2 && (j == e || blank(j + 1)))
				break
			if (nb == 2)
				hdr = rows
			if (nb == 3)
				break
			continue
		}
		if (blank(j))
			fatal(j, "blank line in a simple table")
		for (k = 1; k <= ncol; k++) {
			if (k < ncol)
				cell = substr(L[j], start[k],
				    start[k + 1] - start[k])
			else
				cell = substr(L[j], start[k])
			cell = trim(cell)
			if (k == 1 && cell == "")
				fatal(j, "continuation row in a simple table")
			raw[rows + 1, k] = inline(cell, j)
		}
		rows++
	}
	if (j > e)
		fatal(i, "unterminated simple table")
	if (nb == 2)
		hdr = 0
	para()
	print ".TS"
	out = ""
	for (k = 1; k <= ncol; k++)
		out = out (k > 1 ? " " : "") "l"
	print out "."
	for (r = 1; r <= rows; r++) {
		out = ""
		for (k = 1; k <= ncol; k++) {
			cell = raw[r, k]
			if (r <= hdr)
				cell = "\\fB" cell "\\fP"
			out = out (k > 1 ? "\t" : "") cell
		}
		if (out ~ /^[.'"'"']/)
			out = "\\&" out
		print out
		if (r == hdr)
			print "_"
	}
	print ".TE"
	return (j)
}

# render(s, e, cont): the blocks of lines s..e.  With cont set, they
# are the content of a list item, a definition or an option: a first
# paragraph continues the tag line, and the other blocks are indented
# under it (.RS ... .RE).
function render(s, e, cont,	i, b, n, nblk, rs, j, k, m, t, c, name, \
    args, body, item, ci, lit) {
	b = -1
	nblk = 0
	rs = 0
	lit = 0
	i = s
	while (i <= e) {
		if (blank(i)) {
			i++
			continue
		}
		n = IND[i]
		if (b < 0)
			b = n
		if (n < b)
			fatal(i, "unexpected unindent")
		t = classify(i, e, b)
		if (lit && t != "quote")
			fatal(i, "a literal block (::) expected")
		if (cont && !rs && (nblk > 0 || t != "para")) {
			print ".RS"
			rs = 1
			FRESH = (nblk == 0)
		}
		nblk++
		if (t == "title") {
			if (cont || DEPTH > 0)
				fatal(i, "a section title inside a block")
			t = trim(L[i])
			c = substr(L[i + 1], 1, 1)
			if (!(c in LEVEL))
				LEVEL[c] = ++NLEVELS
			if (LEVEL[c] == 1)
				print ".SH " inline(toupper(t), i)
			else
				print ".SS " inline(t, i)
			FRESH = 1
			i += 2
			continue
		}
		if (t == "skip") {
			i = blockend(i, e, n, 1) + 1
			continue
		}
		if (t == "directive") {
			j = blockend(i, e, n, 1)
			name = L[i]
			sub(/^ *\.\. /, "", name)
			args = name
			sub(/::.*/, "", name)
			sub(/^[^:]*::/, "", args)
			args = trim(args)
			body = i + 1
			if (body <= j && !blank(body) &&
			    L[body] ~ /^ *:[A-Za-z_-]+: /)
				fatal(body, "unsupported option of the " name \
				    " directive")
			if (name == "program") {
				PROGRAM = args
			} else if (name == "option" || name == "envvar") {
				print ".TP"
				text("\\fB" escall(args) "\\fP")
				FRESH = 1
				DEPTH++
				render(body, j, 1)
				DEPTH--
			} else if (name == "code-block") {
				if (body > j)
					fatal(i, "an empty code-block")
				literal(body, j)
			} else if (name == "note" || name == "warning") {
				para()
				print ".B " \
				    (name == "note" ? "Note:" : "Warning:")
				print ".RS"
				FRESH = 1
				DEPTH++
				if (args != "") {
					FRESH = 1
					text(inline(args, i))
					FRESH = 0
				}
				render(body, j, 0)
				DEPTH--
				print ".RE"
			} else {
				fatal(i, "unsupported directive " name)
			}
			FRESH = 0
			i = j + 1
			continue
		}
		if (t == "bullet") {
			m = substr(L[i], n + 1, 1)
			match(substr(L[i], n + 2), /^ +/)
			ci = n + 1 + RLENGTH
			j = blockend(i, e, ci - 1, 1)
			L[i] = spaces(ci) substr(L[i], ci + 1)
			IND[i] = ci
			print ".IP \\(bu 2"
			FRESH = 1
			DEPTH++
			render(i, j, 1)
			DEPTH--
			FRESH = 0
			i = j + 1
			continue
		}
		if (t == "lineblock") {
			para()
			j = i
			while (j <= e && !blank(j) && IND[j] >= n) {
				if (IND[j] == n && L[j] !~ /^ *\|( |$)/)
					break
				item = substr(L[j], n + 3)
				for (k = j + 1; k <= e && !blank(k) &&
				    IND[k] > n && L[k] !~ /^ *\|( |$)/; k++)
					item = item " " trim(L[k])
				text(inline(item, j))
				print ".br"
				j = k
			}
			i = j
			continue
		}
		if (t == "table") {
			i = table(i, e) + 1
			FRESH = 0
			continue
		}
		if (t == "quote") {
			j = blockend(i, e, n - 1, 1)
			if (lit) {
				literal(i, j)
				lit = 0
			} else {
				para()
				print ".RS 4"
				FRESH = 1
				DEPTH++
				render(i, j, 0)
				DEPTH--
				print ".RE"
			}
			FRESH = 0
			i = j + 1
			continue
		}
		if (t == "deflist") {
			j = blockend(i + 1, e, n, 1)
			print ".TP"
			text(inline(trim(L[i]), i))
			FRESH = 1
			DEPTH++
			render(i + 1, j, 1)
			DEPTH--
			FRESH = 0
			i = j + 1
			continue
		}
		# A paragraph.
		item = trim(L[i])
		for (j = i + 1; j <= e && !blank(j) && !istitle(j); j++) {
			if (IND[j] != n)
				fatal(j, "unexpected indentation in a " \
				    "paragraph")
			item = item " " trim(L[j])
		}
		if (item ~ /::$/) {
			lit = 1
			if (item == "::")
				item = ""
			else if (item ~ / ::$/)
				sub(/ ::$/, "", item)
			else
				sub(/:$/, "", item)
		}
		if (item != "") {
			para()
			text(inline(item, i))
		}
		i = j
	}
	if (lit)
		fatal(e, "a literal block (::) expected")
	if (rs)
		print ".RE"
}
function classify(i, e, b,	s, n) {
	s = L[i]
	n = IND[i]
	if (istitle(i))
		return ("title")
	if (n > b)
		return ("quote")
	if (s ~ /^ *\.\.( |$)/) {
		if (s ~ /^ *\.\. [A-Za-z][A-Za-z0-9:_-]*::( |$)/)
			return ("directive")
		if (s ~ /^ *\.\. (\||\[)/)
			fatal(i, "unsupported construct (substitution," \
			    " footnote or citation)")
		return ("skip")
	}
	if (s ~ /^ *[-*+]( +|$)/)
		return ("bullet")
	if (s ~ /^ *\|( |$)/)
		return ("lineblock")
	if (s ~ /^ *=+( +=+)+ *$/)
		return ("table")
	if (s ~ /^ *(\+[-=+]+\+|[0-9]+[.)] |#\. )/ ||
	    s ~ /^ *(\([0-9a-z]+\) |:[A-Za-z][A-Za-z ]*: )/)
		fatal(i, "unsupported construct (grid table, enumerated" \
		    " list or field list)")
	if (i < e && !blank(i + 1) && IND[i + 1] > n)
		return ("deflist")
	return ("para")
}

{
	s = $0
	if (index(s, "\t"))
		s = expand(s)
	L[++N] = s
	match(s, /^ */)
	IND[N] = RLENGTH
}
END {
	if (FAILED)
		exit 1
	# Labels followed by a section title, for :ref:`label`.
	for (i = 1; i <= N; i++) {
		if (L[i] !~ /^\.\. _[^:`]+:$/)
			continue
		lb = substr(L[i], 5, length(L[i]) - 5)
		for (k = i + 1; k <= N && (blank(k) || L[k] ~ /^\.\. _/); k++)
			;
		if (istitle(k))
			LABEL[lb] = trim(L[k])
	}
	for (i = 1; blank(i); i++)
		;
	if (!istitle(i))
		fatal(i, "the document does not start with its title")
	title = trim(L[i])
	k = index(title, " - ")
	if (k == 0)
		fatal(i, "the title is not \"NAME - DESCRIPTION\"")
	name = substr(title, 1, k - 1)
	LEVEL[substr(L[i + 1], 1, 1)] = 0
	NLEVELS = 0
	printf ".\\\" Generated by rst2man.sh " \
	    "(usr/src/contrib/llvm/andromeda/" \
	    "scripts)\n"
	printf ".\\\" from %s of %s %s; do not edit.\n", SRC, MANUAL, VERSION
	print ".\\\" Part of the LLVM Project, under the Apache License v2.0" \
	    " with LLVM"
	print ".\\\" Exceptions.  See LICENSE.TXT of the LLVM source tree."
	print ".\\\" SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception"
	printf ".TH \"%s\" \"1\" \"%s\" \"%s %s\" \"%s\"\n", toupper(name), \
	    DATE, MANUAL, VERSION, MANUAL
	print ".SH NAME"
	text(escall(name) " \\- " inline(substr(title, k + 3), i))
	FRESH = 1
	DEPTH = 0
	render(i + 2, N, 0)
}
'

sed -e 's/[[:blank:]]*$//' "$input" |
    "$AWK" -v PROG="$progname" -v SRC="$rel" -v MANUAL="$manual" \
    -v VERSION="$version" -v DATE="$date" "$prog" > "$tmp" || exit 1
[ -s "$tmp" ] || { echo "$progname: no output for $input" >&2; exit 1; }
mv -f "$tmp" "$output" || exit 1
trap - 0
exit 0
