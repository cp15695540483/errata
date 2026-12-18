#!/usr/bin/env bash
# Smoke test for cmd/errata: the CLI layer the unit tests cannot reach.
# Runs from the repository root; exits non-zero if any assertion fails.
set -u
cd "$(dirname "$0")/.." || exit 1

TMP="_build/e2e"
rm -rf "$TMP"
mkdir -p "$TMP"

pass=0
fail=0
skip=0

# Print each assertion as it runs when ERRATA_E2E_TRACE=1. Without it a passing
# assertion leaves no trace, and a CI log can only show that the script ended
# without failures, not that a particular assertion was reached at all.
note() {
  if [ "${ERRATA_E2E_TRACE:-0}" = "1" ]; then
    printf "RUN %s\n" "$1"
  fi
  return 0
}

# An assertion that could not be given a fair input. It is counted apart from a
# pass and printed, so a skip shows up in the log and in the total instead of
# looking like a success.
skip_note() {
  skip=$((skip + 1))
  printf "SKIPPED %s (%s)\n" "$1" "$2"
}

check() {
  name="$1"
  want="$2"
  got="$3"
  note "$name"
  if printf "%s" "$got" | grep -qF -- "$want"; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    printf "FAIL %s\n  want: %s\n  got:  %s\n" "$name" "$want" "$got"
  fi
}

# The mirror of `check`: the needle must be absent.
refute() {
  name="$1"
  needle="$2"
  got="$3"
  note "$name"
  if printf "%s" "$got" | grep -qF -- "$needle"; then
    fail=$((fail + 1))
    printf "FAIL %s\n  unexpected: %s\n  got:  %s\n" "$name" "$needle" "$got"
  else
    pass=$((pass + 1))
  fi
}

assert_file() {
  name="$1"
  want="$2"
  file="$3"
  note "$name"
  got=$(cat "$file" 2>/dev/null || true)
  if [ "$got" = "$want" ]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    printf "FAIL %s\n  want: %s\n  got:  %s\n" "$name" "$want" "$got"
  fi
}

assert_no_file() {
  name="$1"
  file="$2"
  note "$name"
  if [ -e "$file" ]; then
    fail=$((fail + 1))
    printf "FAIL %s\n  unexpected: %s\n" "$name" "$file"
  else
    pass=$((pass + 1))
  fi
}

# A read-only target is the cheapest way to force a failed write, but it only
# fails when the process cannot override the attribute: root on Linux writes
# through a 444 file, and so can a Windows token that holds the backup
# privilege. Probe the permission model itself instead of guessing: if appending
# to a 444 file succeeds, any assertion built on that construct would pass for
# the wrong reason.
permissions_block_write() {
  probe="$TMP/perm-probe"
  printf "x\n" > "$probe" 2>/dev/null || return 1
  chmod 444 "$probe" 2>/dev/null || true
  if ( printf "y" >> "$probe" ) 2>/dev/null; then
    chmod 644 "$probe" 2>/dev/null || true
    return 1
  fi
  chmod 644 "$probe" 2>/dev/null || true
  return 0
}

case "$(uname -s 2>/dev/null || echo unknown)" in
  Linux*) if [ "$(id -u 2>/dev/null || echo 0)" = "0" ]; then
    elevated=1
  else
    elevated=0
  fi ;;
  *) if net session >/dev/null 2>&1; then elevated=1; else elevated=0; fi ;;
esac
printf "e2e: %s uid=%s elevated=%s\n" \
  "$(uname -s 2>/dev/null || echo unknown)" \
  "$(id -u 2>/dev/null || echo '?')" "$elevated"

# 1. render prints a header and a caret
out=$(moon run cmd/errata -- render '{"level":"error","error_code":4014,"loc":"1:9-1:10","message":"Expr Type Mismatch"}' 'let y = x + 1' 2>&1)
check "render header" "error[4014]: Expr Type Mismatch" "$out"
check "render caret" "╰─ Expr Type Mismatch" "$out"

# 2. dry-run prints a diff and does not write
printf "let y = x + 1\n" > "$TMP/demo.mbt"
printf "%s\t8\t1\ty\n" "$TMP/demo.mbt" > "$TMP/fix.tsv"
out=$(moon run cmd/errata -- fix "$TMP/fix.tsv" 2>&1)
check "dry-run minus" "-let y = x + 1" "$out"
check "dry-run plus" "+let y = y + 1" "$out"
assert_file "dry-run leaves the file alone" "let y = x + 1" "$TMP/demo.mbt"

# 3. --write applies and reports the count
out=$(moon run cmd/errata -- fix "$TMP/fix.tsv" --write 2>&1)
check "write reports applied" "1 applied, 0 refused, 0 failed" "$out"
assert_file "write changes the file" "let y = y + 1" "$TMP/demo.mbt"
assert_no_file "a landed write removes its backup" "$TMP/demo.mbt.errata-backup"

# 4. a second run is a no-op
out=$(moon run cmd/errata -- fix "$TMP/fix.tsv" --write 2>&1)
check "second run unchanged" "unchanged" "$out"
assert_file "second run keeps the text" "let y = y + 1" "$TMP/demo.mbt"

