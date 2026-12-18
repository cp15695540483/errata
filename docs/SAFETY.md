# Safety guarantees

For each guarantee: the input it relies on, the mechanism, the user flow, the
boundary, and a case. Every case is a test in `crates/fix/addressed_wbtest.mbt`,
so the document cannot drift from the code.

## Guarantee 1: a re-run does not modify the file a second time

### Mechanism

A fix may carry a **file snapshot**: the hash of the whole text the fix was
produced against. `snapshot_of(text)` is two independently seeded FNV-1a
hashes concatenated (64 bits of output). `check_addressed` recomputes the
snapshot of the current text and refuses the whole set as `Stale(i)` when it
differs. Position and range anchors are not used for this decision, because
they look at the same bytes the previous run just wrote.

### User flow

1. The tool reads the file and records `snapshot_of(text)` next to the fix it
   is about to suggest.
2. On the next run the tool passes the recorded snapshot into `AddressedFix`.
3. `check_addressed` recomputes the snapshot; a mismatch refuses the whole set
   with `Stale(i)` and nothing is written.
4. A matching snapshot applies the fix; the caller then records the new
   snapshot if it intends to run again.

### Why a range anchor is not enough

Anchoring the text to the right of an insertion point fails when the inserted
text equals the anchor. Case:

```
text      = "abc"
fix       = insert "b" at offset 1, range anchor Some("b")
run 1     -> "abbc"          (the anchor "b" matched)
run 2     -> reads "b" at offset 1, which is the b run 1 inserted
             the anchor matches again, so it inserts again -> "abbbc"
```

The same fix with a snapshot of `"abc"` refuses at run 2, because the file now
hashes to the hash of `"abbc"`. Both halves are asserted: the snapshot stops
the repeat, and the anchor-only variant is kept as a test so the boundary is
executable rather than a claim.

### Case

Insert `b` at offset 1 of `abc` with anchor `Some("b")` and a snapshot of `abc`.
First run: `abbc`. Second run: the snapshot no longer matches, so the set is
refused with `Stale(0)` and the file keeps `abbc`. Without the snapshot the
same fix produces `abbbc`; that variant is also a test.

### Boundary

- The snapshot identifies a **content state**, not an operation history. If a
  file is edited back to exactly its earlier bytes, the snapshot matches again
  and the fix applies. That is intended: "unchanged content" is the contract,
  not "this command was not run before".
- A fix without a snapshot keeps positional semantics and makes no re-run
  claim. This is deliberate: a caller that omits the snapshot has told the
  library it does not want the check.
- The snapshot is 64 bits. It is a guard against a stale fix, not a
  cryptographic signature; a deliberate collision is out of scope.
- One snapshot covers one file. A transaction that touches several files needs
  one snapshot per file, which is what `apply_all` expects.

## Guarantee 2: a changed file is not edited at the wrong position

### Mechanism

Two independent checks run before any text is produced: the file snapshot
(above), and a **range anchor** `expected` — the exact text of the replaced
range when the fix was produced. `check_addressed` reads the range and refuses
on mismatch.

### User flow

1. The tool captures the text of the range it is about to replace.
2. It passes that text as `expected` together with the fix.
3. `check_addressed` reads the same range in the current file and compares.
4. A mismatch refuses the set; a match applies the fix.

### Case

Source `abc`, fix `{start:1, len:1, replacement:"X", expected:Some("b")}`. If
the file became `adc` (same length, different character) the range anchor
refuses it; positional application alone would have replaced `d`.

### Boundary

A same-length edit outside the replaced range is caught by the snapshot, not by
the range anchor. Neither check understands syntax: the library guarantees the
bytes it replaces are the bytes it was told to replace, not that the edit is
semantically correct.

## Guarantee 3: no overlap, no broken character

### Mechanism

`check` refuses intersecting ranges and any range that starts or ends inside a
multi-byte character, before any text is produced.

### User flow

1. The tool emits all fixes for one file as a single set.
2. `check` runs before any text is produced.
3. A refusal names the failing pair or index; the tool reports it and writes
   nothing.

### Case

`{0..2}` and `{1..2}` on `abcd` are refused as overlapping. `{1..2}` on `中`
(bytes 0..3) is refused as not on a character boundary.

### Boundary

Adjacent ranges are allowed (`{0..1}` and `{1..2}`), because they do not
intersect. An empty range inserts and is not an overlap. The check is on byte
ranges only; it does not know whether two edits make sense together.

## Guarantee 4: all-or-nothing across files

### Mechanism

The transaction has two phases, and the check phase runs whether or not
`--write` is passed, so a preview reaches the same verdict as a write run. In
the check phase, `first_refusal` runs `check`
on every text and compares every snapshot, so a refused plan stops the run before
any file is touched. In the write phase, the CLI writes files one at a time through `write_text_safe`,
which copies each file's previous bytes to a sibling `.errata-backup` file before
it touches the target; if a write fails, it restores that file from the backup
and stops. The final report names the file that failed and how many files were
rolled back. The library stays pure: `apply_all` returns the new text of every
file and never touches the disk.

### User flow

1. The CLI reads every file the manifest names. A file it cannot read stops the
   run with `0 applied, 0 refused, 0 failed`, so no verdict is reported on half
   a manifest.
2. `first_refusal` dry-checks every fix set and every snapshot, in a preview as
   well as in a write run.
3. On a failing index the CLI prints the path and the reason and returns without
   printing a diff and without writing.
4. Otherwise it applies each plan and writes it, remembering the previous text.
5. If a write fails, it restores the files already written, prints
   `cannot write <path>`, and reports how many files were rolled back.
6. A library caller passes the same texts to `apply_all`; `AllApplied` carries
   one `AppliedFile` per plan, so the caller writes the text it was given and
   must provide its own rollback if it needs one.

### Case

Two plans, the second with a range past the end of its file: the result is
`Refused("b", ...)` and the first file is not written. Two valid plans whose
second file cannot be written: the first is restored to its original bytes and
the closing line is `0 applied, 0 refused, 1 failed (rolled back 1 file(s))`.
A plan whose text would not change is not written, so it is not part of the
rollback set.

### Boundary

A rollback can itself fail (a full disk makes restoring fail too). When that
happens the run reports how many files could not be restored, and the working
tree is left in a state that needs manual attention. A process that dies between
two writes can still leave a partial result, and a write that succeeded before
the crash cannot be undone: the guarantee covers a write that returns an error,
not a process that is killed mid-run.

Every write goes through a backup: the original bytes are copied to a sibling
`.errata-backup` file before the target is touched. A write that fails part-way
restores the target from that backup and removes it. A rollback that also fails
leaves the backup in place and prints its path, so the original bytes are still
recoverable by hand. Files are never left truncated and unrecoverable.

## What is out of scope

A file is read into memory in one piece, so the practical limit is available
memory rather than a fixed byte cap. Two files are never written at the same
time: a run applies one file at a time, and the tool does not lock a file, so
another process editing the same file while a run is in progress is outside
what this library can detect. A disk that fills mid-write is reported as a
write failure.

No compiler re-run (the MoonBit core library has no subprocess API, so a
fixpoint loop must be driven by a shell script). No syntax parsing. No claim
that a fix is semantically right — only that it lands where it was aimed, once.

