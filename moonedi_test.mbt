///|
test "rejects incomplete ISA" {
  let result = parse("ISA*short~")
  assert_true(result is Err(_))
}

///|
test "validates and acknowledges an interchange" {
  let source = "ISA*00*          *00*          *ZZ*SENDER         *ZZ*RECEIVER       *260823*1200*U*00401*000000001*0*P*>~GS*PO*S*R*20260823*1200*1*X*004010~ST*850*0001~BEG*00*PO1~SE*3*0001~GE*1*1~IEA*1*000000001~"
  let interchange = parse(source).unwrap()
  let result = validate(interchange)
  assert_true(result.valid)
  assert_eq(result.transaction_count, 1)
  assert_true(acknowledgement(interchange, result).contains("AK9*A"))
}

///|
test "reports control mismatch" {
  let source = "ISA*00*          *00*          *ZZ*SENDER         *ZZ*RECEIVER       *260823*1200*U*00401*000000001*0*P*>~GS*PO*S*R*20260823*1200*1*X*004010~ST*850*0001~SE*3*9999~GE*1*1~IEA*1*000000001~"
  let result = validate(parse(source).unwrap())
  assert_false(result.valid)
  assert_eq(result.findings[0].code, "x12.se.control")
}
