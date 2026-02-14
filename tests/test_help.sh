#!/usr/bin/env bash
# test_help.sh — tests for help and version flags

source "$(dirname "${BASH_SOURCE[0]}")/test_helpers.sh"

echo "test: help"

# --- Test: no args shows help ---
output=$("$AUTONOTE_BIN" 2>&1)
assert_success "no args shows help" $?
assert_output_contains "help includes usage" "$output" "Usage:"
assert_output_contains "help includes commands" "$output" "Commands:"

# --- Test: --help flag ---
output=$("$AUTONOTE_BIN" --help 2>&1)
assert_success "--help succeeds" $?
assert_output_contains "--help shows usage" "$output" "Usage:"

# --- Test: -h flag ---
output=$("$AUTONOTE_BIN" -h 2>&1)
assert_success "-h succeeds" $?
assert_output_contains "-h shows usage" "$output" "Usage:"

# --- Test: help command ---
output=$("$AUTONOTE_BIN" help 2>&1)
assert_success "help command succeeds" $?
assert_output_contains "help command shows usage" "$output" "Usage:"

# --- Test: --version flag ---
output=$("$AUTONOTE_BIN" --version 2>&1)
assert_success "--version succeeds" $?
assert_output_contains "--version shows version" "$output" "autonote"

# --- Test: -v flag ---
output=$("$AUTONOTE_BIN" -v 2>&1)
assert_success "-v succeeds" $?
assert_output_contains "-v shows version" "$output" "autonote"

# --- Test: version command ---
output=$("$AUTONOTE_BIN" version 2>&1)
assert_success "version command succeeds" $?
assert_output_contains "version command shows version" "$output" "autonote"

# --- Test: subcommand --help and -h flags ---
for cmd in init new list complete doctor; do
  for flag in --help -h; do
    output=$("$AUTONOTE_BIN" "$cmd" $flag 2>&1)
    assert_success "$cmd $flag succeeds" $?
    assert_output_contains "$cmd $flag shows usage" "$output" "Usage:"
  done
done

# --- Test: unknown command shows error ---
output=$("$AUTONOTE_BIN" nonexistent 2>&1 || true)
assert_output_contains "unknown command shows error" "$output" "unknown command"
assert_output_contains "unknown command suggests help" "$output" "help"

test_summary
