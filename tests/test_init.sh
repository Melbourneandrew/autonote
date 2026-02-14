#!/usr/bin/env bash
# test_init.sh — tests for autonote init

source "$(dirname "${BASH_SOURCE[0]}")/test_helpers.sh"

echo "test: init"

# --- Test: basic init creates expected files ---
test_dir=$(setup_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" init 2>&1)
assert_success "init succeeds" $?
assert_file_exists "creates AGENTS.md" "AGENTS.md"
assert_file_exists "creates sessions.json" "sessions.json"
assert_dir_exists "creates sessions/" "sessions"
assert_output_contains "prints confirmation" "$output" "initialized autonote workspace"
assert_file_contains "AGENTS.md has agent instructions" "AGENTS.md" "Autonote — Agent Instructions"
assert_file_contains "sessions.json has empty sessions array" "sessions.json" '"sessions"'

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: init fails if already initialized ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" init 2>&1 || true)
assert_output_contains "double init shows error" "$output" "already an autonote workspace"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: AGENTS.md matches the template ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

template_path="$(dirname "$AUTONOTE_BIN")/templates/AGENTS.md"
assert_files_identical "AGENTS.md matches template exactly" "AGENTS.md" "$template_path"

popd > /dev/null
teardown_workspace "$test_dir"

test_summary
