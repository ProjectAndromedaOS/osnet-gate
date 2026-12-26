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
 * Copyright (c) 2006, 2010, Oracle and/or its affiliates. All rights reserved.
 * Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
 */

#ifndef _SN1_BRAND_H
#define	_SN1_BRAND_H

#ifdef	__cplusplus
extern "C" {
#endif

#include <sys/brand.h>

#define	SN1_BRANDNAME		"sn1"

#define	SN1_VERSION_1		1
#define	SN1_VERSION		SN1_VERSION_1

#define	SN1_LIB_NAME		"sn1_brand.so.1"
#define	SN1_LINKER_NAME		"ld.so.1"

#define	SN1_LIB		BRAND_NATIVE_DIR "usr/lib/64/" SN1_LIB_NAME
#define	SN1_LINKER	"/lib/64/" SN1_LINKER_NAME

#if defined(_KERNEL)

void sn1_brand_syscall_callback(void);
#endif /* _KERNEL */

#ifdef	__cplusplus
}
#endif

#endif	/* _SN1_BRAND_H */
