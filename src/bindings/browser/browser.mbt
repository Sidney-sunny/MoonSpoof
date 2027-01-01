// Integer-only ABI for the browser's linear-memory Wasm engine.

///|
let first_input : StringBuilder = StringBuilder()

///|
let second_input : StringBuilder = StringBuilder()

///|
let output : Ref[String] = Ref("")

///|
#export_name("reset")
pub fn reset() -> Unit {
  first_input.reset()
  second_input.reset()
  output.val = ""
}

///|
#export_name("append_codepoint")
pub fn append_codepoint(second : Bool, cp : Int32) -> Bool {
  guard cp.to_char() is Some(ch) else { return false }
  let builder = if second { second_input } else { first_input }
  builder.write_char(ch)
  true
}

///|
#export_name("compare")
pub fn compare() -> Int32 {
  output.val = @web.spoof_compare(
    first_input.to_string(),
    second_input.to_string(),
  )
  output.val.length()
}

///|
#export_name("analyze")
pub fn analyze() -> Int32 {
  output.val = @web.spoof_analyze(first_input.to_string())
  output.val.length()
}

///|
#export_name("validate_profile")
pub fn validate_profile(permissive : Bool) -> Int32 {
  output.val = @web.spoof_validate_profile(first_input.to_string(), permissive)
  output.val.length()
}

///|
#export_name("batch_scan")
pub fn batch_scan(ignore_case : Bool) -> Int32 {
  output.val = @web.spoof_batch_scan_with_options(
    first_input.to_string(),
    ignore_case,
  )
  output.val.length()
}

///|
#export_name("output_code_unit")
pub fn output_code_unit(index : Int32) -> Int32 {
  output.val[index].to_int()
}
