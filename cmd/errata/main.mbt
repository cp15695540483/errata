///|
fn usage() -> String {
  "usage: errata render <json-record> <source-text> | errata fix <manifest> [--write] | errata snapshot <path>\n\ncommands:\n  render <json-record> <source-text>  print one compiler record against a source text\n  fix <manifest> [--write]            preview or apply a tab-separated fix manifest\n  snapshot <path>                    print the content hash for the manifest's fifth column\n\noptions:\n  --help, -h                          print this message\n  --write                             write the result instead of printing a diff\n\nexit status: 0 for applied, unchanged and refused alike; a refusal is reported on\nstdout as data rather than as a process failure."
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
/// Write `next` to `path` without ever leaving a truncated target behind.
///
/// `write_bytes_to_file` opens the target, truncates it and only then writes, so a
/// failure halfway leaves a 0-byte or half file. The caller's rollback list cannot
/// repair that, because it only learns about writes that returned true. Copying
/// `original` to `<path>.errata-backup` first keeps the bytes recoverable: if the
/// copy itself fails, not one byte of the target was touched; if the write fails,
/// the backup is written back over the target; if even the restore fails, the
/// backup is kept and its path printed, so the content can still be recovered by
/// hand. Every other path removes the backup.
fn write_text_safe(path : String, original : String, next : String) -> Bool {
  let backup = path + ".errata-backup"
  @fs.write_bytes_to_file(backup, @utf8.encode(original)) catch {
    _ => return false
  }
  let mut written = true
  @fs.write_bytes_to_file(path, @utf8.encode(next)) catch {
    _ => written = false
  }
  if !written {
    let mut restored = true
    @fs.write_bytes_to_file(path, @utf8.encode(original)) catch {
      _ => restored = false
    }
    if restored {
      remove_backup(backup)
    } else {
      println("left a backup at " + backup)
    }
    return false
  }
  remove_backup(backup)
  true
}

///|
/// Drop a backup that is no longer needed. A failure here is not fatal: the target
/// already holds what it should, and Windows can refuse the delete while another
/// handle on the backup is still open.
fn remove_backup(backup : String) -> Unit {
  @fs.remove_file(backup) catch {
    _ => println("could not remove the backup at " + backup)
  }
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
/// result when `--write` is present. Both modes pre-check every plan first, so
/// the verdict — including a stale snapshot — does not depend on `--write`.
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
  // Both modes read every target and pre-check every plan before printing
  // anything. A run is a transaction in the same sense whether or not `--write`
  // was passed: the fifth manifest column is a claim about the file's content,
  // so a preview that ignored it would print a diff the write run then refuses.
  // A file that cannot be read stops the run here, which also keeps `texts[i]`
  // aligned with `plans[i]` instead of reporting a verdict on half a manifest.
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
  // A plan may name the hash of the file it was produced against. `first_refusal`
  // checks that snapshot with the fix set, and returns the reason with the
  // index, so this path never runs `check` a second time and never unwraps a
  // `None` when the only problem is a stale file. It runs outside the `--write`
  // branch because a refusal is the same verdict either way: a stale set is
  // reported as refused, never as a diff that would not land.
  match @fix.first_refusal(plans, texts) {
    Some((bad, reason)) => {
      let detail = match reason {
        @fix.Stale(_) => "the file changed since this fix set was produced"
        _ => @fix.describe(reason)
      }
      println("refused " + plans[bad].path + ": " + detail)
      println("0 applied, 1 refused, 0 failed")
      return
    }
    None => ()
  }
  let mut applied = 0
  let mut refused = 0
  // `texts[i]` is the pre-checked original of `plans[i]`, so it is both the
  // source to apply against and the text to restore on rollback.
  let written : Array[(String, String)] = []
  let mut failed_path : String? = None
  for i = 0; i < plans.length(); i = i + 1 {
    let plan = plans[i]
    let source = texts[i]
    match @fix.apply(source, plan.fixes) {
      Applied(next) =>
        if next == source {
          println("unchanged " + plan.path)
        } else if write {
          if write_text_safe(plan.path, source, next) {
            applied = applied + 1
            written.push((plan.path, source))
            println("fixed " + plan.path)
          } else {
            failed_path = Some(plan.path)
            break
          }
        } else {
          applied = applied + 1
          println("--- " + plan.path)
          println(@fix.diff(source, next))
        }
      Refused(reason) => {
        // `first_refusal` already ran `check` on every plan, so this branch is
        // unreachable today. It stays so a future divergence between the two
        // functions reports a refusal instead of printing a diff for it.
        refused = refused + 1
        println("refused " + plan.path + ": " + @fix.describe(reason))
      }
    }
  }
  match failed_path {
    Some(path) => {
      // A rollback can fail too, for example when the disk that refused the write
      // also refuses the restore. Report how many files need manual attention
      // instead of claiming the transaction was undone.
      let mut rollback_failed = 0
      for i = 0; i < written.length(); i = i + 1 {
        let (p, original) = written[i]
        // The restore is a write too, so it goes through the same guard: what is
        // on disk now becomes its backup, and a restore that fails keeps that
        // backup rather than truncating the file a second time.
        let current = match read_text(p) {
          Some(v) => v
          None => ""
        }
        if !write_text_safe(p, current, original) {
          rollback_failed = rollback_failed + 1
        }
      }
      println("cannot write " + path)
      if rollback_failed == 0 {
        println(
          "0 applied, 0 refused, 1 failed (rolled back " +
          written.length().to_string() +
          " file(s))",
        )
      } else {
        println(
          "0 applied, 0 refused, 1 failed (WARNING: " +
          rollback_failed.to_string() +
          " file(s) could not be restored)",
        )
      }
      return
    }
    None => ()
  }
  println(
    "" +
    applied.to_string() +
    " applied, " +
    refused.to_string() +
    " refused, 0 failed",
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
