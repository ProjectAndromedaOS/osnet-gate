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
# Andromeda LLVM host build: helpers shared by the test suites (sourced;
# POSIX sh).  The suite sets WORK (an existing absolute directory, the
# output of workdir), LOG (its log directory) and JOBS before it calls the
# other functions.
# Every build runs with the make the build requires, TOOLDIR/bin/nbmake,
# in the LLVM tools directory; TOOLDIR and MAKECONF come from the
# environment and are passed, with the object directory as MAKEOBJDIR, on
# the make command line, where the build takes them
# (usr/src/tools/llvm/README.md).  NBM_TOOLS (default: this directory's
# parent), NBM_MAKECONF (default: MAKECONF) and NBM_FLAGS (default: none)
# select another tools directory and its gate's mk.conf, and add make
# options or variables, for a copy of the tree or for host values that
# mk.conf does not set.
# workdir PATH [DIR...]   validate the proposed work directory PATH
#                         before anything is written, and print its
#                         physical path; nothing is created (below)
# contract                check TOOLDIR and MAKECONF (exits 2 when one is
#                         missing)
# configured OBJDIR       OBJDIR holds the configuration records of the
#                         build (config/vars, config/build)
# nbm OBJDIR ARG...       TOOLDIR/bin/nbmake ARG... for OBJDIR
#
# result STATUS ID NAME   record a test: PASS, FAIL or NOT_RUN (NOT_RUN
#                         is not a failure); ID is the stable identity of
#                         the test, the number printed only its position.
#                         With LOG set, "ID STATUS" is also appended to
#                         LOG/results, the machine-readable result list
#                         (the WORK/*-before snapshots record the
#                         maintained inputs the results were obtained
#                         with)
# check ID NAME CMD...    PASS when CMD succeeds
# summary                 print the totals; returns the failure count
# none S, same S T        S is empty; S equals T
# mark                    set the reference time of newer
# newer DIR [find preds]  files below DIR modified since mark, sorted
# snapshot DIR OUT        path, size and CRC of every file and directory
# mk OBJDIR LOG ARG...    nbm OBJDIR -j JOBS ARG... into LOG/LOG, timed
#                         (LOG/times); returns make's status
# dry OBJDIR LOG ARG...   the same with -n: what make would do
# actions LOGFILE         the targets a -j run made or would make, sorted:
#                         bmake prints "--- TARGET ---" before the
#                         commands of each target in parallel mode
# describe OBJDIR OUT     the build description (tests/describe.mk, read
#                         after the Makefile)
# users OBJDIR FILE...    objects whose dependency file names one of FILE
# archives_of DESC OBJ... archives holding one of OBJ (DESC: describe)
# programs_of DESC F...   executables linking one of F (objects or
#                         archives), directly or through an OBJECTS
#                         component
# expect_actions LOG DESC FILE...
#                         the actions of LOG are FILE (objects or other
#                         targets), the archives holding those objects,
#                         the executables linking them and the TableGen
#                         rules those executables run, among the files
#                         that exist (what the goal builds); symbolic
#                         links among the actions (aliases, which a dry
#                         run lists after a relink) are not compared
# The incremental checks of a built object directory (the suite sets A,
# the object directory, DESC, its description, and GOAL, the target):
# touched ID NAME FILE TARGET...
#                         FILE touched, then its time put back; the dry
#                         run of GOAL must list exactly TARGET and what
#                         depends on it (expect_actions)
# real ID NAME TARGET...  build GOAL; the actions must be exactly TARGET
#                         and what depends on it
# stamps_of FILE...       the TableGen stamps whose dependency file names
#                         one of FILE
#
# save FILE               keep the content and time of a maintained FILE
#                         that a test changes (WORK/saved); restore_all
#                         (run on exit) puts back the content of every
#                         saved file
# restore FILE            put back the content of FILE (its time is now:
#                         make sees a change and rebuilds what the test
#                         changed); restore_time FILE then puts back its
#                         modification time, once the rebuild is done
#
# workdir PATH [DIR...]
#	PATH may be relative to the current directory, and its last
#	components need not exist.  It is refused (a message, status 2)
#	when it is empty or has a . or .. component (their textual and
#	physical meanings differ through symbolic links), when one of its
#	components exists but is not a directory (a file, or a symbolic
#	link that does not lead to a directory), when it exists and is not
#	an empty directory, and when it is inside, equal to or contains a
#	protected directory: the checkout (usr/src/../..), each DIR (the
#	suite's object directories) and those the build configuration
#	names: TOOLDIR, MAKEOBJDIRPREFIX, MAKEOBJDIR, the ccache directory
#	(CCACHE_DIR of MAKECONF or the environment, or the directory that
#	HOST_LAUNCHER reports when it is ccache).  The comparison is on
#	physical paths: the deepest existing ancestor of PATH and every
#	existing protected directory are resolved with cd -P, so a symbolic
#	link into a protected directory is seen through.  The suite creates
#	the printed directory only after every other precondition holds.
#

