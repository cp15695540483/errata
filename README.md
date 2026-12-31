# errata

[![ci](https://github.com/cp15695540483/errata/actions/workflows/ci.yml/badge.svg)](https://github.com/cp15695540483/errata/actions/workflows/ci.yml)

Apply the fixes a tool already knows about, without corrupting the file.

errata is the missing half of source diagnostics. Rendering a snippet is a
solved problem: [marianoguerra/error-report](https://github.com/marianoguerra/shrubbery-mb)
already holds the report model and prints rich, short and JSON output. What no
MoonBit package does is take a set of machine-applicable fixes and land them
safely. errata does that, and reuses error-report for everything else.

## What this project adds

| Capability | State |
| --- | --- |
| Check a fix set before touching the file: range, character boundary, intersection | implemented |
| Apply a fix set in one pass, refusing instead of corrupting | implemented |
| Refuse a stale set whose range no longer fits the current text | implemented |
| All-or-nothing transaction across files: every write is made through a backup, so a failed write never leaves a truncated target | implemented |
| Order independence: the same set applies the same way whatever the input order | implemented |
| Manifest parsing, grouped per file, one bad line does not hide the rest | implemented |
| Unified-style diff for a dry run | implemented |
| `errata fix <manifest> [--write]` | implemented |
| `errata render <json-record> <source>` through error-report | implemented |
| Fixpoint loop that re-checks after applying | implemented: `apply_fixpoint` repeats a caller-supplied producer until it returns no fix, with a mandatory round cap; library-only, the CLI is still one pass |
| Report set: sort, dedupe, group, summary counts | implemented |
| Per-outcome exit codes | not implemented |

## What this project deliberately does not do

- It does not render diagnostics. `error-report` does, and a second renderer
  would only drift from it.
- It does not implement display width, tab expansion or CJK alignment.
  `error-report/render` owns those.
- It does not parse MoonBit syntax, run the compiler, or replace `moon fmt`.
- It does not take file locks. A run writes one file at a time and relies on the
  snapshot check plus the backup/rollback path; `docs/SAFETY.md` records that
  another process editing the same file during a run is outside what the library
  can detect.

## Requirements

- MoonBit toolchain `0.1.20261104` or newer; that is the version this project is developed and tested against.
- A fresh environment's first `moon check` can stop at `module was not found in the registry`: the local registry cache is empty, and `moon update` populates it. Run `moon update` once before the first `moon check`; `docs/EVIDENCE.md` section 10 records that failure and the fix.
- `wasm-gc`, `js` and `native` are built and tested on every CI run. `native` needs a C toolchain: gcc or clang on Linux, MSVC Build Tools with the Windows SDK on Windows. Without one, `moon build --target native` stops at `Failed to set C compiler`; `wasm-gc` and `js` still build and test.
- `bash` is needed on every platform for `tools/e2e.sh`: the system bash on Linux and macOS, Git Bash (`bash.exe` from Git for Windows) on Windows. `cmd.exe` and PowerShell cannot run the script.
- Manifests address files by byte offset, so files under `examples/` are marked `-text` in `.gitattributes`. A checkout that rewrites LF to CRLF shifts every offset after the first newline: with CRLF the batch migration fixture turns `old` at byte 24 into `newd`. Keep that attribute, or run with `core.autocrlf=false`.
- Counts measured on 2026-12-20 at commit `971dd53c`, moon `0.1.20261104`, warm `_build` (pre-0.6.0 baseline; the current counts follow below): `moon check --deny-warn` exit 0 (0.21s); `moon test --deny-warn` 66 passed / 0 failed on default (0.37s), wasm-gc (0.32s) and js (0.50s); `bash tools/e2e.sh` 48 passed of 48 assertions (11.5s); `moon run examples/autofix_demo` prints `applied: let y = y + 1` and `refused: fixes 0 and 1 overlap` (0.25s). `native` is covered by CI only, because this host has no MSVC. Re-run in a fresh clone of `6723b13` on 2026-12-22 with a cold `_build`: check 1.6s, default/wasm-gc/js each 66 passed (1.6/1.6/2.1s), `bash tools/e2e.sh` 48 of 48 (13.8s), demo exit 0; native still fails for the missing MSVC. Raw logs: `docs/evidence/`, including `clean-clone-6723b13.log`.
- `snapshot_of` is a 64-bit content hash used to refuse a stale fix set. It is a guard, not a cryptographic signature.
- Re-run again on 2026-12-22 in a second fresh clone of the then-current HEAD `99972fb` (same `crates/` and `cmd/` as `6723b13`): check 0.3s, default/wasm-gc/js each 66 passed (1.8/1.7/1.7s), `bash tools/e2e.sh` 48 of 48 (13.0s), demo exit 0; native still fails for the missing MSVC. Log: `docs/evidence/clean-clone-99972fb.log`.
- Counts re-measured on 2026-12-31 at commit `e4497ce` (code-identical to the 0.6.0 release commit `350a581`), moon `0.1.20261218`, moonc `1.0.0-rc3+59b6157b9`, fresh clone: `moon check --deny-warn` exit 0; `moon test --deny-warn` **73 passed / 0 failed** on default, wasm-gc and js; `moon fmt --check` exit 0; `bash tools/e2e.sh` 48 passed of 48 assertions; `moon run examples/autofix_demo` prints `applied: let y = y + 1` and `refused: fixes 0 and 1 overlap` (exit 0). `native` is covered by CI only, because this host has no MSVC. Log: `docs/evidence/clean-clone-e4497ce.log`.
- A file is read into memory as a whole, so the practical input limit is available memory rather than a fixed byte cap.
- A manifest is UTF-8 TSV: `path<TAB>start<TAB>len<TAB>replacement`, byte offsets, `#` comments. Malformed lines are skipped.

## Install

```bash
moon add cp15695540483/errata@0.6.0
moon add marianoguerra/error-report@0.1.2
```

The second dependency is required because the library API takes `@error-report.Fix`
values directly, so a caller constructs them in their own code.

## Usage

`errata --help` prints the command list. Exit status is 0 for applied, unchanged
and refused alike: a refusal is data on stdout, not a process failure, so a CI
step can inspect the report without special-casing the exit code.


The commands below run from a checkout of this repository. The published package
provides the library API; it does not install a standalone executable, because
build artifacts are not part of a mooncakes package.

Render one compiler record the toolchain prints:

```bash
moon run cmd/errata -- render '{"level":"error","error_code":4014,"loc":"1:9-1:10","message":"Expr Type Mismatch"}' 'let y = x + 1'
```

Preview a fix set (no write). The manifest in `examples/` points at
`examples/demo.mbt`, so this runs from a fresh checkout:

```bash
moon run cmd/errata -- fix examples/fixes.tsv
```

A preview reaches the same verdict as a write run: a set whose file has changed
since it was produced is reported as
`refused <path>: the file changed since this fix set was produced`, not printed
as a diff that a write run would then refuse.

## Three scenarios

Each scenario below lists the input, the command and the stdout to expect. A
`--write` run modifies the fixtures, so replay them from the committed state
first:

```bash
git checkout -- examples
```

The full transcript of every run, with exit codes, is in `docs/evidence/`.

### 1. A linter's autofix

Input `examples/vignette/linter/src.mbt` is `let total = old + 1` (19 bytes, no
trailing newline). The manifest is one fix with the content hash recorded by the
linter:

```
# linter output: rename old -> new
examples/vignette/linter/src.mbt	12	3	new	f1bc86a0dcbda1a2
```

Preview, then apply:

```bash
moon run cmd/errata -- fix examples/vignette/linter/fixes.tsv
moon run cmd/errata -- fix examples/vignette/linter/fixes.tsv --write
```

```
--- examples/vignette/linter/src.mbt
@@ -1,1 +1,1 @@
-let total = old + 1
+let total = new + 1


1 applied, 0 refused, 0 failed
```

The write run prints `fixed examples/vignette/linter/src.mbt` and the file
becomes `let total = new + 1`. Running the same manifest again refuses instead
of applying the old offsets to the new text:

```
refused examples/vignette/linter/src.mbt: the file changed since this fix set was produced
0 applied, 1 refused, 0 failed
```

### 2. A CI fix bot

Dry run by default, write only with `--write`, and re-runs that report
`unchanged` or `stale` (the same three steps `tools/e2e.sh` asserts):

```bash
git checkout -- examples
moon run cmd/errata -- fix examples/fixes.tsv          # diff, no write
moon run cmd/errata -- fix examples/fixes.tsv --write  # writes demo.mbt
moon run cmd/errata -- fix examples/fixes.tsv          # unchanged
```

```
--- examples/demo.mbt
@@ -1,1 +1,1 @@
-let y = x + 1
+let y = y + 1


1 applied, 0 refused, 0 failed
```

then `fixed examples/demo.mbt` / `1 applied, 0 refused, 0 failed`, then
`unchanged examples/demo.mbt` / `0 applied, 0 refused, 0 failed`.

With the fifth column filled in, an outside edit makes both the preview and the
write run refuse, and the file keeps its edited content:

```bash
moon run cmd/errata -- snapshot examples/demo.mbt   # 730e0033f0e77f5d after the write above
moon run cmd/errata -- fix examples/vignette/demo-snapshot.tsv
moon run cmd/errata -- fix examples/vignette/demo-snapshot.tsv --write
```

```
refused examples/demo.mbt: the file changed since this fix set was produced
0 applied, 1 refused, 0 failed
```

### 3. A batch migration

Two files, three fixes, one of them twice in the same file:

```bash
git checkout -- examples
moon run cmd/errata -- fix examples/vignette/mig/fixes.tsv
moon run cmd/errata -- fix examples/vignette/mig/fixes.tsv --write
```

```
--- examples/vignette/mig/a.mbt
@@ -1,1 +1,1 @@
-let a = old + 1
+let a = new + 1

--- examples/vignette/mig/b.mbt
@@ -1,2 +1,2 @@
-let b = old + 1
-let c = old + 2
+let b = new + 1
+let c = new + 2


2 applied, 0 refused, 0 failed
```

The write run prints one `fixed` line per file, applies both files or neither,
and leaves no `.errata-backup` behind. If the second file cannot be written, the
first is restored:

```bash
git checkout -- examples
mkdir examples/vignette/rollback/q.mbt.errata-backup   # blocks the backup write
moon run cmd/errata -- fix examples/vignette/rollback/fixes.tsv --write
rmdir examples/vignette/rollback/q.mbt.errata-backup
```

```
fixed examples/vignette/rollback/p.mbt
cannot write examples/vignette/rollback/q.mbt
0 applied, 0 refused, 1 failed (rolled back 1 file(s))
```

The bundled example shows both outcomes of the application layer:

```bash
moon run examples/autofix_demo
```

```
applied: let y = y + 1
refused: fixes 0 and 1 overlap
```

![demo](docs/demo.gif)

The demo gif is rendered from `tools/demo/commands.txt` by `python tools/make_demo.py`,
against the transcript in `tools/demo/outputs.txt`. It was re-recorded on
**2026-12-20** against the code tree of commit `971dd53c`, with `moon 0.1.20261104`;
the gif and transcript were committed in `d575a44` (the commit that follows
`971dd53c`). The three frames are `fix examples/fixes.tsv` (preview), the same
manifest with `--write`, and `moon test --deny-warn`. Each frame was reproduced
verbatim before the gif was generated; the transcript is `docs/evidence/demo.txt`.

A manifest is one fix per line, tab separated, with an optional fifth column:

```
# path	start	len	replacement	[snapshot]
src/lib.mbt	8	1	y
src/lib.mbt	20	2	        # empty replacement deletes the range
src/lib.mbt	8	1	y	6033cc9335b281b1
```

`errata snapshot <path>` prints the hash for that fifth column. With it, a run
refuses a file that no longer hashes to the recorded value, so the fix set only
lands on the content it was produced against. That is what makes a re-run safe;
without the column a manifest is just byte offsets, and running one twice that
inserts text will insert it twice.

Paths are used exactly as written, relative to the working directory, and the
tool will write wherever a manifest points. Treat a manifest as you would a
shell script: only run one you trust.

Add `--write` to apply. A file whose text would not change is reported as
`unchanged`. The closing line counts three outcomes separately, for example
`1 applied, 0 refused, 0 failed`: `refused` is a fix set that failed the checks
or hit a stale snapshot, while `failed` means the write itself did not land.
A failed write rolls back the files already written, so the line reads
`0 applied, 0 refused, 1 failed (rolled back N file(s))`; if a restore also
fails, it reports how many files could not be restored instead of claiming the
transaction was undone. Each write saves the target's previous bytes to a
sibling `<path>.errata-backup` file first, so a write that breaks off part-way
is restored from it rather than left truncated. The backup is deleted once the
write lands, and kept (with its path printed) only when even the restore fails.

## From the library

A caller adds both packages, imports `@error-report` for the types and `@fix`
for the application layer, then:

```moonbit
let fixes : Array[@error-report.Fix] = [
  {
    source: @error-report.SourceId(0),
    span: @error-report.Span::{ start: 8, len: 1 },
    replacement: "y",
    description: "",
  },
]
match @fix.apply("let y = x + 1", fixes) {
  Applied(text) => println(text)
  Refused(reason) => println(@fix.describe(reason))
}
```

`@fix.apply_fixpoint(text, producer, max_rounds)` repeats a fix producer until it returns no fix. `max_rounds` is mandatory, so a producer that never settles stops instead of hanging: `Converged` means no further fix (or a set that changes nothing), `Refused` carries the text of the round that failed the checks, and `LimitReached` returns the last text while the producer still proposes. The CLI stays one pass; the loop is library-only.

## Documentation

- [docs/DESIGN.md](docs/DESIGN.md) - layering, invariants and roadmap
- [docs/EVIDENCE.md](docs/EVIDENCE.md) - the delivery evidence index: versions, commits, CI run, test counts
- [docs/PORTING.md](docs/PORTING.md) - what is reused, what is new, and why
- [docs/DEPENDENCIES.md](docs/DEPENDENCIES.md) - upstream package, licence and reference scope
- [docs/adr](docs/adr) - decision records

Both upstreams are listed with name, link, licence and scope in
`docs/PORTING.md` and `docs/DEPENDENCIES.md`: `marianoguerra/error-report`
(Apache-2.0, used as the rendering dependency) and `rustfix` from
`rust-lang/cargo` (MIT OR Apache-2.0, semantic reference only). No upstream code
was copied; this repository is MIT, see [LICENSE](LICENSE) and the third-party
list in `docs/DEPENDENCIES.md`.

## Publicity

The project may be named and shown in contest publicity material with attribution.

## License

MIT, see [LICENSE](LICENSE).

