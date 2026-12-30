///|
fn fp_fix(
  start : Int32,
  len : Int32,
  replacement : String,
) -> @error-report.Fix {
  {
    source: @error-report.SourceId(0),
    span: @error-report.Span::{ start, len, },
    replacement,
    description: "",
  }
}

///|
fn fp_none(_s : String) -> Array[@error-report.Fix] {
  []
}

///|
/// `old` -> `mid` -> `new`, then nothing. Two rounds converge.
fn fp_chain(s : String) -> Array[@error-report.Fix] {
  if s == "old" {
    [fp_fix(0, 3, "mid")]
  } else if s == "mid" {
    [fp_fix(0, 3, "new")]
  } else {
    []
  }
}

///|
/// A set whose replacement reproduces the text it replaces: applying it changes
/// no byte, so the loop must treat it as a fixed point instead of re-asking.
fn fp_noop(s : String) -> Array[@error-report.Fix] {
  if s == "abc" {
    [fp_fix(0, 3, "abc")]
  } else {
    []
  }
}

///|
/// Insert one byte at the end every time. Never converges.
fn fp_append(s : String) -> Array[@error-report.Fix] {
  [fp_fix(@utf8.encode(s).length(), 0, "!")]
}

///|
/// Refused on the first round: two fixes over the same byte.
fn fp_overlap_first(_s : String) -> Array[@error-report.Fix] {
  [fp_fix(0, 1, "X"), fp_fix(0, 1, "Y")]
}

///|
/// One round applies, the next one is refused: the refusal must keep the text
/// of the round that was refused, not the original input.
fn fp_refuse_second(s : String) -> Array[@error-report.Fix] {
  if s == "abc" {
    [fp_fix(1, 1, "Z")]
  } else {
    [fp_fix(0, 1, "X"), fp_fix(0, 1, "Y")]
  }
}

///|
fn fp_text(o : FixpointOutcome) -> String {
  match o {
    Converged(s, _) => s
    LimitReached(s, _) => s
    Refused(s, _, _) => s
  }
}

///|
fn fp_rounds(o : FixpointOutcome) -> Int32 {
  match o {
    Converged(_, r) => r
    LimitReached(_, r) => r
    Refused(_, _, r) => r
  }
}

///|
fn fp_reason(o : FixpointOutcome) -> String {
  match o {
    Refused(_, r, _) =>
      match r {
        OutOfRange(a, b) => "range(" + a.to_string() + "," + b.to_string() + ")"
        Overlap(a, b) => "overlap(" + a.to_string() + "," + b.to_string() + ")"
        NotBoundary(i) => "boundary(" + i.to_string() + ")"
        Stale(i) => "stale(" + i.to_string() + ")"
      }
    Converged(_, _) => "converged"
    LimitReached(_, _) => "limit"
  }
}

///|
test "fixpoint: nothing to do converges in zero rounds" {
  let o = apply_fixpoint("abc", fp_none, 4)
  assert_eq(fp_text(o), "abc")
  assert_eq(fp_rounds(o), 0)
  assert_eq(fp_reason(o), "converged")
}

///|
test "fixpoint: a chain of two fixes converges after two rounds" {
  let o = apply_fixpoint("old", fp_chain, 4)
  assert_eq(fp_text(o), "new")
  assert_eq(fp_rounds(o), 2)
}

///|
test "fixpoint: a no-op set is a fixed point, not an endless loop" {
  let o = apply_fixpoint("abc", fp_noop, 4)
  assert_eq(fp_text(o), "abc")
  assert_eq(fp_rounds(o), 0)
}

///|
test "fixpoint: a producer that never settles stops at the cap" {
  let o = apply_fixpoint("abc", fp_append, 3)
  assert_eq(fp_text(o), "abc!!!")
  assert_eq(fp_rounds(o), 3)
  assert_eq(fp_reason(o), "limit")
}

///|
test "fixpoint: a zero cap reports fixes without applying them" {
  let o = apply_fixpoint("abc", fp_append, 0)
  assert_eq(fp_text(o), "abc")
  assert_eq(fp_rounds(o), 0)
  assert_eq(fp_reason(o), "limit")
}

///|
test "fixpoint: a refusal on the first round leaves the text alone" {
  let o = apply_fixpoint("abc", fp_overlap_first, 4)
  assert_eq(fp_text(o), "abc")
  assert_eq(fp_rounds(o), 0)
  assert_eq(fp_reason(o), "overlap(0,1)")
}

///|
test "fixpoint: a refusal in a later round keeps that round's text" {
  let o = apply_fixpoint("abc", fp_refuse_second, 4)
  assert_eq(fp_text(o), "aZc")
  assert_eq(fp_rounds(o), 1)
  assert_eq(fp_reason(o), "overlap(0,1)")
}