TESTS=${TESTS:-$(cd "$(dirname "$0")" && pwd -P)}
NBM_TOOLS=${NBM_TOOLS:-$(cd "$TESTS/.." && pwd -P)}
NBM_FLAGS=${NBM_FLAGS:-}
fails=0
notrun=0
n=0

result() {
	n=$((n + 1))
	printf '%s T%02d %s %s\n' "$1" "$n" "$2" "$3"
	[ -z "${LOG:-}" ] || printf '%s %s\n' "$2" "$1" >> "$LOG/results"
	case $1 in
	PASS) ;;
	NOT_RUN) notrun=$((notrun + 1)) ;;
	*) fails=$((fails + 1)) ;;
	esac
}
check() {
	ck_id=$1 ck_name=$2
	shift 2
	if "$@"; then result PASS "$ck_id" "$ck_name"
	else result FAIL "$ck_id" "$ck_name"; fi
}
summary() {
	echo "$((n - fails - notrun))/$n passed, $notrun not run;" \
	    "logs in $LOG"
	return $fails
}
none() { [ -z "$1" ]; }
same() { [ "$1" = "$2" ]; }
_protected() {
	printf '%s\n' "${TOOLDIR:-}" "${MAKEOBJDIRPREFIX:-}" \
	    "${MAKEOBJDIR:-}" "${CCACHE_DIR:-}"
	[ -n "${MAKECONF:-}" ] && [ -f "$MAKECONF" ] &&
	    [ -x "${TOOLDIR:-}/bin/nbmake" ] || return 0
	pr_c=$("$TOOLDIR/bin/nbmake" -r -f "$MAKECONF" \
	    -V '${CCACHE_DIR:U}' 2>/dev/null) || pr_c=
	pr_l=$("$TOOLDIR/bin/nbmake" -r -f "$MAKECONF" \
	    -V '${HOST_LAUNCHER:U}' 2>/dev/null) || pr_l=
	printf '%s\n' "$pr_c"
	case $pr_l in
	*/ccache)
		[ ! -x "$pr_l" ] || CCACHE_DIR=${pr_c:-${CCACHE_DIR:-}} \
		    "$pr_l" -k cache_dir 2>/dev/null || :
		;;
	esac
}
workdir() {
	wd_0=$1
	shift
	wd_e() { echo "WORKDIR $wd_0: $*" >&2; return 2; }
	[ -n "$wd_0" ] || { echo "WORKDIR is empty" >&2; return 2; }
	case /$wd_0/ in
	*/./*|*/../*) wd_e "a . or .. component is refused"; return 2 ;;
	esac
	case $wd_0 in
	/*) wd_p=$wd_0 ;;
	*) wd_p=$(pwd -P)/$wd_0 ;;
	esac
	wd_p=$(printf '%s\n' "$wd_p" | tr -s /)
	while :; do
		case $wd_p in
		?*/) wd_p=${wd_p%/} ;;
		*) break ;;
		esac
	done
	# The deepest existing ancestor, resolved; the rest kept.
	wd_d=$wd_p wd_r=
	while [ ! -d "$wd_d" ]; do
		if [ -e "$wd_d" ] || [ -h "$wd_d" ]; then
			wd_e "$wd_d exists and is not a directory"
			return 2
		fi
		wd_r=/${wd_d##*/}$wd_r
		wd_d=${wd_d%/*}
		[ -n "$wd_d" ] || wd_d=/
	done
	wd_a=$(cd "$wd_d" && pwd -P) ||
	    { wd_e "cannot resolve $wd_d"; return 2; }
	[ "$wd_a" != / ] || wd_a=
	wd_a=$wd_a$wd_r
	[ -n "$wd_a" ] || { wd_e "the root directory is refused"; return 2; }
	if [ -z "$wd_r" ] && [ -n "$(ls -A "$wd_a")" ]; then
		wd_e "not empty"
		return 2
	fi
	wd_top=$(cd "$TESTS/../../../../.." && pwd -P)
	wd_s=$IFS
	IFS='
'
	# shellcheck disable=SC2046
	set -- "$wd_top" "$@" $(_protected)
	IFS=$wd_s
	for wd_x in "$@"; do
		case $wd_x in
		''|*'$'*) continue ;;
		esac
		[ ! -d "$wd_x" ] || wd_x=$(cd "$wd_x" && pwd -P)
		[ "$wd_x" != / ] || continue
		case $wd_a/ in
		"$wd_x"/*) wd_e "inside the protected directory $wd_x"
			return 2 ;;
		esac
		case $wd_x/ in
		"$wd_a"/*) wd_e "contains the protected directory $wd_x"
			return 2 ;;
		esac
	done
	printf '%s\n' "$wd_a"
}
mark() {
	sleep 1
	touch "$WORK/marker"
	sleep 1
}
newer() {
	nw_d=$1
	shift
	[ -d "$nw_d" ] || return 0
	find "$nw_d" -type f -newer "$WORK/marker" "$@" | sort
}
snapshot() {
	(cd "$1" && find . -type f -exec cksum {} + | sort -k 3 &&
	    find . -type d | sort) > "$2"
}
contract() {
	[ -n "${TOOLDIR:-}" ] && [ -x "$TOOLDIR/bin/nbmake" ] || {
		echo "TOOLDIR must name the host tool directory" \
		    "(TOOLDIR/bin/nbmake, usr/src/tools/bmake)" >&2
		exit 2
	}
	[ -n "${MAKECONF:-}" ] && [ -f "$MAKECONF" ] || {
		echo "MAKECONF must name the build configuration file" >&2
		exit 2
	}
}
configured() {
	[ -f "$1/config/vars" ] && [ -f "$1/config/build" ]
}
nbm() {
	nb_o=$1
	shift
	# shellcheck disable=SC2086
	(cd "$NBM_TOOLS" || exit 2
	unset MAKEOBJDIRPREFIX MAKEOBJDIR
	exec "$TOOLDIR/bin/nbmake" MAKECONF="${NBM_MAKECONF:-$MAKECONF}" \
	    TOOLDIR="$TOOLDIR" MAKEOBJDIRPREFIX= MAKEOBJDIR="$nb_o" \
	    $NBM_FLAGS "$@")
}
mk() {
	mk_o=$1 mk_l=$2
	shift 2
	echo "+ MAKEOBJDIR=$mk_o nbmake $NBM_FLAGS -j $JOBS $*" > "$LOG/$mk_l"
	mk_t0=$(date +%s)
	nbm "$mk_o" -j "$JOBS" "$@" >> "$LOG/$mk_l" 2>&1
	mk_r=$?
	echo "$mk_l $(($(date +%s) - mk_t0))s rc=$mk_r" >> "$LOG/times"
	return $mk_r
}
dry() {
	dr_o=$1 dr_l=$2
	shift 2
	echo "+ MAKEOBJDIR=$dr_o nbmake $NBM_FLAGS -n -j $JOBS $*" \
	    > "$LOG/$dr_l"
	nbm "$dr_o" -n -j "$JOBS" "$@" >> "$LOG/$dr_l" 2>&1
}
actions() {
	# bmake -j prints "--- TARGET ---" before each job; when another
	# job's output ends without a newline the header follows it on the
	# same line, so headers are found anywhere in a line.
	awk '{
		while (match($0, /--- [^ ]+ ---/)) {
			print substr($0, RSTART + 4, RLENGTH - 8)
			$0 = substr($0, RSTART + RLENGTH)
		}
	}' "$1" | sort -u
}
describe() {
	nbm "$1" -f Makefile -f "$TESTS/describe.mk" describe > "$2"
}
users() {
	us_o=$1
	shift
	us_p=
	for us_f in "$@"; do us_p="$us_p -e $us_f"; done
	# grep finds the candidates quickly; awk matches whole paths.
	# shellcheck disable=SC2086
	find "$us_o/obj" -name '*.o.d' -exec grep -l -F $us_p {} + |
	    sort > "$WORK/candidates"
	[ -s "$WORK/candidates" ] || return 0
	# shellcheck disable=SC2046
	awk -v want="$*" '
	BEGIN { n = split(want, w, " "); for (i = 1; i <= n; i++) f[w[i]] = 1 }
	FNR == 1 { hit = 0 }
	!hit {
		for (i = 1; i <= NF; i++) {
			t = $i
			sub(/:$/, "", t)
			if (t in f) {
				o = FILENAME
				sub(/\.d$/, "", o)
				print o
				hit = 1
				break
			}
		}
	}' $(cat "$WORK/candidates") | sort -u
}
archives_of() {
	ao_d=$1
	shift
	awk -v want="$*" '
	BEGIN { n = split(want, w, " "); for (i = 1; i <= n; i++) f[w[i]] = 1 }
	$1 == "O" && NF == 3 && ($3 in f) { hit[$2] = 1 }
	$1 == "A" && NF == 3 { a[$2] = $3 }
	END { for (c in hit) if (c in a) print a[c] }' "$ao_d" | sort -u
}
programs_of() {
	po_d=$1
	shift
	awk -v want="$*" '
	BEGIN { n = split(want, w, " "); for (i = 1; i <= n; i++) f[w[i]] = 1 }
	$1 == "C" { kind[$2] = $3 }
	$1 == "O" && NF == 3 && ($3 in f) { hit[$2] = 1 }
	$1 == "A" && NF == 3 && ($3 in f) { hit[$2] = 1 }
	$1 == "N" && NF == 3 { link[$2] = link[$2] " " $3 }
	$1 == "P" && NF == 3 && !($2 in exe) { exe[$2] = $3 }
	END {
		for (c in exe) {
			use = (c in hit)
			n = split(link[c], l, " ")
			for (j = 1; j <= n && !use; j++)
				use = (l[j] in hit)
			if (use)
				print exe[c]
		}
	}' "$po_d" | sort -u
}
expect_actions() {
	ea_l=$1 ea_d=$2
	shift 2
	ea_a=$(archives_of "$ea_d" "$@")
	# shellcheck disable=SC2086
	ea_p=$(programs_of "$ea_d" "$@" $ea_a)
	# shellcheck disable=SC2086
	# shellcheck disable=SC2086
	ea_s=$(awk -v want="$(echo $ea_p)" '
	BEGIN { n = split(want, w, " "); for (i = 1; i <= n; i++) f[w[i]] = 1 }
	$1 == "G" && ($3 in f) { print $2 }' "$ea_d")
	# Products the goal does not build (absent from the object
	# directory) are not expected.
	# shellcheck disable=SC2086
	ea_w=$(printf '%s\n' "$@" $ea_a $ea_p $ea_s | sort -u |
	    while read -r ea_t; do
		if [ -e "$ea_t" ] || [ -h "$ea_t" ]; then echo "$ea_t"; fi
	done)
	ea_g=$(actions "$ea_l" | while read -r ea_t; do
		[ -h "$ea_t" ] || echo "$ea_t"
	done)
	if [ "$ea_g" = "$ea_w" ]; then return 0; fi
	{
		echo "expected:"
		echo "$ea_w"
		echo "actions:"
		echo "$ea_g"
	} > "$ea_l.expect"
	return 1
}
_saved() {
	printf '%s/saved/%s' "$WORK" "$(printf '%s' "$1" | tr '/' '%')"
}
# save precedes a change of the file and restore writes it back; both wait
# one second first.  make compares whole-second times: a file written in
# the second in which the preceding build made a target that depends on
# it is not newer than that target, and the change would be missed.
save() {
	mkdir -p "$WORK/saved"
	cp -p "$1" "$(_saved "$1")" && printf '%s\n' "$1" >> "$WORK/saved.list"
	sleep 1
}
restore() {
	sleep 1
	cat "$(_saved "$1")" > "$1"
}
restore_time() {
	touch -r "$(_saved "$1")" "$1"
}
restore_all() {
	[ -f "$WORK/saved.list" ] || return 0
	while read -r ra_f; do
		cmp -s "$(_saved "$ra_f")" "$ra_f" || restore "$ra_f"
	done < "$WORK/saved.list"
}
touched() {
	tc_id=$1 tc_name=$2 tc_f=$3
	shift 3
	save "$tc_f"
	sleep 1
	touch "$tc_f"
	dry "$A" "$tc_id.log" "$GOAL"
	tc_r=$?
	restore_time "$tc_f"
	if [ $tc_r -eq 0 ] && [ $# -gt 0 ] &&
	    expect_actions "$LOG/$tc_id.log" "$DESC" "$@"; then
		result PASS "$tc_id" "$tc_name ($# objects)"
	else
		result FAIL "$tc_id" "$tc_name"
	fi
}
stamps_of() {
	sf_p=
	for sf_f in "$@"; do sf_p="$sf_p -e $sf_f"; done
	# shellcheck disable=SC2086
	find "$A/tblgen" -name '*.stamp.d' -exec grep -l -F $sf_p {} + |
	    sed 's/\.d$//' | sort
}
real() {
	rl_id=$1 rl_name=$2
	shift 2
	mk "$A" "$rl_id.log" "$GOAL"
	rl_r=$?
	if [ $rl_r -eq 0 ] && [ $# -gt 0 ] &&
	    expect_actions "$LOG/$rl_id.log" "$DESC" "$@"; then
		result PASS "$rl_id" "$rl_name ($# targets)"
	else
		result FAIL "$rl_id" "$rl_name"
	fi
}

