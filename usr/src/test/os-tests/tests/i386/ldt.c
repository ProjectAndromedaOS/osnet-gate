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
 * Copyright 2018 Joyent, Inc.
 * Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
 */

/*
 * No process has a private local descriptor table: SI86DSCR requests are
 * rejected and /proc does not provide an ldt file.
 */

#include <sys/types.h>
#include <sys/sysi86.h>
#include <sys/segments.h>
#include <fcntl.h>
#include <stdlib.h>
#include <unistd.h>
#include <errno.h>
#include <err.h>

char foo[4096];

int
main(void)
{
	/*
	 * A request to install a present, writable data segment in LDT slot 7.
	 */
	struct ssd ssd = { SEL_LDT(7), (unsigned long)&foo, 4096,
	    SDT_MEMRW | (SEL_UPL << 5) | (1 << 7), 0x4 };

	if (sysi86(SI86DSCR, &ssd) != -1)
		errx(EXIT_FAILURE, "SI86DSCR installed an LDT segment");
	if (errno != EINVAL)
		err(EXIT_FAILURE, "SI86DSCR failed with an unexpected error");

	ssd.acc1 = 0;
	if (sysi86(SI86DSCR, &ssd) != -1)
		errx(EXIT_FAILURE, "SI86DSCR removed an LDT segment");
	if (errno != EINVAL)
		err(EXIT_FAILURE, "SI86DSCR failed with an unexpected error");

	if (open("/proc/self/ldt", O_RDONLY) != -1)
		errx(EXIT_FAILURE, "/proc/self/ldt exists");
	if (errno != ENOENT)
		err(EXIT_FAILURE, "opening /proc/self/ldt failed with an "
		    "unexpected error");

	return (0);
}
