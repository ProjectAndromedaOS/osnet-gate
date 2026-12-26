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
 * Copyright 2007 Sun Microsystems, Inc.  All rights reserved.
 * Use is subject to license terms.
 * Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
 */

#include <sys/types.h>
#include <sys/systm.h>
#include <vm/page.h>
#include <sys/errno.h>

/*
 * Return supported page sizes.
 */
int
getpagesizes(int legacy, size_t *buf, int nelem)
{
	int i, pagesizes = page_num_user_pagesizes(legacy);
	size_t *pgsza;

	if (nelem < 0) {
		return (set_errno(EINVAL));
	}
	if (nelem == 0 && buf != NULL) {
		return (set_errno(EINVAL));
	}
	if (nelem == 0 && buf == NULL) {
		return (pagesizes);
	}
	if (buf == NULL) {
		return (set_errno(EINVAL));
	}
	if (nelem > pagesizes) {
		nelem = pagesizes;
	}
	pgsza = kmem_alloc(sizeof (*pgsza) * nelem, KM_SLEEP);
	for (i = 0; i < nelem; i++) {
		pgsza[i] = page_get_user_pagesize(i);
	}
	if (copyout(pgsza, buf, nelem * sizeof (*pgsza)) != 0) {
		kmem_free(pgsza, sizeof (*pgsza) * nelem);
		return (set_errno(EFAULT));
	}
	kmem_free(pgsza, sizeof (*pgsza) * nelem);
	return (nelem);
}
