/*
 * This file and its contents are supplied under the terms of the
 * Common Development and Distribution License ("CDDL"), version 1.0.
 * You may only use this file in accordance with the terms of version
 * 1.0 of the CDDL.
 *
 * A full copy of the text of the CDDL should have accompanied this
 * source.  A copy of the CDDL is also available via the Internet at
 * http://www.illumos.org/license/CDDL.
 */

/*
 * Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
 */

/*
 * Host adaptation of usr/src/tools/xargs (see its Makefile), included
 * before xargs.c and getresponse.c on hosts other than SunOS: the illumos
 * interfaces that xargs.c takes from illumos headers.
 */

#ifndef	_XARGS_HOST_H
#define	_XARGS_HOST_H

/* <locale.h> (libintl): the host tool prints untranslated messages. */
#define	gettext(msgid)		(msgid)
#define	textdomain(domain)	((void)(domain), (char *)0)

/* <sys/types.h> */
#define	B_FALSE			0
#define	B_TRUE			1

/*
 * <spawn.h>: the child sends no SIGCHLD.  xargs leaves SIGCHLD at its
 * default disposition (ignored) and waits for its children, so the flag
 * changes nothing there.
 */
#define	POSIX_SPAWN_NOSIGCHLD_NP	0

#endif	/* _XARGS_HOST_H */
