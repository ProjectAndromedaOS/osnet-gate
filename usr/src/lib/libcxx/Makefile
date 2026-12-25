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
# usr/src/lib/libcxx: libc++, the C++ standard library, from
# usr/src/contrib/llvm/libcxx (the sources and flags of its CMake build:
# ABI version 1, POSIX threads, filesystem, random device, localization,
# libc++abi as the ABI library, which provides operator new and delete).
# Installs:
#   /usr/lib/amd64/libc++.so.1        system/library/c++-runtime
#   /usr/sdk/lib/amd64/libc++.a       developer/library/c++-runtime
#   /usr/sdk/include/c++/v1           developer/library/c++-runtime
#     the headers of libcxx/include/CMakeLists.txt ("files"), the
#     generated __config_site and __assertion_handler (libcxx.config.mk)
#     and module.modulemap (module.modulemap.in, configured as
#     libcxx/include/CMakeLists.txt does)
# Not installed: the include-what-you-use mapping libcxx.imp (generated
# by a Python program of libcxx/utils) and the experimental library
# libc++experimental.a.
#
#   build.sh build=lib/libcxx install=lib/libcxx
#
# Built after lib/libcxxabi is installed (libc++.so.1 depends on
# libc++abi.so.1 of DESTDIR).
#

.include <sunos.obj.mk>
.include "${.PARSEDIR}/libcxx.config.mk"

_CXX:=		${LLVM_SRC}/libcxx

# The sources of libcxx/src/CMakeLists.txt with threads, the random
# device, localization and the filesystem library, without compiler-rt
# (int128_builtins.cpp) and with the new and delete of libc++abi; the
# shared utilities of LLVM libc (libc/shared, llvm-libc-common-utilities of
# runtimes/cmake/Modules/FindLibcCommonUtils.cmake) for from_chars.
LIB=		c++
SHLIB_MAJOR=	1
SRCS:=		${algorithm.cpp any.cpp bind.cpp call_once.cpp charconv.cpp \
		    chrono.cpp error_category.cpp exception.cpp expected.cpp \
		    filesystem/filesystem_clock.cpp \
		    filesystem/filesystem_error.cpp filesystem/path.cpp \
		    functional.cpp hash.cpp memory.cpp memory_resource.cpp \
		    new_handler.cpp new_helpers.cpp optional.cpp print.cpp \
		    random_shuffle.cpp ryu/d2fixed.cpp ryu/d2s.cpp ryu/f2s.cpp \
		    stdexcept.cpp string.cpp system_error.cpp typeinfo.cpp \
		    valarray.cpp variant.cpp vector.cpp verbose_abort.cpp \
		    atomic.cpp barrier.cpp condition_variable_destructor.cpp \
		    condition_variable.cpp future.cpp mutex_destructor.cpp \
		    mutex.cpp shared_mutex.cpp thread.cpp random.cpp \
		    fstream.cpp ios.cpp ios.instantiations.cpp iostream.cpp \
		    locale.cpp ostream.cpp regex.cpp strstream.cpp \
		    text_encoding.cpp filesystem/directory_entry.cpp \
		    filesystem/directory_iterator.cpp \
		    filesystem/operations.cpp \
		    filesystem/int128_builtins.cpp:L:@s@${_CXX}/src/${s}@}
CPPFLAGS=	-I${LIBCXX_GENDIR} -I${_CXX}/include -I${_CXX}/src \
		-I${LLVM_SRC}/libcxxabi/include -isystem ${LLVM_SRC}/libc \
		-DLIBC_NAMESPACE=__llvm_libc_common_utils \
		-D_LIBCPP_BUILDING_LIBRARY \
		-D_LIBCPP_AVAILABILITY_MINIMUM_HEADER_VERSION=2 \
		-D_LIBCPP_REMOVE_TRANSITIVE_INCLUDES -DLIBCXX_BUILDING_LIBCXXABI
CXXFLAGS=	-std=c++26 -nostdinc++ -faligned-allocation \
		-fvisibility-inlines-hidden -fvisibility=hidden \
		-fsized-deallocation
DPSRCS=		${LIBCXX_GENHDRS}
LDADD=		-L${DESTDIR}/usr/lib/${MACHINE} -l:libc++abi.so.1 \
		-L=/usr/lib/${MACHINE} -lm -lc
LIBDIR=		/usr/lib/${MACHINE}
SDKLIBDIR=	/usr/sdk/lib/${MACHINE}
INCSRC=		${_CXX}/include
INCS!=		awk '/^set\(files/ { f = 1; next } f && /^[ \t]*\)/ { exit } \
		    f && NF && $$1 !~ /^\#/ { print $$1 }' \
		    ${_CXX}/include/CMakeLists.txt
INCSDIR=	/usr/sdk/include/c++/v1
GENINCS=	${LIBCXX_GENHDRS} ${LIBCXX_GENDIR}/module.modulemap

${LIBCXX_GENDIR}/module.modulemap: ${_CXX}/include/module.modulemap.in \
    ${_LIBCXX_CF} ${.PARSEDIR:tA}/Makefile
	@mkdir -p ${.TARGET:H}
	echo 'LIBCXX_CONFIG_SITE_MODULE_ENTRY=textual header "__config_site"' \
	    > ${.TARGET}.vars
	awk -v ONLY=1 -f ${_LIBCXX_CF} ${.TARGET}.vars \
	    ${_CXX}/include/module.modulemap.in > ${.TARGET}.tmp
	rm -f ${.TARGET}.vars
	mv -f ${.TARGET}.tmp ${.TARGET}

.include <sunos.lib.mk>
