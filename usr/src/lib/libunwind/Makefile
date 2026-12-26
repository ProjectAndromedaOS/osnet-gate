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
# Built and installed before lib/libcxxabi, which links with it.
#

.include <sunos.obj.mk>

LLVM_SRC:=	${_SRC_TOP_}/contrib/llvm
_UNW:=		${LLVM_SRC}/libunwind

LIB=		unwind
SHLIB_MAJOR=	1
SRCS:=		${libunwind.cpp Unwind-EHABI.cpp Unwind-seh.cpp \
		    UnwindLevel1.c UnwindLevel1-gcc-ext.c Unwind-sjlj.c \
		    Unwind-wasm.c UnwindRegistersRestore.S \
		    UnwindRegistersSave.S:L:@s@${_UNW}/src/${s}@}
CPPFLAGS=	-I${_UNW}/include -D_LIBUNWIND_IS_NATIVE_ONLY -D_DEBUG
CFLAGS=		-std=c99 -fexceptions -funwind-tables -Werror=return-type
CXXFLAGS=	-std=c++17 -nostdinc++ -fstrict-aliasing -funwind-tables \
		-fno-exceptions -fno-rtti -Werror=return-type
LDADD=		-L=/usr/lib/${MACHINE} -lc
LIBDIR=		/usr/lib/${MACHINE}
SDKLIBDIR=	/usr/sdk/lib/${MACHINE}
INCSRC=		${_UNW}/include
INCS!=		awk '/^set\(files/ { f = 1; next } f && /^[ \t]*\)/ { exit } \
		    f && NF && $$1 !~ /^\#/ { print $$1 }' \
		    ${_UNW}/include/CMakeLists.txt
INCSDIR=	/usr/sdk/include

.include <sunos.lib.mk>
