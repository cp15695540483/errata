# Changelog

The format follows Keep a Changelog and the project uses Semantic Versioning.

## Unreleased

Nothing in this section is published: 0.5.5 is the latest release, and it does not contain `apply_fixpoint`.

### Added

- `apply_fixpoint(text, producer, max_rounds)` in `crates/fix/fixpoint.mbt`:
  applies the producer's fix set, asks it again for the new text, and stops at
  the first of three outcomes. `Converged` means no further fix, or a set whose
  application changes no byte (asking again would repeat it). `Refused` returns
  the text of the round that failed the range, boundary or overlap checks.
  `LimitReached` returns the last text when the cap is spent while the producer
  still proposes. The cap is required, so a producer that never settles cannot
  hang a batch; the CLI remains one pass.
- `crates/fix/fixpoint_wbtest.mbt`: seven white-box tests for the three outcomes,
  a no-op set, a zero cap, and a refusal on the first and on a later round.
  Test count 66 -> 73 on default, wasm-gc and js.

### Docs

- Re-ran scenarios 2 and 3 against the current tree in a copy outside the
  repository, with date and commit recorded in the logs (see
  `docs/EVIDENCE.md` section 6).
- Proved that the published 0.5.5 package's `crates/` and `cmd/` bytes equal the
  current HEAD, and that the six commits after 0.5.5 only touched docs, examples
  and tools (`docs/evidence/package-0.5.5-vs-HEAD.txt`).
