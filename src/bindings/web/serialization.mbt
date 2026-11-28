// One typed serializer for both comparison and detailed diagnostics.

///|
fn report_json(
  rep : @moonspoof.DiagnosticReport,
  detailed~ : Bool = false,
) -> Json {
  let fields : Map[String, Json] = {
    "original": @json.to_json(rep.original),
    "skeleton": @json.to_json(rep.skeleton),
    "skeleton_case_folded": @json.to_json(
      @moonspoof.skeleton_case_folded(rep.original),
    ),
    "risk_level": @json.to_json(Show::to_string(rep.risk_level)),
    "primary_script": @json.to_json(
      full_script_names(rep.original).get(0).unwrap_or("Common"),
    ),
    "is_mixed": @json.to_json(rep.script_analysis.is_mixed),
    "restriction_level": @json.to_json(
      Show::to_string(rep.script_analysis.level),
    ),
    "rules_triggered": @json.to_json(rep.rules_triggered),
  }
  if detailed {
    let chars = rep.char_diagnostics.map(fn(diag) {
      object_json({
        "char": @json.to_json(diag.char.to_string()),
        "codepoint": @json.to_json(diag.codepoint),
        "hex": @json.to_json(diag.codepoint_hex),
        "script": @json.to_json(@moonspoof.get_unicode_script(diag.codepoint)),
        "is_invisible": @json.to_json(diag.is_invisible),
        "is_bidi": @json.to_json(diag.is_bidi),
        "is_confusable": @json.to_json(diag.is_confusable),
        "confusable_target": @json.to_json(diag.confusable_target),
      })
    })
    fields.set("chars", @json.to_json(chars))
  }
  object_json(fields)
}
