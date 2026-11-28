///|
test "complete script data drives restriction levels beyond compatibility categories" {
  assert_eq(@moonspoof.get_unicode_script(0x905), "Devanagari")
  assert_eq(@moonspoof.get_unicode_script(0x1E900), "Adlam")
  assert_eq(@moonspoof.get_script_extensions(0x30FC), ["Hiragana", "Katakana"])
  assert_eq(
    @moonspoof.analyze_scripts("अ").level,
    @moonspoof.RestrictionLevel::SingleScript,
  )
  assert_eq(
    @moonspoof.resolve_script_set("अ"),
    @moonspoof.ScriptSet::Scripts(["Devanagari"]),
  )
}

///|
test "resolved sets augment Japanese Korean and Han with Bopomofo" {
  for
    (name, scripts) in [
      ("ねガ", ["Jpan"]),
      ("中文あア", ["Jpan"]),
      ("中文가", ["Kore"]),
      ("中文ㄅ", ["Hanb"]),
      ("〆切", ["Han", "Hanb", "Jpan", "Kore"]),
    ] {
    assert_eq(
      @moonspoof.resolve_script_set(name),
      @moonspoof.ScriptSet::Scripts(scripts),
    )
    assert_false(@moonspoof.is_mixed_script_resolved(name))
  }
}

///|
test "shared characters constrain script contexts instead of being discarded" {
  assert_eq(
    @moonspoof.resolve_script_set("あー"),
    @moonspoof.ScriptSet::Scripts(["Hiragana", "Jpan"]),
  )
  assert_true(@moonspoof.is_mixed_script_resolved("aー"))
  assert_true(@moonspoof.is_mixed_script("aー"))
  assert_true(@moonspoof.is_mixed_script_resolved("a\u0430"))
  assert_true(@moonspoof.is_mixed_script_resolved("a中"))
  assert_false(@moonspoof.is_mixed_script_resolved("अ१"))
}

///|
test "restriction detection applies the profile before all six levels" {
  for
    (input, level) in [
      ("alpha_2", @moonspoof.RestrictionLevel::AsciiOnly),
      ("alpha beta", Unrestricted),
      ("a\u0378", Unrestricted),
      ("𝖢", Unrestricted),
      ("a\u200D", Unrestricted),
      ("é", SingleScript),
      ("ねガ", SingleScript),
      ("中文ㄅ", SingleScript),
      ("a中文ㄅ", HighlyRestrictive),
      ("aー", HighlyRestrictive),
      ("aअ", ModeratelyRestrictive),
      ("aก", ModeratelyRestrictive),
      ("a·ก", ModeratelyRestrictive),
      ("अก", MinimallyRestrictive),
      ("a\u0430", MinimallyRestrictive),
      ("aα", MinimallyRestrictive),
      ("aαअ", MinimallyRestrictive),
    ] {
    assert_eq(@moonspoof.get_restriction_level(input), level)
    assert_eq(@moonspoof.analyze_identifier(input).script_analysis.level, level)
  }
}

///|
test "mixed-script policy shares the same Script_Extensions rules" {
  assert_true(@moonspoof.is_single_script("alpha"))
  assert_true(@moonspoof.is_single_script("ねガ"))
  assert_true(@moonspoof.validate_identifier("ねガ") is Ok(_))
  assert_true(@moonspoof.validate_identifier("aー") is Err(_))
  assert_true(@moonspoof.validate_identifier("aअ") is Err(_))
}

///|
test "cross-script glyph evidence covers scripts outside the compatibility enum" {
  let report = @moonspoof.analyze_identifier("aօ")
  assert_eq(
    report.script_analysis.level,
    @moonspoof.RestrictionLevel::ModeratelyRestrictive,
  )
  assert_true(
    report.rules_triggered.contains("RULE_CROSS_SCRIPT_CONFUSABLE_GLYPH"),
  )
  assert_eq(report.risk_level, @moonspoof.SecurityRiskLevel::High)
}

///|
test "ALL empty and Unknown sets have distinct semantics" {
  assert_eq(@moonspoof.resolve_script_set(""), @moonspoof.ScriptSet::All)
  assert_eq(@moonspoof.resolve_script_set("123_"), @moonspoof.ScriptSet::All)
  assert_eq(
    @moonspoof.resolve_script_set("\u0378"),
    @moonspoof.ScriptSet::Scripts(["Unknown"]),
  )
  assert_eq(
    @moonspoof.resolve_script_set("a\u0378"),
    @moonspoof.ScriptSet::Scripts([]),
  )
  assert_eq(
    @moonspoof.resolve_script_set("a1_"),
    @moonspoof.ScriptSet::Scripts(["Latin"]),
  )
}

///|
test "combining marks respect their Script_Extensions rather than only Inherited" {
  assert_eq(
    @moonspoof.resolve_script_set("a\u0301"),
    @moonspoof.ScriptSet::Scripts(["Latin"]),
  )
  assert_false(@moonspoof.is_mixed_script_resolved("a\u0301"))
  assert_eq(
    @moonspoof.resolve_script_set("ไทย"),
    @moonspoof.ScriptSet::Scripts(["Thai"]),
  )
}
