#!/usr/bin/env bash
# Measure the CLI end to end on a fixed input: build once, then time three runs.
# Includes process start and file IO, which is why it is reported separately from
# the complexity in docs/DESIGN.md rather than being quoted as a pure apply time.
set -u
cd "$(dirname "$0")/.." || exit 1

TMP="_build/bench"
rm -rf "$TMP"
mkdir -p "$TMP"

LINES="${BENCH_LINES:-200000}"
python -c "open('$TMP/big.mbt','w').write('let x = 1\n' * $LINES)" || {
  echo "cannot generate the input; python is required"
  exit 1
}

echo "building once ..."
moon build >/dev/null 2>&1 || { echo "build failed"; exit 1; }

lines=$(wc -l < "$TMP/big.mbt")
bytes=$(wc -c < "$TMP/big.mbt")
echo "input: $lines lines, $bytes bytes"

for i in 1 2 3; do
  cp "$TMP/big.mbt" "$TMP/run.mbt"
  printf "%s\t0\t9\tlet x = 2\n" "$TMP/run.mbt" > "$TMP/run.tsv"
  start=$(date +%s%N)
  moon run cmd/errata -- fix "$TMP/run.tsv" --write >/dev/null 2>&1
  end=$(date +%s%N)
  echo "run $i: $(( (end - start) / 1000000 )) ms"
done

rm -rf "$TMP"
