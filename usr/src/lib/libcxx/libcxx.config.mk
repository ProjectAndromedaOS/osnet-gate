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
# libcxx.config.mk: the configuration of libc++, generated into
# ${.OBJDIR}/include by the components that compile with the libc++
# headers (lib/libcxx and lib/libcxxabi), after <sunos.obj.mk>:
#   __config_site        libcxx/include/__config_site.in, configured as
#                        configure_file(@ONLY) of libcxx/include/
#                        CMakeLists.txt does, with LIBCXX_CONFIG_SITE
#   __assertion_handler  a copy of the default assertion handler,
#                        libcxx/vendor/llvm/default_assertion_handler.in
# LIBCXX_CONFIG_SITE holds the values of libcxx/CMakeLists.txt for the
# Andromeda platform: its defaults (ABI version 1, namespace __1, no
# time zone database, hardening "none", assertion semantic
# "hardening_dependent", the std_thread PSTL backend) and the POSIX
# threads API.  The ABI is a property of the platform: nothing here is
# configured by mk.conf.
#

LLVM_SRC:=	${_SRC_TOP_}/contrib/llvm
LIBCXX_GENDIR:=	${.OBJDIR:tA}/include
LIBCXX_GENHDRS=	${LIBCXX_GENDIR}/__config_site \
		${LIBCXX_GENDIR}/__assertion_handler

LIBCXX_CONFIG_SITE= \
	_LIBCPP_ABI_VERSION=1 \
	_LIBCPP_ABI_NAMESPACE=__1 \
	_LIBCPP_ABI_FORCE_ITANIUM=0 \
	_LIBCPP_ABI_FORCE_MICROSOFT=0 \
	_LIBCPP_HAS_THREADS=1 \
	_LIBCPP_HAS_MONOTONIC_CLOCK=1 \
	_LIBCPP_HAS_MUSL_LIBC=0 \
	_LIBCPP_HAS_THREAD_API_PTHREAD=1 \
	_LIBCPP_HAS_THREAD_API_EXTERNAL=0 \
	_LIBCPP_HAS_THREAD_API_WIN32=0 \
	_LIBCPP_HAS_THREAD_API_C11=0 \
	_LIBCPP_HAS_VENDOR_AVAILABILITY_ANNOTATIONS=0 \
	_LIBCPP_HAS_FILESYSTEM=1 \
	_LIBCPP_HAS_RANDOM_DEVICE=1 \
	_LIBCPP_HAS_LOCALIZATION=1 \
	_LIBCPP_HAS_UNICODE=1 \
	_LIBCPP_HAS_WIDE_CHARACTERS=1 \
	_LIBCPP_HAS_TIME_ZONE_DATABASE=0 \
	_LIBCPP_INSTRUMENTED_WITH_ASAN=0 \
	_LIBCPP_PSTL_BACKEND_STD_THREAD=1 \
	_LIBCPP_HARDENING_MODE_DEFAULT=2 \
	_LIBCPP_ASSERTION_SEMANTIC_DEFAULT=2 \
	_LIBCPP_LIBC_PICOLIBC=0 \
	_LIBCPP_LIBC_NEWLIB=0 \
	_LIBCPP_LIBC_LLVM_LIBC=0

_LIBCXX_CF=	${_SRC_TOP_}/tools/mk/configure-file.awk
_LIBCXX_CFG:=	${.PARSEDIR:tA}/libcxx.config.mk

${LIBCXX_GENDIR}/__config_site: ${LLVM_SRC}/libcxx/include/__config_site.in \
    ${_LIBCXX_CF} ${_LIBCXX_CFG}
	@mkdir -p ${.TARGET:H}
	printf '%s\n' ${LIBCXX_CONFIG_SITE} > ${.TARGET}.vars
	awk -v ONLY=1 -f ${_LIBCXX_CF} ${.TARGET}.vars \
	    ${LLVM_SRC}/libcxx/include/__config_site.in > ${.TARGET}.tmp
	rm -f ${.TARGET}.vars
	mv -f ${.TARGET}.tmp ${.TARGET}

${LIBCXX_GENDIR}/__assertion_handler: \
    ${LLVM_SRC}/libcxx/vendor/llvm/default_assertion_handler.in
	@mkdir -p ${.TARGET:H}
	cp ${.ALLSRC} ${.TARGET}.tmp
	mv -f ${.TARGET}.tmp ${.TARGET}
