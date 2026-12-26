#!/bin/sh
#
# This file and its contents are supplied under the terms of the
# Common Development and Distribution License ("CDDL"), version 1.0.
# You may only use this file in accordance with the terms of version
# 1.0 of the CDDL.
#
# A full copy of the text of the CDDL should have accompanied this
# source.  A copy of the CDDL is also available via the Internet at
# http://www.illumos.org/license/CDDL.
#

#
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

#
# Run the build infrastructure tests with run(1) from the source tree.
#

case $0 in
*/*)	dir=${0%/*} ;;
*)	dir=. ;;
esac
suite=$(cd "$dir/.." && pwd -P) || exit 1
runner=$suite/../test-runner/cmd/run

[ -f "$runner" ] || { echo "mk-test: $runner is missing" >&2; exit 1; }
exec python3 "$runner" -c "$suite/runfiles/default.run" -i "$suite" "$@"
