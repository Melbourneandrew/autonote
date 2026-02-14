#!/usr/bin/env bash
# test_list.sh — tests for autonote list

source "$(dirname "${BASH_SOURCE[0]}")/test_helpers.sh"

echo "test: list"

# --- Test: empty workspace ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" list 2>&1)
assert_success "list on empty workspace succeeds" $?
assert_output_contains "shows no sessions" "$output" "no sessions"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: list shows sessions ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new session-a "Session A" > /dev/null 2>&1
"$AUTONOTE_BIN" new session-b "Session B" > /dev/null 2>&1

output=$("$AUTONOTE_BIN" list 2>&1)
assert_success "list succeeds" $?
assert_output_contains "shows session-a" "$output" "session-a"
assert_output_contains "shows session-b" "$output" "session-b"
assert_output_contains "shows active status" "$output" "active"
assert_output_contains "shows active icon" "$output" "●"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: list with status filter ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new active-one "Active One" > /dev/null 2>&1
"$AUTONOTE_BIN" new completed-one "Completed One" > /dev/null 2>&1
"$AUTONOTE_BIN" complete completed-one > /dev/null 2>&1

output=$("$AUTONOTE_BIN" list --status active 2>&1)
assert_output_contains "active filter shows active session" "$output" "active-one"
assert_output_not_contains "active filter excludes completed sessions" "$output" "completed-one"

output=$("$AUTONOTE_BIN" list --status completed 2>&1)
assert_output_contains "completed filter shows completed session" "$output" "completed-one"
assert_output_contains "completed shows completed icon" "$output" "○"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: list shows parent/child relationships ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new parent "Parent" > /dev/null 2>&1
"$AUTONOTE_BIN" new child "Child" --parent parent > /dev/null 2>&1

output=$("$AUTONOTE_BIN" list 2>&1)
assert_output_contains "shows child count" "$output" "child(ren)"
assert_output_contains "shows parent reference" "$output" "(from: parent)"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: list without workspace fails ---
test_dir=$(setup_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" list 2>&1 || true)
assert_output_contains "no workspace shows error" "$output" "not an autonote workspace"

popd > /dev/null
teardown_workspace "$test_dir"

test_summary
