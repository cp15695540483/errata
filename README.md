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
| Fixpoint loop that re-checks after applying | not implemented |
| Report set: sort, dedupe, group, summary counts | implemented |
| Per-outcome exit codes | not implemented |

## What this project deliberately does not do

- It does not render diagnostics. `error-report` does, and a second renderer
  would only drift from it.
- It does not implement display width, tab expansion or CJK alignment.
  `error-report/render` owns those.
- It does not parse MoonBit syntax, run the compiler, or replace `moon fmt`.

## Requirements

- MoonBit toolchain `0.1.20261104` or newer; that is the version this project is developed and tested against.
- `wasm-gc`, `js` and `native` are built and tested on every CI run. `native` needs a C toolchain: gcc on Linux, MSVC Build Tools with the Windows SDK on Windows.
- `moon test --deny-warn` reports 66 tests per target; `bash tools/e2e.sh` reports 48 assertions. Both numbers were re-measured on the 0.5.5 commit; see `docs/EVIDENCE.md`.
- `snapshot_of` is a 64-bit content hash used to refuse a stale fix set. It is a guard, not a cryptographic signature.
- A file is read into memory as a whole, so the practical input limit is available memory rather than a fixed byte cap.
- A manifest is UTF-8 TSV: `path<TAB>start<TAB>len<TAB>replacement`, byte offsets, `#` comments. Malformed lines are skipped.

## Install

```bash
moon add cp15695540483/errata@0.5.5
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
against the transcript in `tools/demo/outputs.txt`; the recording was made with the
CLI as of commit `519c9df`, the commit that made the preview check the manifest the
same way a write run does.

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

## Documentation

- [docs/DESIGN.md](docs/DESIGN.md) - layering, invariants and roadmap
- [docs/EVIDENCE.md](docs/EVIDENCE.md) - the delivery evidence index: versions, commits, CI run, test counts
- [docs/PORTING.md](docs/PORTING.md) - what is reused, what is new, and why
- [docs/adr](docs/adr) - decision records

## Publicity

The project may be named and shown in contest publicity material with attribution.

## License

MIT, see [LICENSE](LICENSE).

