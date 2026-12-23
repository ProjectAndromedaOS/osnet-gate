/*-
 * SPDX-License-Identifier: BSD-2-Clause
 *
 * Copyright (c) 2002 The NetBSD Foundation, Inc.
 * All rights reserved.
 *
 * This code is derived from software contributed to The NetBSD Foundation
 * by Andrew Brown.
 *
 * Copyright (c) 2025-2026 Klara, Inc.
 *
 * Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE NETBSD FOUNDATION, INC. AND CONTRIBUTORS
 * ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED
 * TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL THE FOUNDATION OR CONTRIBUTORS
 * BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

/*
 * readlink(1): the readlink mode of FreeBSD usr.bin/stat/stat.c (see
 * IMPORT in this directory).  FreeBSD installs stat.c as stat, readlink
 * and mountpoint and selects the mode from the program name; Andromeda
 * keeps only the readlink mode, the "%Y" (symbolic link target) and "%R"
 * (-f, realpath(3C)) formats of stat, with the same options, output and
 * exit status.  Everything else of stat.c needs FreeBSD-only interfaces.
 */

#include <sys/stat.h>

#include <err.h>
#include <limits.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static void	 usage(const char *);
static void	 output(const struct stat *, const char *, bool);

static int linkfail;
static bool nonl;

#define	addchar(s, c, nl) \
	do { \
		(void) fputc((c), (s)); \
		(*nl) = ((c) == '\n'); \
	} while (0)

int
main(int argc, char *argv[])
{
	struct stat st;
	const char *file, *synopsis;
	int ch, rc;
	bool fflag;

	fflag = false;
	nonl = false;
	linkfail = 0;
	synopsis = "[-fn] [file ...]";

	while ((ch = getopt(argc, argv, "fn")) != -1)
		switch (ch) {
		case 'n':
			nonl = true;
			break;
		case 'f':
			fflag = true;
			break;
		default:
			usage(synopsis);
		}

	argc -= optind;
	argv += optind;

	do {
		if (argc == 0) {
			file = "(stdin)";
			rc = fstat(STDIN_FILENO, &st);
		} else {
			file = argv[0];
			rc = lstat(file, &st);
		}

		if (rc == -1)
			linkfail = 1;
		else
			output(&st, file, fflag);

		argv++;
		argc--;
	} while (argc > 0);

	return (linkfail);
}

static void
usage(const char *synopsis)
{
	(void) fprintf(stderr, "usage: %s %s\n", getprogname(), synopsis);
	exit(1);
}

/*
 * Prints the target of the symbolic link file (or, with -f, the
 * canonical path of file), followed by a newline unless -n was given or
 * the output already ends with one.
 */
static void
output(const struct stat *st, const char *file, bool fflag)
{
	char path[PATH_MAX + 4];
	const char *sdata;
	ssize_t l;
	int nl;

	nl = 1;
	if (fflag) {
		(void) snprintf(path, sizeof (path), " -> ");
		if (realpath(file, path + 4) == NULL) {
			linkfail = 1;
			path[4] = '\0';
		}
		sdata = path + 4;
	} else if (S_ISLNK(st->st_mode)) {
		(void) snprintf(path, sizeof (path), " -> ");
		l = readlink(file, path + 4, sizeof (path) - 4 - 1);
		if (l == -1) {
			linkfail = 1;
			l = 0;
		}
		path[l + 4] = '\0';
		sdata = path + 4;
	} else {
		linkfail = 1;
		sdata = "";
	}

	for (; *sdata != '\0'; sdata++)
		addchar(stdout, *sdata, &nl);

	if (!nl && !nonl)
		(void) fputc('\n', stdout);
	(void) fflush(stdout);
}
