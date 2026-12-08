///|
/// The fixes requested for one file.
pub(all) struct FilePlan {
  path : String
  fixes : Array[@error-report.Fix]
  /// The hash of the file the fixes were produced against, when the manifest
  /// names one. A file whose bytes no longer hash to it is refused, which is what
  /// keeps a re-run from inserting the same text twice.
  snapshot : String?
}

///|
/// Split one manifest line into its four fields.
fn fields(line : String) -> Array[String] {
  // A tab-separated line keeps a trailing empty field, so `path<TAB>start<TAB>len<TAB>`
  // is four parts and an explicit deletion stays distinguishable from a line that
  // simply stopped early. `String::split` drops the trailing empty field, which is
  // why this scans instead.
  let out : Array[String] = []
  let mut cur : Array[Char] = []
  for c in line.to_array() {
    if c.to_int() == 9 {
      out.push(String::from_array(cur))
      // Rebind instead of clearing: clearing in place would empty the array the
      // string just took its characters from.
      cur = []
    } else {
      cur.push(c)
    }
  }
  out.push(String::from_array(cur))
  out
}

///|
fn to_int(text : String) -> Int32? {
  let chars = text.to_array()
  if chars.length() == 0 {
    return None
  }
  let mut i = 0
  let mut value = 0
  let mut neg = false
  if chars[0].to_int() == 45 {
    neg = true
    i = 1
  }
  let mut digits = 0
  while i < chars.length() {
    let v = chars[i].to_int()
    if v < 48 || v > 57 {
      return None
    }
    value = value * 10 + (v - 48)
    digits = digits + 1
    i = i + 1
  }
  if digits == 0 {
    return None
  }
  if neg {
    Some(-value)
  } else {
    Some(value)
  }
}

///|
fn make_fix(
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
/// Whether `path` is the sibling backup the CLI keeps during a write. A manifest
/// that names one is refused, because that file holds another target's previous
/// bytes and must not be treated as a fix target itself.
fn is_backup_path(path : String) -> Bool {
  let suffix = ".errata-backup"
  let n = suffix.length()
  if path.length() <= n {
    return path == suffix
  }
  path[path.length() - n:].to_owned() == suffix
}

///|
/// Parse a fix manifest.
///
/// One fix per line: path, start, length, replacement, separated by tabs.
/// Blank lines and lines starting with a hash are ignored, and a malformed line
/// is skipped instead of aborting the manifest.
pub fn parse_manifest(text : String) -> Array[FilePlan] {
  let paths : Array[String] = []
  let groups : Array[Array[@error-report.Fix]] = []
  let snapshots : Array[String?] = []
  for raw in text.split("\n") {
    // Strip trailing carriage returns and spaces only. A trailing tab is the
    // empty replacement column of a deletion, and `trim` treats a tab as
    // whitespace, which would erase the distinction this parser relies on.
    let chars = raw.to_array()
    let mut end = chars.length()
    while end > 0 &&
          (chars[end - 1].to_int() == 13 || chars[end - 1].to_int() == 32) {
      end = end - 1
    }
    // Leading whitespace is not part of a path, so drop it; trailing tabs are
    // kept because the last one is the empty replacement column.
    let mut begin = 0
    while begin < end &&
          (chars[begin].to_int() == 32 || chars[begin].to_int() == 9) {
      begin = begin + 1
    }
    let kept : Array[Char] = []
    for k = begin; k < end; k = k + 1 {
      kept.push(chars[k])
    }
    let line = String::from_array(kept)
    let trimmed = line.trim()
    let skip = trimmed == "" || trimmed.has_prefix("#")
    if !skip {
      let parts = fields(line)
      // Four parts are required: the fourth may be empty (a deletion) but a line
      // that stops after three parts is malformed and is skipped, so a missing
      // replacement cannot silently turn into a deletion.
      //
      // A path ending in the backup suffix is not a fix either: the CLI saves a
      // target's previous bytes to `<path>.errata-backup`, so a plan for such a
      // path would be overwritten by the backup of the plan that owns it. Skipped
      // like any other line that cannot be honoured.
      if parts.length() >= 4 && !is_backup_path(parts[0]) {
        match to_int(parts[1].trim().to_owned()) {
          Some(start) =>
            match to_int(parts[2].trim().to_owned()) {
              Some(len) => {
                let fix = make_fix(start, len, parts[3])
                let mut found = -1
                for k = 0; k < paths.length(); k = k + 1 {
                  if found < 0 && paths[k] == parts[0] {
                    found = k
                  }
                }
                if found < 0 {
                  let g : Array[@error-report.Fix] = [fix]
                  paths.push(parts[0])
                  groups.push(g)
                  snapshots.push(
                    if parts.length() >= 5 {
                      Some(parts[4])
                    } else {
                      None
                    },
                  )
                } else {
                  groups[found].push(fix)
                }
              }
              None => ()
            }
          None => ()
        }
      }
    }
  }
  let plans : Array[FilePlan] = []
  for i = 0; i < paths.length(); i = i + 1 {
    plans.push({ path: paths[i], fixes: groups[i], snapshot: snapshots[i], })
  }
  plans
}
