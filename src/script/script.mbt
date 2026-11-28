// Package script: Unicode Script & Script_Extensions classification and analysis

///|
#derive(Eq, Debug)
pub(all) enum Script {
  Common
  Inherited
  Latin
  Cyrillic
  Greek
  Arabic
  Hebrew
  Han
  Hiragana
  Katakana
  Hangul
  Unknown
}

///|
pub impl Show for Script with fn output(self, logger) {
  match self {
    Common => logger.write_string("Common")
    Inherited => logger.write_string("Inherited")
    Latin => logger.write_string("Latin")
    Cyrillic => logger.write_string("Cyrillic")
    Greek => logger.write_string("Greek")
    Arabic => logger.write_string("Arabic")
    Hebrew => logger.write_string("Hebrew")
    Han => logger.write_string("Han")
    Hiragana => logger.write_string("Hiragana")
    Katakana => logger.write_string("Katakana")
    Hangul => logger.write_string("Hangul")
    Unknown => logger.write_string("Unknown")
  }
}

///|
#derive(Eq, Debug)
pub(all) enum RestrictionLevel {
  AsciiOnly
  SingleScript
  HighlyRestrictive
  ModeratelyRestrictive
  MinimallyRestrictive
  Unrestricted
}

///|
pub impl Show for RestrictionLevel with fn output(self, logger) {
  match self {
    AsciiOnly => logger.write_string("AsciiOnly")
    SingleScript => logger.write_string("SingleScript")
    HighlyRestrictive => logger.write_string("HighlyRestrictive")
    ModeratelyRestrictive => logger.write_string("ModeratelyRestrictive")
    MinimallyRestrictive => logger.write_string("MinimallyRestrictive")
    Unrestricted => logger.write_string("Unrestricted")
  }
}

///|
#derive(Debug)
pub(all) struct ScriptAnalysis {
  primary_script : Script
  scripts : Array[Script]
  is_mixed : Bool
  level : RestrictionLevel
}

///|
pub fn get_script(cp : Int32) -> Script {
  binary_search_script(cp)
}

///|
pub fn contains_script(arr : Array[Script], s : Script) -> Bool {
  for item in arr {
    if item == s {
      return true
    }
  }
  false
}

///|
pub fn has_mixed_triad_scripts(scripts : Array[Script]) -> Bool {
  let has_lat = contains_script(scripts, Latin)
  let has_cyr = contains_script(scripts, Cyrillic)
  let has_grk = contains_script(scripts, Greek)
  (has_lat && has_cyr) || (has_lat && has_grk) || (has_cyr && has_grk)
}

///|
pub fn is_recommended_script(s : Script) -> Bool {
  match s {
    Latin
    | Cyrillic
    | Greek
    | Arabic
    | Hebrew
    | Han
    | Hiragana
    | Katakana
    | Hangul => true
    Common | Inherited | Unknown => false
  }
}

///|
pub fn analyze_scripts(input : String) -> ScriptAnalysis {
  let found : Array[Script] = []
  let mut primary = Script::Common

  for ch in input {
    let s = get_script(ch.to_int())
    if s != Common && s != Inherited && s != Unknown {
      if !contains_script(found, s) {
        found.push(s)
      }
      if primary == Common {
        primary = s
      }
    }
  }
  let is_mixed = is_mixed_script_resolved(input)
  let level = classify_restriction(input, is_mixed)
  { primary_script: primary, scripts: found, is_mixed, level, }
}

///|
/// UTS #39 revision 30 section 5.2, using the literal Allowed profile.
fn classify_restriction(input : String, is_mixed : Bool) -> RestrictionLevel {
  let mut ascii = true
  for ch in input {
    let cp = ch.to_int()
    if !@unicode.identifier_status_allowed(cp) {
      return Unrestricted
    }
    ascii = ascii && cp <= 0x7F
  }
  if ascii {
    return AsciiOnly
  }
  if !is_mixed {
    return SingleScript
  }
  // Dropping sets that contain Latin leaves the candidates for the other
  // script in a covering pair. Their intersection determines both levels.
  if intersect_augmented_scripts(input, ignore_latin=true) is Scripts(scripts) {
    if scripts.contains("Jpan") ||
      scripts.contains("Hanb") ||
      scripts.contains("Kore") {
      return HighlyRestrictive
    }
    if scripts.any(is_moderate_partner) {
      return ModeratelyRestrictive
    }
  }
  MinimallyRestrictive
}

///|
/// UAX #31 revision 41, Table 5, excluding neutral scripts and Latin,
/// Cyrillic, and Greek.
fn is_moderate_partner(script : String) -> Bool {
  script
  is ("Arabic"
  | "Armenian"
  | "Bengali"
  | "Bopomofo"
  | "Devanagari"
  | "Ethiopic"
  | "Georgian"
  | "Gujarati"
  | "Gurmukhi"
  | "Hangul"
  | "Han"
  | "Hebrew"
  | "Hiragana"
  | "Katakana"
  | "Kannada"
  | "Khmer"
  | "Lao"
  | "Malayalam"
  | "Myanmar"
  | "Oriya"
  | "Sinhala"
  | "Tamil"
  | "Telugu"
  | "Thaana"
  | "Thai"
  | "Tibetan")
}

///|
pub fn is_single_script(input : String) -> Bool {
  !is_mixed_script_resolved(input)
}

///|
pub fn is_mixed_script(input : String) -> Bool {
  is_mixed_script_resolved(input)
}

///|
pub fn get_restriction_level(input : String) -> RestrictionLevel {
  classify_restriction(input, is_mixed_script_resolved(input))
}
