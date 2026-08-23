///|
test "acknowledgement accepts valid input" {
  let value = parse(
    "ISA*00*          *00*          *ZZ*SENDER         *ZZ*RECEIVER       *260823*1200*U*00401*000000001*0*P*>~GS*PO*S*R*20260823*1200*1*X*004010~ST*850*0001~BEG*00*PO1~SE*3*0001~GE*1*1~IEA*1*000000001~",
  ).unwrap()
  assert_true(acknowledgement(value, validate(value)).contains("AK9*A"))
}
