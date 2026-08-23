///|
test "missing terminator has diagnostic" {
  assert_eq(parse("ISA*short").unwrap_err().code, "x12.isa.missing")
}
