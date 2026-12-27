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
 * Copyright 2008 Sun Microsystems, Inc.  All rights reserved.
 * Use is subject to license terms.
 * Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
 */

#include "lint.h"
#include <stddef.h>
#include <inttypes.h>
#include <wchar.h>

/*
 * intmax_t and uintmax_t are equivalent to int64_t and uint64_t,
 * respectively.
 */

/* for int64_t instance */
intmax_t
wcstoimax(const wchar_t *nptr, wchar_t **endptr, int base)
{
	return ((intmax_t)wcstoll(nptr, endptr, base));
}

/* for uint64_t instance */
uintmax_t
wcstoumax(const wchar_t *nptr, wchar_t **endptr, int base)
{
	return ((uintmax_t)wcstoull(nptr, endptr, base));
}
