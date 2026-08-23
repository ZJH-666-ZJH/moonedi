///|
/// A parsed X12 segment. Elements do not include the segment terminator.
pub(all) struct Segment {
  tag : String
  elements : Array[String]
  line : Int
} derive(Eq, Debug)

///|
pub(all) struct Finding {
  code : String
  message : String
  line : Int
} derive(Eq, Debug)

///|
pub(all) struct Interchange {
  segments : Array[Segment]
  element_separator : Char
  terminator : Char
} derive(Eq, Debug)

///|
pub(all) struct Validation {
  valid : Bool
  findings : Array[Finding]
  transaction_count : Int
} derive(Eq, Debug)

///|
fn finding(code : String, message : String, line : Int) -> Finding {
  { code, message, line }
}

///|
pub fn parse(source : String) -> Result[Interchange, Finding] {
  if source.length() < 106 || !source.has_prefix("ISA") {
    return Err(
      finding(
        "x12.isa.missing", "source must start with a complete ISA segment", 1,
      ),
    )
  }
  let chars = source.to_array()
  let element_separator = chars[3]
  let terminator = chars[105]
  let raw = source.replace(old="\r\n", new="\n").replace(old="\r", new="\n")
  let segments : Array[Segment] = []
  let mut start = 0
  let mut line = 1
  for index, char in raw {
    if char == terminator {
      let part = raw[start:index].trim()
      if !part.is_empty() {
        let fields = part
          .split(element_separator.to_string())
          .map(fn(v) { v.to_owned() })
          .collect()
        if fields.length() == 0 || fields[0].is_empty() {
          return Err(
            finding("x12.segment.empty", "segment identifier is empty", line),
          )
        }
        let tag = fields[0]
        let elements = fields[1:].to_owned()
        segments.push({ tag, elements, line })
      }
      start = index + 1
      line = line + 1
    }
  }
  if start < raw.length() && !raw[start:].trim().is_empty() {
    return Err(
      finding(
        "x12.terminator.missing", "final segment terminator is missing", line,
      ),
    )
  }
  if segments.length() == 0 || segments[0].tag != "ISA" {
    return Err(finding("x12.isa.missing", "ISA must be the first segment", 1))
  }
  Ok({ segments, element_separator, terminator })
}

///|
fn value(segment : Segment, index : Int) -> String {
  if index < segment.elements.length() {
    segment.elements[index]
  } else {
    ""
  }
}

///|
fn add(
  findings : Array[Finding],
  code : String,
  message : String,
  line : Int,
) -> Unit {
  findings.push(finding(code, message, line))
}

///|
fn number(value : String) -> Int? {
  if value.is_empty() {
    return None
  }
  let mut n = 0
  for c in value {
    if c < '0' || c > '9' {
      return None
    }
    n = n * 10 + c.to_int() - '0'.to_int()
  }
  Some(n)
}

///|
pub fn validate(interchange : Interchange) -> Validation {
  let ss = interchange.segments
  let findings : Array[Finding] = []
  if ss[0].tag != "ISA" {
    add(findings, "x12.isa.order", "ISA must be first", ss[0].line)
  }
  let mut transactions = 0
  let mut current_st : Segment? = None
  let mut current_group : Segment? = None
  for segment in ss {
    match segment.tag {
      "GS" => current_group = Some(segment)
      "GE" =>
        match current_group {
          Some(gs) => {
            if value(segment, 1) != value(gs, 5) {
              add(
                findings,
                "x12.ge.count",
                "GE transaction count does not match GS",
                segment.line,
              )
            }
            current_group = None
          }
          None =>
            add(findings, "x12.ge.orphan", "GE has no open GS", segment.line)
        }
      "ST" => {
        transactions = transactions + 1
        current_st = Some(segment)
      }
      "SE" =>
        match current_st {
          Some(st) => {
            if value(segment, 1) != value(st, 1) {
              add(
                findings,
                "x12.se.control",
                "SE control number does not match ST",
                segment.line,
              )
            }
            match (number(value(segment, 0)), Some(segment.line)) {
              (Some(count), _) =>
                if count < 2 {
                  add(
                    findings,
                    "x12.se.count",
                    "SE must count ST through SE",
                    segment.line,
                  )
                }
              (None, _) =>
                add(
                  findings,
                  "x12.se.count.invalid",
                  "SE segment count is not numeric",
                  segment.line,
                )
            }
            current_st = None
          }
          None =>
            add(findings, "x12.se.orphan", "SE has no open ST", segment.line)
        }
      "IEA" => {
        match number(value(segment, 0)) {
          Some(count) =>
            if count != count_tag(ss, "GS") {
              add(
                findings,
                "x12.iea.count",
                "IEA group count does not match GS count",
                segment.line,
              )
            }
          None =>
            add(
              findings,
              "x12.iea.count.invalid",
              "IEA group count is not numeric",
              segment.line,
            )
        }
        if value(segment, 1) != value(ss[0], 12) {
          add(
            findings,
            "x12.iea.control",
            "IEA control number does not match ISA",
            segment.line,
          )
        }
      }
      _ => ()
    }
  }
  if ss[ss.length() - 1].tag != "IEA" {
    add(
      findings,
      "x12.iea.missing",
      "IEA must be the final segment",
      ss[ss.length() - 1].line,
    )
  }
  { valid: findings.length() == 0, findings, transaction_count: transactions }
}

///|
fn count_tag(ss : Array[Segment], tag : String) -> Int {
  ss.fold(init=0, fn(total, s) { if s.tag == tag { total + 1 } else { total } })
}

///|
pub fn acknowledgement(
  interchange : Interchange,
  validation : Validation,
) -> String {
  let sep = interchange.element_separator.to_string()
  let term = interchange.terminator.to_string()
  let isa = interchange.segments[0]
  let control = value(isa, 12)
  let status = if validation.valid { "A" } else { "R" }
  let error_count = validation.findings.length().to_string()
  "ST" +
  sep +
  "997" +
  sep +
  "0001" +
  term +
  "AK1" +
  sep +
  "PO" +
  sep +
  "1" +
  term +
  "AK9" +
  sep +
  status +
  sep +
  validation.transaction_count.to_string() +
  sep +
  validation.transaction_count.to_string() +
  sep +
  error_count +
  term +
  "SE" +
  sep +
  "3" +
  sep +
  "0001" +
  term +
  "GE" +
  sep +
  "1" +
  sep +
  "1" +
  term +
  "IEA" +
  sep +
  "1" +
  sep +
  control +
  term
}

///|
pub fn normalize(interchange : Interchange) -> String {
  let sep = interchange.element_separator.to_string()
  let term = interchange.terminator.to_string()
  interchange.segments
  .map(fn(s) { s.tag + sep + s.elements.join(sep) + term })
  .join("")
}
