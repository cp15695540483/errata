///|
fn plan(
  path : String,
  start : Int32,
  len : Int32,
  replacement : String,
) -> FilePlan {
  let fix : @error-report.Fix = {
    source: @error-report.SourceId(0),
    span: @error-report.Span::{ start, len, },
    replacement,
    description: "",
  }
  { path, fixes: [fix], snapshot: None, }
}

///|
fn plan_with_snapshot(
  path : String,
  start : Int32,
  len : Int32,
  replacement : String,
  snapshot : String,
) -> FilePlan {
  let p = plan(path, start, len, replacement)
  { path: p.path, fixes: p.fixes, snapshot: Some(snapshot), }
}

///|
test "a stale snapshot refuses the whole transaction" {
  // D1: the file on disk no longer matches what the fixes were produced against,
  // so the whole transaction must be refused before anything is applied.
  let plans = [plan_with_snapshot("a.mbt", 0, 1, "X", snapshot_of("old"))]
  match apply_all(plans, ["new-content"]) {
    Refused(path, reason) => {
      assert_eq(path, "a.mbt")
      assert_eq(reason is Stale(_), true)
    }
    AllApplied(_) => assert_eq("a stale snapshot must refuse", "applied")
  }
}

///|
test "a successful transaction returns the new text" {
  // D2 + D3: a success must hand the rewritten text back, not a count.
  let plans = [plan("a.mbt", 0, 1, "X")]
  match apply_all(plans, ["abc"]) {
    AllApplied(files) => {
      assert_eq(files.length(), 1)
      assert_eq(files[0].path, "a.mbt")
      assert_eq(files[0].text, "Xbc")
    }
    Refused(_, _) => assert_eq("a valid plan must apply", "refused")
  }
}

///|
test "a matching snapshot applies and returns the new text" {
  let plans = [plan_with_snapshot("a.mbt", 0, 1, "X", snapshot_of("abc"))]
  match apply_all(plans, ["abc"]) {
    AllApplied(files) => assert_eq(files[0].text, "Xbc")
    Refused(_, _) => assert_eq("a matching snapshot must apply", "refused")
  }
}

///|
test "first_refusal reports a stale snapshot with its index" {
  // The CLI pre-flights every plan in a dry run as well as in a write run, so
  // this verdict is what a preview prints: a plan whose snapshot no longer
  // matches comes back as Stale with its own index and is never previewed as an
  // edit.
  let plans = [
    plan("a.mbt", 0, 1, "X"),
    plan_with_snapshot("b.mbt", 0, 1, "Y", snapshot_of("old")),
  ]
  match first_refusal(plans, ["abc", "new-content"]) {
    Some((bad, reason)) => {
      assert_eq(bad, 1)
      assert_eq(reason is Stale(_), true)
    }
    None => assert_eq("a stale snapshot must refuse", "applied")
  }
}

///|
test "a valid transaction applies every file" {
  let plans = [plan("a", 0, 1, "A"), plan("b", 0, 1, "B")]
  let texts = ["x", "y"]
  match apply_all(plans, texts) {
    AllApplied(files) => {
      assert_eq(files.length(), 2)
      assert_eq(files[0].text, "A")
      assert_eq(files[1].text, "B")
    }
    Refused(p, _) => assert_eq(p, "should not happen")
  }
}

///|
test "a refused transaction reports the failing file" {
  let plans = [plan("a", 0, 1, "A"), plan("b", 5, 1, "B")]
  let texts = ["x", "y"]
  match apply_all(plans, texts) {
    AllApplied(_) => assert_eq(true, false)
    Refused(p, _) => assert_eq(p, "b")
  }
}

///|
test "verify reports the first problem" {
  let plans = [plan("a", 0, 1, "A"), plan("b", 5, 1, "B")]
  let texts = ["x", "y"]
  assert_eq(verify(plans, texts), 1)
  // The same verdict with the reason, so a caller does not run `check` twice.
  match first_refusal(plans, texts) {
    Some((bad, _)) => assert_eq(bad, 1)
    None => assert_eq(true, false)
  }
}

///|
test "an unchanged file is returned with its original text" {
  let plans = [plan("a", 0, 1, "x")]
  let texts = ["x"]
  match apply_all(plans, texts) {
    AllApplied(files) => {
      assert_eq(files.length(), 1)
      assert_eq(files[0].text, "x")
    }
    Refused(_, _) => assert_eq(true, false)
  }
}