# 5. an empty manifest reports no fixes
: > "$TMP/empty.tsv"
out=$(moon run cmd/errata -- fix "$TMP/empty.tsv" 2>&1)
check "empty manifest" "no fixes" "$out"

# 6. a missing manifest is reported, not crashed on
out=$(moon run cmd/errata -- fix "$TMP/nope.tsv" 2>&1)
check "missing manifest" "cannot read" "$out"

# 7. a negative range is refused and the file is untouched
printf "abc\n" > "$TMP/t.mbt"
printf "%s\t-1\t1\tX\n" "$TMP/t.mbt" > "$TMP/neg.tsv"
out=$(moon run cmd/errata -- fix "$TMP/neg.tsv" --write 2>&1)
check "negative range refused" "outside the file" "$out"
assert_file "refused set leaves the file alone" "abc" "$TMP/t.mbt"

# 8. no arguments prints usage
out=$(moon run cmd/errata 2>&1)
check "usage" "usage: errata" "$out"

# 9. --help prints the same usage text
out=$(moon run cmd/errata -- --help 2>&1)
check "help flag" "usage: errata" "$out"
check "help lists commands" "commands:" "$out"

# 10. exit status is 0 for applied, unchanged and refused alike
moon run cmd/errata -- fix "$TMP/nope.tsv" >/dev/null 2>&1
if [ $? -eq 0 ]; then
  pass=$((pass + 1))
else
  fail=$((fail + 1))
  printf "FAIL %s\n" "a missing manifest must still exit 0"
fi
printf "abc\n" > "$TMP/e.mbt"
printf "%s\t-1\t1\tX\n" "$TMP/e.mbt" > "$TMP/e.tsv"
moon run cmd/errata -- fix "$TMP/e.tsv" --write >/dev/null 2>&1
if [ $? -eq 0 ]; then
  pass=$((pass + 1))
else
  fail=$((fail + 1))
  printf "FAIL %s\n" "a refused set must still exit 0"
fi

# 11. a file that is not valid UTF-8 is refused, and its bytes are left alone
printf 'abc\xd6\xd0\n' > "$TMP/u.mbt"
printf "%s\t1\t1\tZ\n" "$TMP/u.mbt" > "$TMP/u.tsv"
out=$(moon run cmd/errata -- fix "$TMP/u.tsv" --write 2>&1)
check "non-UTF-8 refused" "not UTF-8" "$out"
hex=$(od -An -tx1 "$TMP/u.mbt" | tr -d " \n")
if [ "$hex" = "616263d6d00a" ]; then
  pass=$((pass + 1))
else
  fail=$((fail + 1))
  printf "FAIL %s\n  want: 616263d6d00a\n  got:  %s\n" "non-UTF-8 bytes must not change" "$hex"
fi

# 12. a refused file in a write run leaves every file alone
printf "aaa\n" > "$TMP/w1.mbt"
printf "bbb\n" > "$TMP/w2.mbt"
printf "%s\t0\t1\tX\n%s\t99\t1\tZ\n" "$TMP/w1.mbt" "$TMP/w2.mbt" > "$TMP/w.tsv"
out=$(moon run cmd/errata -- fix "$TMP/w.tsv" --write 2>&1)
check "transaction reports the failing file" "outside the file" "$out"
assert_file "transaction leaves the first file alone" "aaa" "$TMP/w1.mbt"
assert_file "transaction leaves the second file alone" "bbb" "$TMP/w2.mbt"

# 13. a snapshot column stops a re-run from applying twice
printf "abc\n" > "$TMP/s.mbt"
snap=$(moon run cmd/errata -- snapshot "$TMP/s.mbt" 2>&1 | tail -1)
printf "%s\t1\t0\tX\t%s\n" "$TMP/s.mbt" "$snap" > "$TMP/s.tsv"
out=$(moon run cmd/errata -- fix "$TMP/s.tsv" --write 2>&1)
check "snapshot run applies" "1 applied" "$out"
out=$(moon run cmd/errata -- fix "$TMP/s.tsv" --write 2>&1)
check "snapshot refuses the re-run" "changed since this fix set was produced" "$out"
check "snapshot refusal counts nothing applied" "0 applied, 1 refused, 0 failed" "$out"
assert_file "snapshot keeps the file at one insertion" "aXbc" "$TMP/s.mbt"

# 13b. the same snapshot is checked without --write. A preview must reach the same
# verdict as a write run: a diff printed for a set the write run refuses promises
# an edit that will never land, which is what README's re-run sentence describes.
out=$(moon run cmd/errata -- fix "$TMP/s.tsv" 2>&1)
check "a dry run refuses the stale set" "changed since this fix set was produced" "$out"
check "a dry run counts the refusal" "0 applied, 1 refused, 0 failed" "$out"
refute "a dry run prints no diff for a stale set" "@@ -1,1" "$out"
assert_file "a dry run leaves the stale target alone" "aXbc" "$TMP/s.mbt"

