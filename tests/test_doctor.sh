#!/usr/bin/env bash
# test_doctor.sh — tests for autonote doctor

source "$(dirname "${BASH_SOURCE[0]}")/test_helpers.sh"

echo "test: doctor"

# --- Test: doctor outside workspace still runs installation checks ---
test_dir=$(setup_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" doctor 2>&1)
assert_success "doctor outside workspace succeeds" $?
assert_output_contains "checks python3" "$output" "python3"
assert_output_contains "checks template" "$output" "AGENTS.md template"
assert_output_contains "notes not a workspace" "$output" "not an autonote workspace"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: doctor in healthy workspace ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new test-session "Test Session" > /dev/null 2>&1

output=$("$AUTONOTE_BIN" doctor 2>&1)
assert_success "doctor in healthy workspace succeeds" $?
assert_output_contains "checks AGENTS.md" "$output" "AGENTS.md present"
assert_output_contains "checks sessions dir" "$output" "sessions/ directory present"
assert_output_contains "checks sessions.json" "$output" "sessions.json is valid"
assert_output_contains "checks session integrity" "$output" 'session "test-session" is intact'
assert_output_contains "reports 0 issues" "$output" "0 issues"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: doctor detects missing session directory ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new ghost-session "Ghost" > /dev/null 2>&1
rm -rf sessions/ghost-session

output=$("$AUTONOTE_BIN" doctor 2>&1 || true)
assert_output_contains "detects missing session dir" "$output" "has no directory"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: doctor detects missing session document ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new missing-doc "Missing Doc" > /dev/null 2>&1
rm sessions/missing-doc/missing-doc-session.md

output=$("$AUTONOTE_BIN" doctor 2>&1 || true)
assert_output_contains "detects missing session doc" "$output" "missing document"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: doctor detects orphaned directory ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

mkdir -p sessions/orphan-dir

output=$("$AUTONOTE_BIN" doctor 2>&1)
assert_output_contains "detects orphaned directory" "$output" "orphaned directory"
assert_output_contains "reports warning" "$output" "warnings"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: doctor detects invalid JSON ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

echo "not json at all" > sessions.json

output=$("$AUTONOTE_BIN" doctor 2>&1 || true)
assert_output_contains "detects invalid JSON" "$output" "not valid JSON"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: doctor detects missing AGENTS.md ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

rm AGENTS.md

output=$("$AUTONOTE_BIN" doctor 2>&1 || true)
assert_output_contains "detects missing AGENTS.md" "$output" "AGENTS.md missing"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: doctor with parent/child integrity ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new parent-sess "Parent" > /dev/null 2>&1
"$AUTONOTE_BIN" new child-sess "Child" --parent parent-sess > /dev/null 2>&1

output=$("$AUTONOTE_BIN" doctor 2>&1)
assert_success "doctor with parent/child passes" $?
assert_output_contains "parent session intact" "$output" 'session "parent-sess" is intact'
assert_output_contains "child session intact" "$output" 'session "child-sess" is intact'

popd > /dev/null
teardown_workspace "$test_dir"

test_summary
