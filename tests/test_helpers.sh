#!/usr/bin/env bash
# test_helpers.sh — shared test utilities

TESTS_PASSED=0
TESTS_FAILED=0
TESTS_RUN=0

# Resolve the autonote CLI path
AUTONOTE_BIN="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/autonote"

# Create a fresh temp workspace. Caller must cd into the returned path.
setup_workspace() {
  mktemp -d
}

# Create a temp workspace with init already done. Caller must cd into the returned path.
setup_initialized_workspace() {
  local test_dir
  test_dir=$(mktemp -d)
  (cd "$test_dir" && "$AUTONOTE_BIN" init > /dev/null 2>&1)
  echo "$test_dir"
}

# Clean up a test workspace
teardown_workspace() {
  local test_dir="$1"
  if [[ -n "$test_dir" && -d "$test_dir" ]]; then
    rm -rf "$test_dir"
  fi
}

# Assert that the last command succeeded
assert_success() {
  local label="$1"
  local exit_code="$2"
  TESTS_RUN=$((TESTS_RUN + 1))
  if [[ "$exit_code" -eq 0 ]]; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (expected success, got exit code $exit_code)"
  fi
}

# Assert that the last command failed
assert_failure() {
  local label="$1"
  local exit_code="$2"
  TESTS_RUN=$((TESTS_RUN + 1))
  if [[ "$exit_code" -ne 0 ]]; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (expected failure, got success)"
  fi
}

# Assert that a file exists
assert_file_exists() {
  local label="$1"
  local filepath="$2"
  TESTS_RUN=$((TESTS_RUN + 1))
  if [[ -f "$filepath" ]]; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (file not found: $filepath)"
  fi
}

# Assert that a directory exists
assert_dir_exists() {
  local label="$1"
  local dirpath="$2"
  TESTS_RUN=$((TESTS_RUN + 1))
  if [[ -d "$dirpath" ]]; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (directory not found: $dirpath)"
  fi
}

# Assert that a file contains a string
assert_file_contains() {
  local label="$1"
  local filepath="$2"
  local expected="$3"
  TESTS_RUN=$((TESTS_RUN + 1))
  if grep -q "$expected" "$filepath" 2>/dev/null; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (\"$expected\" not found in $filepath)"
  fi
}

# Assert that output contains a string
assert_output_contains() {
  local label="$1"
  local output="$2"
  local expected="$3"
  TESTS_RUN=$((TESTS_RUN + 1))
  if echo "$output" | grep -q "$expected"; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (\"$expected\" not found in output)"
  fi
}

# Assert that output does NOT contain a string
assert_output_not_contains() {
  local label="$1"
  local output="$2"
  local unexpected="$3"
  TESTS_RUN=$((TESTS_RUN + 1))
  if echo "$output" | grep -q "$unexpected"; then
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (\"$unexpected\" unexpectedly found in output)"
  else
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  fi
}

# Assert that two files are identical
assert_files_identical() {
  local label="$1"
  local path1="$2"
  local path2="$3"
  TESTS_RUN=$((TESTS_RUN + 1))
  if diff -q "$path1" "$path2" > /dev/null 2>&1; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo "  PASS: $label"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo "  FAIL: $label (files differ: $path1 vs $path2)"
  fi
}

# Print test summary and exit with appropriate code
test_summary() {
  echo ""
  echo "  $TESTS_RUN tests, $TESTS_PASSED passed, $TESTS_FAILED failed"
  if [[ "$TESTS_FAILED" -gt 0 ]]; then
    return 1
  fi
  return 0
}
