/*
 * CDDL HEADER START
 *
 * The contents of this file are subject to the terms of the
 * Common Development and Distribution License (the "License").
 * You may not use this file except in compliance with the License.
 *
 * You can obtain a copy of the license at usr/src/OPENSOLARIS.LICENSE
 * or http://www.opensolaris.org/os/licensing.
 * See the License for the specific language governing permissions
 * and limitations under the License.
 *
 * When distributing Covered Code, include this CDDL HEADER in each
 * file and include the License file at usr/src/OPENSOLARIS.LICENSE.
 * If applicable, add the following below this CDDL HEADER, with the
 * fields enclosed by brackets "[]" replaced with your own identifying
 * information: Portions Copyright [yyyy] [name of copyright owner]
 *
 * CDDL HEADER END
 */
/*
 * Copyright 2006 Sun Microsystems, Inc.  All rights reserved.
 * Use is subject to license terms.
 */
/*
 * Copyright 2019 Joyent, Inc.
 * Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
 */

#ifndef _ELF_ELF_IMPL_H
#define	_ELF_ELF_IMPL_H

#ifdef	__cplusplus
extern "C" {
#endif

/*
 * Definitions for native 64-bit ELF
 */
#define	ELFCLASS	ELFCLASS64
typedef	unsigned long	aux_val_t;
typedef	auxv_t		aux_entry_t;

/* put defines for 64-bit architectures here */
#if defined(__sparcv9)
#define	USR_LIB_RTLD	"/usr/lib/sparcv9/ld.so.1"
#endif

#if defined(__amd64)
#define	USR_LIB_RTLD	"/usr/lib/amd64/ld.so.1"
#endif

/*
 * Start of an ELF Note.
 */
typedef struct {
	Nhdr	nhdr;
	char	name[8];
} Note;

typedef struct {
	vnode_t		*ecc_vp;
	proc_t		*ecc_p;
	cred_t		*ecc_credp;
	rlim64_t	ecc_rlimit;
	core_content_t	ecc_content;
	u_offset_t	ecc_doffset;
	void		*ecc_buf;
	size_t		ecc_bufsz;
} elf_core_ctx_t;

extern int elfnote(vnode_t *, offset_t *, int, int, void *, rlim64_t, cred_t *);
extern void setup_note_header(Phdr *, proc_t *);

extern int write_elfnotes(proc_t *, int, vnode_t *, offset_t,
    rlim64_t, cred_t *, core_content_t);

#ifdef	__cplusplus
}
#endif

#endif	/* _ELF_ELF_IMPL_H */
