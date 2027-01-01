// MoonSpoof Benchmark Harness Unit Tests

///|
test "benchmarks: single and case-folded comparison execution" {
  @benchmarks.benchmark_single_comparison()
  @benchmarks.benchmark_case_folded_comparison()
}

///|
test "benchmarks: diagnostic audit and profile validation execution" {
  @benchmarks.benchmark_diagnostic_audit()
  @benchmarks.benchmark_profile_validation()
  @benchmarks.benchmark_mixed_script_analysis()
}

///|
test "benchmarks: batch dataset generation and collision verification" {
  let count_1k = @benchmarks.benchmark_batch_1000()
  assert_true(count_1k > 0)
}
