# Test matrix

Every public function of `crates/fix` and `crates/moonc`, and how many times it is
named in a white-box test file. This is the reverse lookup the review asked for:
which declarations are guarded by a test and which are only reached through callers.

Regenerate with:

```bash
for f in crates/fix/*.mbt crates/moonc/*.mbt; do grep -h "^pub fn " "$f"; done \
  | sed -E "s/^pub fn ([A-Za-z0-9_]+).*/\1/" | sort -u \
  | while read -r n; do echo "$n $(grep -h "$n" crates/fix/*_wbtest.mbt crates/moonc/*_wbtest.mbt | wc -l)"; done
```

| Public function | Test references | Covered |
| --- | --- | --- |
| `apply` | 42 | yes |
| `apply_addressed` | 10 | yes |
| `apply_all` | 6 | yes |
| `apply_fixpoint` | 7 | yes |
| `apply_verified` | 6 | yes |
| `check` | 7 | yes |
| `check_addressed` | 2 | yes |
| `count` | 9 | yes |
| `dedup` | 5 | yes |
| `describe` | 3 | yes |
| `diff` | 13 | yes |
| `field` | 6 | yes |
| `first_refusal` | 3 | yes |
| `group` | 6 | yes |
| `parse` | 13 | yes |
| `parse_manifest` | 12 | yes |
| `range_of_loc` | 4 | yes |
| `render_line` | 3 | yes |
| `snapshot_of` | 12 | yes |
| `sorted` | 3 | yes |
| `summary` | 2 | yes |
| `unique_count` | 4 | yes |
| `verify` | 2 | yes |

Total white-box tests: 73 (wasm-gc, js and native; the same count passes on each target).

Every public function is named in at least one test.
