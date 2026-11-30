///|
fn usage() -> String {
  "usage: errata render <json-record> <source-text> | errata fix <manifest> [--write] | errata snapshot <path>\n\ncommands:\n  render <json-record> <source-text>  print one compiler record against a source text\n  fix <manifest> [--write]            preview or apply a tab-separated fix manifest\n\noptions:\n  --help, -h                          print this message\n  --write                             write the result instead of printing a diff\n\nexit status: 0 for applied, unchanged and refused alike; a refusal is reported on\nstdout as data rather than as a process failure."
}

///|
fn read_text(path : String) -> String? {
  let bytes = @fs.read_file_to_bytes(path) catch { _ => return None }
  let text = @utf8.decode_lossy(bytes)
  // A file that is not valid UTF-8 is refused here. Lossy decoding replaces the
  // offending bytes with U+FFFD, and the write-back would make that replacement
  // permanent, silently corrupting the parts of the file the fixes never touch.
  // Re-encoding is byte-identical only when the input was valid.
  if @utf8.encode(text).length() != bytes.length() {
    return None
  }
  Some(text)
}

///|
fn write_text(path : String, text : String) -> Bool {
  let ok = @fs.write_bytes_to_file(path, @utf8.encode(text)) catch {
    _ => return false
  }
  ignore(ok)
  true
}

///|
/// Everything after the mode word on the command line.
fn args_after(args : Array[String], mode : String) -> Array[String] {
  let out : Array[String] = []
  let mut seen = false
  for i = 0; i < args.length(); i = i + 1 {
    if seen {
      out.push(args[i])
    } else if args[i] == mode {
      seen = true
    }
  }
  out
}

///|
/// Print the content hash of a file, for the optional fifth manifest column.
///
/// A manifest line may carry this hash; a file that no longer hashes to it is
/// refused, so re-running an insertion does not insert the same text twice.
fn run_snapshot(path : String) -> Unit {
  match read_text(path) {
    Some(text) => println(@fix.snapshot_of(text))
    None => println("cannot read " + path + " (missing or not UTF-8)")
  }
}

///|
/// Apply the manifest in dry-run mode, printing a diff per file, or write the
/// result when `--write` is present.
fn run_fix(manifest_path : String, write : Bool) -> Unit {
  let text = match read_text(manifest_path) {
    Some(v) => v
    None => {
      println("cannot read " + manifest_path)
      return
    }
  }
  let plans = @fix.parse_manifest(text)
  if plans.length() == 0 {
    println("no fixes in " + manifest_path)
    return
  }
  // A write run is a transaction: every file must be readable and every fix set
  // must pass before a single byte is written, so a refused set leaves the whole
  // run untouched instead of landing whichever files happened to come first.
  if write {
    let texts : Array[String] = []
    let mut read_failed = false
    for i = 0; i < plans.length(); i = i + 1 {
      match read_text(plans[i].path) {
        Some(v) => texts.push(v)
        None => {
          println("cannot read " + plans[i].path + " (missing or not UTF-8)")
          read_failed = true
        }
      }
    }
    if read_failed {
      println("0 applied, 0 refused, 0 failed")
      return
    }
    let bad = @fix.verify(plans, texts)
    if bad >= 0 {
      let reason = @fix.check(texts[bad], plans[bad].fixes).unwrap()
      println("refused " + plans[bad].path + ": " + @fix.describe(reason))
      println("0 applied, 1 refused, 0 failed")
      return
    }
    // A plan may name the hash of the file it was produced against. When it does,
    // a file that no longer hashes to it is refused, so re-running an insertion
    // does not insert the same text a second time.
    let mut stale = -1
    for i = 0; i < plans.length(); i = i + 1 {
      match plans[i].snapshot {
        Some(want) =>
          if stale < 0 && @fix.snapshot_of(texts[i]) != want {
            stale = i
          }
        None => ()
      }
    }
    if stale >= 0 {
      println(
        "refused " +
        plans[stale].path +
        ": the file changed since this fix set was produced",
      )
      println("0 applied, 1 refused, 0 failed")
      return
    }
  }
  let mut applied = 0
  let mut refused = 0
  let mut failed = 0
  for i = 0; i < plans.length(); i = i + 1 {
    let plan = plans[i]
    let source = match read_text(plan.path) {
      Some(v) => v
      None => {
        println("cannot read " + plan.path)
        continue
      }
    }
    match @fix.apply(source, plan.fixes) {
      Applied(next) =>
        if next == source {
          println("unchanged " + plan.path)
        } else if write {
          let ok = write_text(plan.path, next)
          if ok {
            applied = applied + 1
            println("fixed " + plan.path)
          } else {
            failed = failed + 1
            println("cannot write " + plan.path)
          }
        } else {
          applied = applied + 1
          println("--- " + plan.path)
          println(@fix.diff(source, next))
        }
      Refused(reason) => {
        refused = refused + 1
        println("refused " + plan.path + ": " + @fix.describe(reason))
      }
    }
  }
  println(
    "" +
    applied.to_string() +
    " applied, " +
    refused.to_string() +
    " refused, " +
    failed.to_string() +
    " failed",
  )
}

///|
fn main {
  let args = @env.args()
  let render_args = args_after(args, "render")
  let fix_args = args_after(args, "fix")
  if render_args.length() >= 2 {
    match
      @moonc.render_line(render_args[0], "input.mbt", render_args[1], false) {
      Some(out) => println(out)
      None => println("not a diagnostic record")
    }
  } else if fix_args.length() >= 1 {
    let mut write = false
    for i = 1; i < fix_args.length(); i = i + 1 {
      if fix_args[i] == "--write" {
        write = true
      }
    }
    run_fix(fix_args[0], write)
  } else if args_after(args, "snapshot").length() >= 1 {
    run_snapshot(args_after(args, "snapshot")[0])
  } else {
    println(usage())
  }
}
