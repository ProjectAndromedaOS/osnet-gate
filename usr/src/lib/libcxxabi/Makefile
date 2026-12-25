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
# usr/src/lib/libcxxabi: libc++abi, the Itanium C++ ABI library of the
# C++ runtime (exceptions, RTTI, operator new and delete), from
# usr/src/contrib/llvm/libcxxabi (the sources and flags of its CMake
# build, with exceptions, POSIX threads and LLVM libunwind).  Installs:
#   /usr/lib/amd64/libc++abi.so.1             system/library/c++-runtime
#   /usr/sdk/lib/amd64/libc++abi.a            developer/library/c++-runtime
#   /usr/sdk/include/c++/v1/cxxabi.h and
#   __cxxabi_config.h                         developer/library/c++-runtime
# The libc++ headers it compiles with are those of the source tree and
# the configuration of libcxx.config.mk.  libc has no
# __cxa_thread_atexit_impl: cxa_thread_atexit.cpp uses its own
# implementation (HAVE___CXA_THREAD_ATEXIT_IMPL is not defined).
#
#   build.sh build=lib/libcxxabi install=lib/libcxxabi
#
# Built after lib/libunwind is installed (libc++abi.so.1 depends on
# libunwind.so.1 of DESTDIR), and installed before lib/libcxx is built.
#

.include <sunos.obj.mk>
.include "${.PARSEDIR}/../libcxx/libcxx.config.mk"

_ABI:=		${LLVM_SRC}/libcxxabi

LIB=		c++abi
SHLIB_MAJOR=	1
SRCS:=		${cxa_aux_runtime.cpp cxa_default_handlers.cpp \
		    cxa_demangle.cpp cxa_exception_storage.cpp cxa_guard.cpp \
		    cxa_handlers.cpp cxa_vector.cpp cxa_virtual.cpp \
		    stdlib_exception.cpp stdlib_stdexcept.cpp \
		    stdlib_typeinfo.cpp abort_message.cpp fallback_malloc.cpp \
		    private_typeinfo.cpp stdlib_new_delete.cpp \
		    cxa_exception.cpp cxa_personality.cpp \
		    cxa_thread_atexit.cpp:L:@s@${_ABI}/src/${s}@}
CPPFLAGS=	-I${LIBCXX_GENDIR} -I${LLVM_SRC}/libcxx/include \
		-I${_ABI}/include -I${LLVM_SRC}/libcxx/src \
		-I${LLVM_SRC}/libunwind/include \
		-D_LIBCXXABI_BUILDING_LIBRARY -D_LIBCPP_BUILDING_LIBRARY \
		-D_LIBCPP_AVAILABILITY_MINIMUM_HEADER_VERSION=2 \
		-D_LIBCPP_HAS_THREAD_API_PTHREAD -D_DEBUG
CXXFLAGS=	-std=c++23 -nostdinc++ -fstrict-aliasing -funwind-tables \
		-fvisibility=hidden -fsized-deallocation
DPSRCS=		${LIBCXX_GENHDRS}
LDADD=		-L${DESTDIR}/usr/lib/${MACHINE} -l:libunwind.so.1 \
		-L=/usr/lib/${MACHINE} -lc
LIBDIR=		/usr/lib/${MACHINE}
SDKLIBDIR=	/usr/sdk/lib/${MACHINE}
INCSRC=		${_ABI}/include
INCS!=		awk '/^set\(files/ { f = 1; next } f && /^[ \t]*\)/ { exit } \
		    f && NF && $$1 !~ /^\#/ { print $$1 }' \
		    ${_ABI}/include/CMakeLists.txt
INCSDIR=	/usr/sdk/include/c++/v1

.include <sunos.lib.mk>
