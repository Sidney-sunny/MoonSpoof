///|
test "canonical equivalents share a skeleton including reordered marks and Hangul" {
  assert_eq(@moonspoof.skeleton("é"), @moonspoof.skeleton("e\u0301"))
  assert_eq(
    @moonspoof.skeleton("a\u0315\u0300"),
    @moonspoof.skeleton("a\u0300\u0315"),
  )
  assert_eq(@moonspoof.skeleton("가"), @moonspoof.skeleton("\u1100\u1161"))
  assert_eq(@moonspoof.skeleton("\u321D"), @moonspoof.skeleton("(오전)"))
  assert_eq(
    @moonspoof.skeleton(@moonspoof.skeleton("\u321D")),
    @moonspoof.skeleton("\u321D"),
  )
}

///|
test "full default case folding handles sharp s and Greek sigma" {
  assert_true(@moonspoof.are_confusable_ignore_case("Straße", "STRASSE"))
  assert_true(@moonspoof.are_confusable_ignore_case("σ", "ς"))
  assert_true(@moonspoof.are_confusable_ignore_case("ALICE", "alice"))
  assert_eq(
    @moonspoof.find_confusable_groups_ignore_case(["I", "l"]).length() > 0,
    @moonspoof.are_confusable_ignore_case("I", "l"),
  )
}

///|
test "default ignorables include supplementary variation selectors and bidi overrides" {
  for ch in ["\u034F", "\u061C", "\u202E", "\u2066", "\uFE0F", "\u{E0100}"] {
    assert_eq(@moonspoof.skeleton("admin" + ch), @moonspoof.skeleton("admin"))
    assert_false(@moonspoof.is_allowed_identifier("admin" + ch))
    assert_true(@moonspoof.has_invisible_characters(ch))
  }
}

///|
test "identifier limits count codepoints rather than UTF-16 units" {
  let profile : @moonspoof.IdentifierProfile = {
    allow_mixed_script: true,
    allow_invisible: false,
    max_length: 2,
  }
  assert_true(
    @moonspoof.validate_identifier("\u{20000}\u{20001}", profile~) is Ok(_),
  )
  assert_true(
    @moonspoof.validate_identifier("\u{20000}\u{20001}a", profile~) is Err(_),
  )
  assert_true(@moonspoof.validate_identifier("a\u0000", profile~) is Err(_))
}

///|
test "CJK restriction allows whole Japanese and Korean sets without unrelated scripts" {
  assert_eq(
    @moonspoof.get_restriction_level("a中あア"),
    @moonspoof.RestrictionLevel::HighlyRestrictive,
  )
  assert_eq(
    @moonspoof.get_restriction_level("a中가"),
    @moonspoof.RestrictionLevel::HighlyRestrictive,
  )
  assert_eq(
    @moonspoof.get_restriction_level("中あα"),
    @moonspoof.RestrictionLevel::MinimallyRestrictive,
  )
  assert_eq(
    @moonspoof.get_restriction_level("aα"),
    @moonspoof.RestrictionLevel::MinimallyRestrictive,
  )
  assert_eq(
    @moonspoof.get_restriction_level("aع"),
    @moonspoof.RestrictionLevel::ModeratelyRestrictive,
  )
  assert_true(
    @moonspoof.analyze_identifier("a中あア").risk_level !=
    @moonspoof.SecurityRiskLevel::High,
  )
}

///|
test "batch groups preserve first occurrence order and duplicate multiplicity" {
  let groups = @moonspoof.find_confusable_groups([
    "paypal", "admin", "p\u0430ypal", "admin", "p\u0430ypal",
  ])
  assert_eq(groups.length(), 2)
  assert_eq(groups[0].skeleton, "paypal")
  assert_eq(groups[0].members.length(), 3)
  assert_eq(groups[1].skeleton, @moonspoof.skeleton("admin"))
}
