///|
/// One file after a successful transaction: where it goes and what it becomes.
pub(all) struct AppliedFile {
  path : String
  text : String
}

///|
/// The result of trying to land a transaction.
///
/// `AllApplied` carries the text every file should be written with. A caller that
/// only needs a count can use `files.length()`.
pub(all) enum TransactionOutcome {
  AllApplied(Array[AppliedFile])
  Refused(String, Refusal)
}

///|
/// The first refusal in a transaction, with the index it belongs to.
///
/// Range, boundary and intersection checks run first, then the optional file
/// snapshot. The snapshot is the stronger claim: it refuses any change to the
/// file at all, while `check` only refuses a fix set that cannot apply. The
/// reason is returned with the index so a caller does not have to run `check`
/// again and trip over the case where `check` passes but the snapshot does not.
pub fn first_refusal(
  plans : Array[FilePlan],
  texts : Array[String],
) -> (Int32, Refusal)? {
  let mut i = 0
  let mut bad : (Int32, Refusal)? = None
  while bad is None && i < plans.length() && i < texts.length() {
    match check(texts[i], plans[i].fixes) {
      Some(reason) => bad = Some((i, reason))
      None =>
        match plans[i].snapshot {
          Some(want) =>
            if snapshot_of(texts[i]) != want {
              // A snapshot covers the whole file, so the plan index is the
              // position reported; `describe` names it "fix i".
              bad = Some((i, Refusal::Stale(i)))
            } else {
              i = i + 1
            }
          None => i = i + 1
        }
    }
  }
  bad
}

///|
/// Dry-check every plan in the transaction without writing anything.
///
/// The purpose of a transaction is "all or nothing": if any file would refuse,
/// nothing is written. This function computes the verdict first and returns the
/// index of the first file that would refuse, or -1 when the whole transaction
/// would land. A plan that names a snapshot is also checked against the text it
/// was given, so a file changed since the fixes were produced is refused.
pub fn verify(plans : Array[FilePlan], texts : Array[String]) -> Int32 {
  match first_refusal(plans, texts) {
    Some((bad, _)) => bad
    None => -1
  }
}

///|
/// Apply every plan and return the new text of every file, or refuse the whole
/// thing.
///
/// Because the caller supplies the already-read texts and writes them back only
/// when this returns `AllApplied`, a refused transaction leaves every file
/// untouched. The IO is outside this pure function by design. Every plan appears
/// in `AllApplied`, including one whose text does not change, so the caller can
/// decide what to write without diffing again.
pub fn apply_all(
  plans : Array[FilePlan],
  texts : Array[String],
) -> TransactionOutcome {
  match first_refusal(plans, texts) {
    Some((bad_index, reason)) => Refused(plans[bad_index].path, reason)
    None => {
      let files : Array[AppliedFile] = []
      let mut i = 0
      while i < plans.length() && i < texts.length() {
        match apply(texts[i], plans[i].fixes) {
          Applied(next) => files.push({ path: plans[i].path, text: next, })
          // `first_refusal` already ran `check`, so this branch is unreachable
          // today. It stays so a future divergence between the two functions
          // refuses the transaction instead of silently dropping a file.
          Refused(reason) => return Refused(plans[i].path, reason)
        }
        i = i + 1
      }
      AllApplied(files)
    }
  }
}
