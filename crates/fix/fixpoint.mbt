///|
/// The result of applying fixes until a round produces none.
///
/// `Converged` and `LimitReached` carry the text the caller should write;
/// `Refused` carries the text of the round that was refused, which is also the
/// last text the caller may rely on.
pub(all) enum FixpointOutcome {
  /// No further fix applies to the final text. The number is how many rounds
  /// changed it.
  Converged(String, Int32)
  /// `max_rounds` rounds were made and the producer still returned fixes. The
  /// text is the last one produced; nothing is discarded, and the caller decides
  /// whether to keep it, retry with a larger cap, or treat the producer as
  /// non-converging.
  LimitReached(String, Int32)
  /// A round was refused. The text is that round's input, byte for byte, and the
  /// number is how many rounds changed the text before it.
  Refused(String, Refusal, Int32)
}

///|
/// Apply `next_fixes` repeatedly until it stops proposing edits.
///
/// `next_fixes` is called with the current text and returns the fixes that apply
/// to it; an empty array is what ends the loop. A run terminates in one of three
/// ways, so a producer that keeps proposing edits cannot hang the caller:
///
/// - `Converged`: the producer returned no fixes, or returned fixes whose
///   application leaves the text unchanged. Applying a no-op set again would
///   repeat it forever, so it ends the loop rather than burning the cap.
/// - `Refused`: a round's set failed `check` (range, character boundary,
///   overlap) or produced no text to apply. The text of that round is preserved.
/// - `LimitReached`: `max_rounds` rounds all changed the text and the producer
///   still had fixes. The last text is returned; the producer is not trusted to
///   converge, and the caller decides what to do with it.
///
/// `max_rounds` bounds the loop, not the amount of work: every round is one
/// `check` plus one apply, both linear in the text. A negative or zero cap still
/// asks the producer once, so the outcome distinguishes "nothing to do" from
/// "fixes exist but the cap forbids applying them".
pub fn apply_fixpoint(
  text : String,
  next_fixes : (String) -> Array[@error-report.Fix],
  max_rounds : Int32,
) -> FixpointOutcome {
  let mut cur = text
  let mut rounds = 0
  let mut done : FixpointOutcome? = None
  while done is None && rounds < max_rounds {
    let fixes = next_fixes(cur)
    if fixes.length() == 0 {
      done = Some(Converged(cur, rounds))
    } else {
      match apply(cur, fixes) {
        Refused(reason) => done = Some(Refused(cur, reason, rounds))
        Applied(next_text) =>
          if next_text == cur {
            // The set applied without changing a byte. Asking again would
            // produce the same set and the same no-op, so this is a fixed point.
            done = Some(Converged(cur, rounds))
          } else {
            cur = next_text
            rounds = rounds + 1
          }
      }
    }
  }
  match done {
    Some(outcome) => outcome
    None =>
      // Either the cap ran out or the cap was zero. One last ask separates a
      // producer with nothing to do from one that was stopped by the cap.
      if next_fixes(cur).length() == 0 {
        Converged(cur, rounds)
      } else {
        LimitReached(cur, rounds)
      }
  }
}
