///|
test "identical text has no diff" {
  assert_eq(diff("a\nb", "a\nb"), "")
}

///|
test "a changed line shows as minus and plus" {
  let d = diff("a\nb\nc", "a\nB\nc")
  assert_eq(d.contains("-b"), true)
  assert_eq(d.contains("+B"), true)
}

///|
test "an inserted line shows as plus" {
  let d = diff("a\nb", "a\nx\nb")
  assert_eq(d.contains("+x"), true)
}

///|
test "a deleted line shows as minus" {
  let d = diff("a\nx\nb", "a\nb")
  assert_eq(d.contains("-x"), true)
}

///|
test "a manifest groups fixes by path" {
  let text = "a.mbt\t0\t1\tX\na.mbt\t2\t1\tY"
  let plans = parse_manifest(text)
  assert_eq(plans.length(), 1)
  assert_eq(plans[0].path, "a.mbt")
  assert_eq(plans[0].fixes.length(), 2)
}

///|
test "comments and blank lines are skipped" {
  let text = "# note\n\na.mbt\t1\t1\tz"
  let plans = parse_manifest(text)
  assert_eq(plans.length(), 1)
  assert_eq(plans[0].fixes.length(), 1)
}

///|
test "a malformed line is skipped" {
  let text = "a.mbt\tx\t1\tq"
  assert_eq(parse_manifest(text).length(), 0)
}

///|
test "manifest fixes apply to the text" {
  let text = "a.mbt\t0\t1\tA"
  let plans = parse_manifest(text)
  let out = match apply("abc", plans[0].fixes) {
    Applied(s) => s
    Refused(_) => "refused"
  }
  assert_eq(out, "Abc")
}

///|
test "a manifest line with no replacement deletes the range" {
  // `fields` drops a trailing empty field, so this line arrives with three
  // parts. Treating it as malformed would silently ignore the deletion.
  let plans = parse_manifest("a.mbt\t1\t2\t")
  assert_eq(plans.length(), 1)
  assert_eq(plans[0].fixes.length(), 1)
  assert_eq(plans[0].fixes[0].replacement, "")
}

///|
test "a line unchanged between two edits stays context in the diff" {
  let d = diff("line1\nline2\nline3\n", "LINE1\nline2\nLINE3\n")
  assert_eq(d.contains("-line2"), false)
  assert_eq(d.contains("+line2"), false)
  assert_eq(d.contains(" line2"), true)
}

///|
test "a line that stops after three parts is skipped, not a deletion" {
  // Without the trailing tab the replacement column is absent, which is a
  // malformed line; treating it as a deletion would delete by accident.
  let plans = parse_manifest("a.mbt\t1\t2")
  assert_eq(plans.length(), 0)
}

///|
test "leading whitespace does not become part of the path" {
  let plans = parse_manifest("  a.mbt\t0\t1\tZ")
  assert_eq(plans.length(), 1)
  assert_eq(plans[0].path, "a.mbt")
}

///|
test "an empty text has no lines in the diff" {
  // Otherwise the diff shows the empty file as one removed line.
  let d = diff("", "new1")
  assert_eq(d.contains("-\n"), false)
  assert_eq(d.contains("+new1"), true)
}

///|
test "an optional snapshot column is parsed" {
  let plans = parse_manifest("a.mbt\t0\t1\tZ\t6033cc9335b281b1")
  assert_eq(plans.length(), 1)
  match plans[0].snapshot {
    Some(s) => assert_eq(s, "6033cc9335b281b1")
    None => assert_eq("none", "some")
  }
}

///|
test "a manifest without a snapshot column has none" {
  assert_eq(parse_manifest("a.mbt\t0\t1\tZ")[0].snapshot is None, true)
}

///|
test "a path that is a write backup is refused" {
  // The CLI saves a target's previous bytes beside it as `<path>.errata-backup`.
  // A plan naming that file would be overwritten by the backup of the plan that
  // owns it, so the line is skipped instead of becoming a target.
  let plans = parse_manifest("a.mbt\t0\t1\tZ\nb.mbt.errata-backup\t0\t1\tY")
  assert_eq(plans.length(), 1)
  assert_eq(plans[0].path, "a.mbt")
  assert_eq(parse_manifest("b.mbt.errata-backup\t0\t1\tY").length(), 0)
}

///|
test "a backup path is still readable as a suffix" {
  // The check is on the whole last segment, not on a name that merely mentions
  // it: a normal file named after the suffix in the middle stays a target.
  assert_eq(parse_manifest("a.errata-backup.mbt\t0\t1\tZ").length(), 1)
}
