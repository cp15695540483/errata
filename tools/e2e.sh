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

check() {
  name="$1"
  want="$2"
  got="$3"
  if printf "%s" "$got" | grep -qF -- "$want"; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    printf "FAIL %s\n  want: %s\n  got:  %s\n" "$name" "$want" "$got"
  fi
}

assert_file() {
  name="$1"
  want="$2"
  file="$3"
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
  if [ -e "$file" ]; then
    fail=$((fail + 1))
    printf "FAIL %s\n  unexpected: %s\n" "$name" "$file"
  else
    pass=$((pass + 1))
  fi
}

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

# 13. a write failure is counted separately from a refusal
printf "abc\n" > "$TMP/ro.mbt"
chmod 444 "$TMP/ro.mbt" 2>/dev/null
printf "%s\t1\t1\tQ\n" "$TMP/ro.mbt" > "$TMP/ro.tsv"
out=$(moon run cmd/errata -- fix "$TMP/ro.tsv" --write 2>&1)
check "write failure is counted" "1 failed" "$out"
chmod 644 "$TMP/ro.mbt" 2>/dev/null

# 14. a failed write rolls back the files already written
printf "aaa\n" > "$TMP/r1.mbt"
printf "bbb\n" > "$TMP/r2.mbt"
printf "%s\t0\t1\tX\n%s\t0\t1\tY\n" "$TMP/r1.mbt" "$TMP/r2.mbt" > "$TMP/rollback.tsv"
chmod 444 "$TMP/r2.mbt"
out=$(moon run cmd/errata -- fix "$TMP/rollback.tsv" --write 2>&1)
check "rollback reports the failing file" "cannot write" "$out"
assert_file "rollback restores the first file" "aaa" "$TMP/r1.mbt"
assert_no_file "rollback removes the backup of the restored file" "$TMP/r1.mbt.errata-backup"
chmod 644 "$TMP/r2.mbt"

# 15. a failed write never leaves a truncated target: the bytes stay and the
# backup that makes a manual restore possible is kept and named. A read-only
# target fails at open, so the bytes survive on their own; the point of the
# assertion is that the backup exists at all, which it does not without one.
printf "keep me\n" > "$TMP/k1.mbt"
printf "%s\t0\t4\tXXXX\n" "$TMP/k1.mbt" > "$TMP/k1.tsv"
chmod 444 "$TMP/k1.mbt"
out=$(moon run cmd/errata -- fix "$TMP/k1.tsv" --write 2>&1)
check "truncation guard reports the failure" "cannot write" "$out"
assert_file "truncation guard keeps the bytes" "keep me" "$TMP/k1.mbt"
check "truncation guard names the backup" "left a backup at" "$out"
assert_file "the kept backup holds the original bytes" "keep me" "$TMP/k1.mbt.errata-backup"
chmod 644 "$TMP/k1.mbt"
rm -f "$TMP/k1.mbt.errata-backup"

rm -rf "$TMP"
printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]