# 13c. a file edited outside the tool is stale in a dry run as well, so the check
# does not depend on the previous run having been this tool's own write.
printf "edited by hand\n" > "$TMP/s2.mbt"
snap2=$(moon run cmd/errata -- snapshot "$TMP/s2.mbt" 2>&1 | tail -1)
printf "%s\t0\t1\tE\t%s\n" "$TMP/s2.mbt" "$snap2" > "$TMP/s2.tsv"
printf "changed by hand\n" > "$TMP/s2.mbt"
out=$(moon run cmd/errata -- fix "$TMP/s2.tsv" 2>&1)
check "a hand-edited target is stale in a dry run" "changed since this fix set was produced" "$out"
refute "a hand-edited target gets no diff" "@@ -1,1" "$out"
assert_file "a hand-edited target keeps its bytes" "changed by hand" "$TMP/s2.mbt"

# 13. a write failure is counted separately from a refusal. The failure is
# forced by occupying the backup path with a directory instead of with a
# permission bit: that fails for every user, so the count is exercised even on a
# runner that could write through a read-only attribute.
printf "abc\n" > "$TMP/ro.mbt"
mkdir "$TMP/ro.mbt.errata-backup"
printf "%s\t1\t1\tQ\n" "$TMP/ro.mbt" > "$TMP/ro.tsv"
out=$(moon run cmd/errata -- fix "$TMP/ro.tsv" --write 2>&1)
check "write failure is counted" "1 failed" "$out"
assert_file "write failure leaves the refused target alone" "abc" "$TMP/ro.mbt"

# 14. a failed write rolls back the files already written
printf "aaa\n" > "$TMP/r1.mbt"
printf "bbb\n" > "$TMP/r2.mbt"
printf "%s\t0\t1\tX\n%s\t0\t1\tY\n" "$TMP/r1.mbt" "$TMP/r2.mbt" > "$TMP/rollback.tsv"
mkdir "$TMP/r2.mbt.errata-backup"
out=$(moon run cmd/errata -- fix "$TMP/rollback.tsv" --write 2>&1)
check "rollback reports the failing file" "cannot write" "$out"
assert_file "rollback restores the first file" "aaa" "$TMP/r1.mbt"
assert_no_file "rollback removes the backup of the restored file" "$TMP/r1.mbt.errata-backup"

# 15. a failed write never leaves a truncated target: the bytes stay and the
# backup that makes a manual restore possible is kept and named. A read-only
# target fails at open, so the bytes survive on their own; the point of the
# assertion is that the backup exists at all, which it does not without one.
# Only run this when the probe shows the attribute actually blocks a write,
# because a process that can override it would write straight through and turn
# the test into a false pass. Otherwise say so out loud.
printf "keep me\n" > "$TMP/k1.mbt"
printf "%s\t0\t4\tXXXX\n" "$TMP/k1.mbt" > "$TMP/k1.tsv"
if permissions_block_write; then
  chmod 444 "$TMP/k1.mbt"
  out=$(moon run cmd/errata -- fix "$TMP/k1.tsv" --write 2>&1)
  check "truncation guard reports the failure" "cannot write" "$out"
  assert_file "truncation guard keeps the bytes" "keep me" "$TMP/k1.mbt"
  check "truncation guard names the backup" "left a backup at" "$out"
  assert_file "the kept backup holds the original bytes" "keep me" "$TMP/k1.mbt.errata-backup"
  chmod 644 "$TMP/k1.mbt"
  rm -f "$TMP/k1.mbt.errata-backup"
else
  skip_note "truncation guard reports the failure" "an append to a 444 file succeeded, elevated=$elevated"
  skip_note "truncation guard keeps the bytes" "an append to a 444 file succeeded, elevated=$elevated"
  skip_note "truncation guard names the backup" "an append to a 444 file succeeded, elevated=$elevated"
  skip_note "the kept backup holds the original bytes" "an append to a 444 file succeeded, elevated=$elevated"
fi

# 16. the same guarantee without leaning on permissions: when the backup cannot
# be made, the write must be refused before the target is touched. Occupying the
# backup path with a directory fails on every platform and for every user, root
# and administrator included, because no write API can create a file where a
# directory already sits. This is the construct the elevated case needs.
printf "keep me\n" > "$TMP/p1.mbt"
printf "%s\t0\t4\tXXXX\n" "$TMP/p1.mbt" > "$TMP/p1.tsv"
mkdir "$TMP/p1.mbt.errata-backup"
out=$(moon run cmd/errata -- fix "$TMP/p1.tsv" --write 2>&1)
check "a blocked backup refuses the write" "cannot write" "$out"
assert_file "a blocked backup leaves the target byte-identical" "keep me" "$TMP/p1.mbt"
check "a blocked backup reports one failed file" "1 failed" "$out"
refute "a blocked backup is not reported as kept" "left a backup at" "$out"

rm -rf "$TMP"
printf "\n%d passed, %d failed, %d skipped (%d assertions)\n" \
  "$pass" "$fail" "$skip" "$((pass + fail + skip))"
[ "$fail" -eq 0 ]