- Added `docs/submission/` (still empty pending the participant's own receipts),
  `docs/evidence/official-site-check.md` (fetched text plus rule differences,
  manual check not completed) and issue #2 for the missing registration records.
- No library or CLI code changed in these commits.
- Verified the 6723b13 CI run (four jobs success) and recorded it together with anonymous
  page snapshots of the repository, PRs, issue and mooncakes pages.
- Filled the official-site checklist section by section and logged four rule differences
  against the charter; the two unresolved items are listed as pending.
- Reproduced the full README flow in a fresh clone of 6723b13: 66 tests on wasm-gc and js,
  48 e2e assertions, the demo, and all three scenarios; native still fails locally without
  MSVC. Log: `docs/evidence/clean-clone-6723b13.log`.
- Aligned `docs/EVIDENCE.md` with the current HEAD `99972fb` (73 commits) and stated that
  `6723b13..99972fb` only changes docs, README and CHANGELOG (`crates/`, `cmd/`,
  `examples/` diff is empty).
- Recorded the CI run of `99972fb` (51020433632, four jobs success) as
  `docs/evidence/ci-51020433632.json`, with anonymous snapshots of the commit page and the
  run page (`docs/evidence/browser/commit-99972fb.png`, `ci-run-51020433632.png`).
- Reproduced the full flow again in a fresh clone of `99972fb`: check 0.3s, 66 tests on
  default/wasm-gc/js, 48/48 e2e assertions, demo, and all three scenarios with `--write`,
  `unchanged`, stale and rollback. Log: `docs/evidence/clean-clone-99972fb.log`.
- No library or CLI code changed in these commits.

## 0.5.5

### Fixed

- `errata fix <manifest>` without `--write` now runs the same pre-check as
  `--write`: `first_refusal` is evaluated for every plan before the first line is
  printed, so a stale snapshot is reported as
  `refused <path>: the file changed since this fix set was produced` and
  `0 applied, 1 refused, 0 failed` instead of a diff the write run would never
  land. This restores what README and `docs/SAFETY.md` already claimed: repeated
  runs report `unchanged` or `stale`, a file changed on disk is refused.
- A target the run cannot read stops the run in both modes with
  `0 applied, 0 refused, 0 failed`, so a preview no longer reports a partial
  verdict for a manifest it could only half read.

### Added

- `examples/fixes.tsv` and `examples/demo.mbt`: a manifest that runs from a fresh
  checkout, which is what the README preview command now points at.
- `crates/fix/transaction_wbtest.mbt`: a white-box test for
  `first_refusal` returning a `Stale` refusal with its plan index.

### Changed

- `tools/e2e.sh`: two dry-run assertions for the stale snapshot, one on a re-run
  and one on a file edited outside the tool.
- `docs/TEST-MATRIX.md`: white-box total 66, `first_refusal` 3, `snapshot_of` 12.

## 0.5.4

### Fixed

- `errata --help` lists the `snapshot <path>` command in the usage commands section.

### Changed

- README: mark sort, dedupe, group and summary counts as implemented; keep the per-outcome exit-code policy listed as not implemented; pin the dependency versions in the Install snippet; document the three CI targets (wasm-gc, js, native).
- `docs/PORTING.md`: link the `marianoguerra/error-report` source repository alongside its version, licence and used scope.
- `docs/TEST-MATRIX.md`: refresh the white-box test total (65) and the per-function reference counts.

## 0.5.3

### Changed

- The smoke test is readable from a CI log. `ERRATA_E2E_TRACE=1` prints
  `RUN <name>` before every assertion, and the closing line reports passed,
  failed and skipped counts together with the total number of assertions. A
  failing assertion still makes the script exit non-zero, and the run continues
  so one pass reports the whole suite instead of stopping at the first failure.
- Two failure constructs no longer lean on `chmod 444`. Occupying the backup
  path with a directory forces the same refusal for root and administrator as
  for an ordinary user, so "a write failure is counted" and "rollback restores
  the file" run on any runner. The read-only construct stays for the "kept
  backup" path, and when the process can override the attribute it is skipped
  with an explicit `SKIPPED ... (an append to a 444 file succeeded, elevated=1)`
  line instead of passing for the wrong reason.

## 0.5.2

### Added

- `write_text_safe` in the CLI: every write copies the target's previous bytes
  to `<path>.errata-backup` before the file is touched. A write that fails
  part-way is restored from that backup; if the restore also fails, the backup
  is kept and its path printed, so no file is left truncated and unrecoverable.
  A backup that cannot be written returns before the target is touched at all.
  This matters because `write_bytes_to_file` opens the target, truncates it and
  only then writes: the old code could leave a 0-byte or half file, and the
  rollback list never held that path because the write had returned false.
- `parse_manifest` skips a line whose path ends in `.errata-backup`: that file
  holds another plan's previous bytes and must not become a target of its own.
- Six smoke-test assertions: a failed write keeps its bytes and the named
  backup that allows a manual restore, while a write that lands and a file that
  a rollback restored both leave no backup behind.

### Changed

- The write loop and the rollback loop both go through `write_text_safe`, so a
  restore cannot truncate a file a second time. A backup that will not delete is
  reported instead of failing the run, because Windows can keep the handle open
  past the call.
- `docs/SAFETY.md` Guarantee 4 Boundary states the backup-first rule; the README
  and the proposal now say "backup before writing, restore on failure" instead
  of an unqualified rollback of the files already written.

## 0.5.1

### Added

- A write run now rolls back the files it already wrote when a later write
  fails. The check phase already holds every file's previous text, so the CLI
  records `(path, original)` as it writes and restores those files on the first
  failure. The closing line is `0 applied, 0 refused, 1 failed (rolled back N
  file(s))`; if a restore also fails, it reports how many files could not be
  restored instead of claiming the transaction was undone.
- Two smoke-test assertions for the rollback: the second file is read-only and
  the first must be restored byte for byte.

### Changed

- `docs/SAFETY.md` Guarantee 4 describes the two phases (check, then write with
  rollback), including the case where a rollback itself fails. The README and
  the proposal use the same wording: the pre-check is all-or-nothing, while
  writes are per-file and roll back on an error.

## 0.5.0

### Changed

- **Breaking:** `TransactionOutcome::AllApplied` carries `Array[AppliedFile]`
  instead of a count. A caller that only needs the number uses
  `AllApplied(files).length()`; a caller that wants to write the result has the
  new text of every file, including a file the fixes did not change.
- `verify` now also checks `FilePlan.snapshot`. Its return value is still the
  index of the first file that would refuse, or -1, so existing callers keep
  their contract while a stale file is reported like any other refusal.

### Fixed

- `apply_all` applied a fix set without checking `FilePlan.snapshot`, so a file
  edited outside the tool was rewritten from a stale plan. It now refuses the
  whole transaction as `Stale(i)`, the same verdict the CLI had.
- `apply_all` computed every file's new text and then discarded it with
  `ignore(changed)`, so `AllApplied(1)` reported a success whose text the caller
  could not reach. `AllApplied` now means the new texts are ready to write.

### Added

- `first_refusal(plans, texts) -> (Int32, Refusal)?` returns the failing index
  together with the reason, so a caller does not run `check` a second time. This
  removes the trap where `check` passes, only the snapshot fails, and the old
  `check(...).unwrap()` panicked.
- Three white-box tests for the stale-snapshot refusal and for the returned
  text, and one smoke-test assertion that a refused snapshot re-run reports
  `0 applied, 1 refused, 0 failed`.

## 0.4.6

### Added

- A manifest line may carry an optional fifth column: the content hash of the
  file the fix set was produced against. `errata snapshot <path>` prints it, and
  a run refuses a file that no longer hashes to it.

### Fixed

- A re-run no longer applies an insertion twice. The library already had
  `snapshot_of` and `AddressedFix`, but the manifest had no way to name a
  snapshot, so `fix` treated every run as fresh: an insertion at byte 1 turned
  `abc` into `aXbc`, `aXXbc`, `aXXXbc` on successive runs. `README.md` claimed a
  second run was "a visibly no-op", which was only true when the replacement
  happened to equal the text already there. The claim is corrected and the
  column that makes it true exists now.

## 0.4.5

### Fixed

- Rendering a diagnostic against a source that contains multi-byte characters no
  longer raises a runtime error. `range_of_loc` reports byte offsets, which is
  what a fix needs, but the renderer indexes a source by characters, so a span
  taken after a multi-byte character pointed past the end of the string and the
  renderer crashed with "invalid start or end index for
  String::codepoint_length". The byte range is converted to a character range
  before it becomes a span, and `range_of_loc` keeps its byte contract.

## 0.4.4

### Fixed

- Leading whitespace on a manifest line is no longer part of the path. The
  parser stopped trimming the start of a line while keeping the trailing tab,
  so `  a.mbt<TAB>0<TAB>1<TAB>Z` looked for a file called " a.mbt" and found
  nothing.
- An empty file diffs as `@@ -1,0 +1,1 @@` instead of showing one removed
  empty line.

### Fixed

- A deletion is expressed with a trailing tab: `path<TAB>start<TAB>len<TAB>`.
  That distinction survives parsing now. `trim` treated the trailing tab as
  whitespace and `String::split` dropped the empty field, so the column was lost
  and an explicit deletion was skipped as malformed. A line that stops after
  three parts is still skipped, so a forgotten replacement cannot delete by
  accident.

### Fixed

- A manifest line with an empty replacement is a deletion, and it now takes
  effect. `fields` drops a trailing empty field, so `path<TAB>start<TAB>len<TAB>`
  arrived with three parts and the line was silently skipped: a manifest that
  mixed edits and deletions reported `1 applied, 0 refused` while only half of
  it ran.
- `diff` keeps a line as context when the two sides agree on it. The middle
  block used to be printed as one removal run followed by one addition run, so
  an unchanged line between two edits appeared as both `-line` and `+line`.

### Changed

- The library no longer exports `Transaction`, which no function accepted or
  returned; `apply_all` takes `FilePlan`. The CLI preflight calls `verify`, so
  that function has a product consumer.
- `SAFETY.md` and `README.md` describe the path the CLI actually takes and the
  three-number summary (`applied`, `refused`, `failed`).

## 0.4.3

### Fixed

- A file that is not valid UTF-8 is now refused instead of being read lossily.
  Lossy decoding replaces the offending bytes with U+FFFD, and the write-back
  made that replacement permanent, silently corrupting the parts of a file the
  fixes never touched. Reproduced with a file ending in two GBK bytes: before,
  `d6 d0` became `ef bf bd ef bf bd`; now the run stops with
  `cannot read <path> (missing or not UTF-8)` and leaves the file byte-identical.
- A `--write` run is now a transaction. Every file is read and every fix set is
  checked before a single byte is written, so a refused set leaves the whole run
  untouched. Before, the files that came first in the manifest were already
  rewritten when a later file was refused.

### Added

- Five smoke-test assertions covering both: a non-UTF-8 file is refused and its
  bytes do not change, and a refused transaction leaves the earlier files alone.

## 0.4.2

### Added

- `--help` lists the commands, the options and the exit-status policy;
  `tools/e2e.sh` asserts it, and also asserts that a refused set and a missing
  manifest still exit 0 so a CI step can read the report as data.
- `docs/TEST-MATRIX.md` maps every public function to its test references; two
  functions that were only reached through their callers now have their own
  assertions.
- `docs/DEPENDENCIES.md` and `docs/DEDUP.md` record the dependency licences and
  the keyword searches behind the no-duplicate claim.
- README gains `## Requirements` (toolchain version, backends, what the 64-bit
  snapshot is and is not, the real input limit) and `## Publicity`.

### Fixed

- `field()` refused a numeric JSON value because it only accepted a quoted
  string, so `error_code` never reached the rendered report.

## 0.4.1

### Changed

- `snapshot_of` now uses standard FNV-1a 32 (computed in Int64 so the offset
  basis fits) with two offset bases, and the tests pin the published vectors
  `811c9dc5`, `e40c292c`, `1a47e90b`, `bf9cf968`. The previous version masked to
  31 bits each round, so it could not be checked against a reference.
- README states that the CLI runs from a checkout and that the package ships the
  library API, not a standalone executable.

## 0.4.0

### Changed

- **Breaking:** `AddressedFix` gained a `snapshot` field. A fix can now carry the
  hash of the whole file it was produced against; a re-run is recognised by the
  bytes of the file rather than by a range anchor, so an insertion whose text
  equals its anchor is no longer applied twice.
- `snapshot_of(text)` exposes the hash so a caller can record it when producing
  fixes.

### Added

- Tests for the equal-anchor insertion case, and for the anchor-only variant that
  still repeats, so the boundary is executable.

## 0.3.0

### Added

- `AddressedFix` and `check_addressed` / `apply_addressed`: a fix may carry an
  `expected` anchor; same-length edits that changed the text are refused as
  stale, and an empty insertion anchors on the text to its right so a re-run
  refuses instead of inserting twice.

## 0.2.0

### Changed

- **Breaking:** rendering and the diagnostic model now come from
  `marianoguerra/error-report@0.1.2`. The local `span`, `width`, `diagnostic`,
  `render_ansi` and `render_html` crates are removed, together with their public
  API. A snippet is produced by passing a `Report` to `render_string`.
- `errata render` takes a compiler JSON record and the source text, and prints
  the snippet error-report renders.

### Added

- `crates/fix`: `check` reports range, character-boundary and intersection
  problems without touching the text; `apply` refuses instead of corrupting;
  edits are sorted so input order cannot change the result; adjacent ranges are
  allowed and an empty range inserts.
- `crates/fix`: manifest parsing (one fix per line, tab separated, grouped per
  file, a malformed line is skipped) and `diff` for a dry run.
- `errata fix <manifest> [--write]`: dry-run diff by default, `unchanged` for a
  file whose text would not change.

## 0.1.0

First published version: byte offset to line and column, display width, snippet
rendering and a compiler JSON adapter. Superseded by 0.2.0, which reuses
error-report for those responsibilities.

