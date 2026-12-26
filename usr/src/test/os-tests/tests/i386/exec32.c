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
 * The system executes only ELFCLASS64 objects: exec of an IA-32 ELFCLASS32
 * executable fails with EINVAL, the error for a recognized format whose
 * execution is not supported.
 */

#include <sys/types.h>
#include <sys/stat.h>
#include <sys/elf.h>
#include <string.h>
#include <stdlib.h>
#include <unistd.h>
#include <errno.h>
#include <err.h>

int
main(void)
{
	char path[] = "/tmp/exec32.XXXXXX";
	char *argv[] = { path, NULL };
	char *envp[] = { NULL };
	/*
	 * The kernel reads a full Elf64_Ehdr before it checks the class, so
	 * the file is padded to that size to reach the class check.
	 */
	union {
		Elf32_Ehdr	ehdr;
		char		pad[sizeof (Elf64_Ehdr)];
	} obj;
	int fd, error;

	(void) memset(&obj, 0, sizeof (obj));
	(void) memcpy(obj.ehdr.e_ident, ELFMAG, SELFMAG);
	obj.ehdr.e_ident[EI_CLASS] = ELFCLASS32;
	obj.ehdr.e_ident[EI_DATA] = ELFDATA2LSB;
	obj.ehdr.e_ident[EI_VERSION] = EV_CURRENT;
	obj.ehdr.e_type = ET_EXEC;
	obj.ehdr.e_machine = EM_386;
	obj.ehdr.e_version = EV_CURRENT;
	obj.ehdr.e_ehsize = sizeof (Elf32_Ehdr);

	if ((fd = mkstemp(path)) == -1)
		err(EXIT_FAILURE, "failed to create %s", path);
	if (write(fd, &obj, sizeof (obj)) != sizeof (obj) ||
	    fchmod(fd, 0700) != 0) {
		error = errno;
		(void) unlink(path);
		errc(EXIT_FAILURE, error, "failed to write %s", path);
	}
	(void) close(fd);

	(void) execve(path, argv, envp);
	error = errno;
	(void) unlink(path);

	if (error != EINVAL)
		errc(EXIT_FAILURE, error, "exec of an ELFCLASS32 executable "
		    "did not fail with EINVAL");

	return (0);
}
