// Browser ABI: typed JSON serialization around the public MoonBit facade.

///|
fn split_input_lines(input : String) -> Array[String] {
  let names : Array[String] = []
  let mut buf = StringBuilder()
  for ch in input {
    if ch == '\n' || ch == '\r' || ch == ',' {
      let name = buf.to_string().trim().to_owned()
      if name.length() > 0 {
        names.push(name)
      }
      buf = StringBuilder()
    } else {
      buf.write_char(ch)
    }
  }
  let last = buf.to_string().trim().to_owned()
  if last.length() > 0 {
    names.push(last)
  }
  names
}

///|
#export_name("spoof_compare")
pub fn spoof_compare(a : String, b : String) -> String {
  let rep_a = @moonspoof.analyze_identifier(a)
  let rep_b = @moonspoof.analyze_identifier(b)
  object_json({
    "are_confusable": @json.to_json(rep_a.skeleton == rep_b.skeleton),
    "are_confusable_ignore_case": @json.to_json(
      @moonspoof.are_confusable_ignore_case(a, b),
    ),
    "a": report_json(rep_a),
    "b": report_json(rep_b),
  }).stringify()
}

///|
#export_name("spoof_analyze")
pub fn spoof_analyze(input : String) -> String {
  report_json(@moonspoof.analyze_identifier(input), detailed=true).stringify()
}

///|
#export_name("spoof_batch_scan")
pub fn spoof_batch_scan(raw_input : String) -> String {
  spoof_batch_scan_with_options(raw_input, false)
}

///|
#export_name("spoof_batch_scan_with_options")
pub fn spoof_batch_scan_with_options(
  raw_input : String,
  ignore_case : Bool,
) -> String {
  let names = split_input_lines(raw_input)
  let groups = if ignore_case {
    @moonspoof.find_confusable_groups_ignore_case(names)
  } else {
    @moonspoof.find_confusable_groups(names)
  }
  object_json({
    "total_names": @json.to_json(names.length()),
    "group_count": @json.to_json(groups.length()),
    "ignore_case": @json.to_json(ignore_case),
    "groups": @json.to_json(
      groups.map(fn(group) {
        object_json({
          "skeleton": @json.to_json(group.skeleton),
          "count": @json.to_json(group.members.length()),
          "members": @json.to_json(group.members),
        })
      }),
    ),
  }).stringify()
}

///|
#export_name("spoof_validate_profile")
pub fn spoof_validate_profile(input : String, is_permissive : Bool) -> String {
  let profile = if is_permissive {
    @moonspoof.IdentifierProfile::permissive()
  } else {
    @moonspoof.IdentifierProfile::default()
  }
  let error = match @moonspoof.validate_identifier(input, profile~) {
    Ok(_) => ""
    Err(message) => message
  }
  object_json({
    "valid": @json.to_json(error == ""),
    "error": @json.to_json(error),
  }).stringify()
}

///|
#export_name("spoof_skeleton")
pub fn spoof_skeleton(input : String) -> String {
  @moonspoof.skeleton(input)
}

///|
#export_name("spoof_skeleton_case_folded")
pub fn spoof_skeleton_case_folded(input : String) -> String {
  @moonspoof.skeleton_case_folded(input)
}

///|
#export_name("spoof_get_restriction_info")
pub fn spoof_get_restriction_info(input : String) -> String {
  let sa = @moonspoof.analyze_scripts(input)
  let scripts = full_script_names(input)
  object_json({
    "restriction_level": @json.to_json(Show::to_string(sa.level)),
    "primary_script": @json.to_json(scripts.get(0).unwrap_or("Common")),
    "is_mixed": @json.to_json(sa.is_mixed),
    "is_single_script": @json.to_json(!sa.is_mixed),
    "scripts": @json.to_json(scripts),
  }).stringify()
}

///|
fn full_script_names(input : String) -> Array[String] {
  let scripts : Array[String] = []
  for ch in input {
    let name = @moonspoof.get_unicode_script(ch.to_int())
    if name != "Common" &&
      name != "Inherited" &&
      name != "Unknown" &&
      !scripts.contains(name) {
      scripts.push(name)
    }
  }
  scripts
}

///|
#export_name("spoof_normalize_nfd")
pub fn spoof_normalize_nfd(input : String) -> String {
  @unicode.normalize_nfd(input)
}

///|
#export_name("spoof_unicode_script")
pub fn spoof_unicode_script(cp : Int32) -> String {
  @moonspoof.get_unicode_script(cp)
}

///|
#export_name("spoof_script_extensions")
pub fn spoof_script_extensions(cp : Int32) -> String {
  @json.to_json(@moonspoof.get_script_extensions(cp)).stringify()
}

///|
#export_name("spoof_identifier_status_allowed")
pub fn spoof_identifier_status_allowed(cp : Int32) -> Bool {
  @moonspoof.get_identifier_status(cp) == @moonspoof.IdentifierStatus::Allowed
}

///|
#export_name("spoof_decimal_zero")
pub fn spoof_decimal_zero(cp : Int32) -> Int32 {
  match @moonspoof.get_decimal_zero(cp) {
    Some(zero) => zero
    None => -1
  }
}

///|
#export_name("spoof_decimal_systems")
pub fn spoof_decimal_systems(input : String) -> String {
  @json.to_json(@moonspoof.get_decimal_systems(input)).stringify()
}

///|
#export_name("spoof_has_mixed_numbers")
pub fn spoof_has_mixed_numbers(input : String) -> Bool {
  @moonspoof.has_mixed_numbers(input)
}
