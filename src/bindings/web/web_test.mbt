// Web FFI Bindings Unit Tests

///|
test "web bindings: spoof_compare JSON output" {
  let res = @web.spoof_compare("paypal", "p\u0430ypal")
  assert_true(res.contains("\"are_confusable\":true"))
  assert_true(res.contains("\"are_confusable_ignore_case\":true"))
  assert_true(res.contains("\"skeleton\":\"paypal\""))
}

///|
test "web bindings: spoof_analyze JSON output" {
  let res = @web.spoof_analyze("p\u0430ypal")
  assert_true(res.contains("\"original\":\"p\u0430ypal\""))
  assert_true(res.contains("\"risk_level\":\"High\""))
  assert_true(res.contains("\"chars\":["))
}

///|
test "web bindings: spoof_batch_scan JSON output" {
  let raw = "admin, adm\u0456n\nalice"
  let res = @web.spoof_batch_scan(raw)
  assert_true(res.contains("\"total_names\":3"))
  assert_true(res.contains("\"group_count\":1"))

  let mixed_case_raw = "PAYPAL, p\u0430ypal, Paypal"
  let sensitive = @web.spoof_batch_scan_with_options(mixed_case_raw, false)
  assert_true(sensitive.contains("\"group_count\":0"))

  let insensitive = @web.spoof_batch_scan_with_options(mixed_case_raw, true)
  assert_true(insensitive.contains("\"group_count\":1"))
  assert_true(insensitive.contains("\"ignore_case\":true"))
}

///|
test "web bindings: spoof_validate_profile JSON output" {
  let strict_rej = @web.spoof_validate_profile("p\u0430ypal", false)
  assert_true(strict_rej.contains("\"valid\":false"))

  let perm_ok = @web.spoof_validate_profile("p\u0430ypal", true)
  assert_true(perm_ok.contains("\"valid\":true"))
}

///|
test "web bindings: direct skeleton and restriction info" {
  let sk = @web.spoof_skeleton("p\u0430ypal")
  assert_eq(sk, "paypal")

  let sk_cf = @web.spoof_skeleton_case_folded("PAYPAL")
  assert_eq(sk_cf, "paypal")

  let info = @web.spoof_get_restriction_info("p\u0430ypal")
  assert_true(info.contains("\"is_mixed\":true"))
  assert_true(info.contains("\"restriction_level\":\"MinimallyRestrictive\""))
}
