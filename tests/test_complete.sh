#!/usr/bin/env bash
# test_complete.sh — tests for autonote complete

source "$(dirname "${BASH_SOURCE[0]}")/test_helpers.sh"

echo "test: complete"

# --- Test: basic completion ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new my-session "My Session" > /dev/null 2>&1

output=$("$AUTONOTE_BIN" complete my-session 2>&1)
assert_success "complete succeeds" $?
assert_output_contains "prints confirmation" "$output" "completed session: my-session"

python3 -c "
import json
with open('sessions.json') as f:
    data = json.load(f)
s = data['sessions'][0]
assert s['status'] == 'completed', f'status: {s[\"status\"]}'
assert s['completedAt'] is not None, 'missing completedAt'
" 2>&1
assert_success "sessions.json updated correctly" $?

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: completing already completed session fails ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new my-session "My Session" > /dev/null 2>&1
"$AUTONOTE_BIN" complete my-session > /dev/null 2>&1

output=$("$AUTONOTE_BIN" complete my-session 2>&1 || true)
assert_output_contains "double complete shows error" "$output" "already completed"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: completing nonexistent session fails ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" complete nonexistent 2>&1 || true)
assert_output_contains "nonexistent session shows error" "$output" "not found"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: complete without args fails ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" complete 2>&1 || true)
assert_output_contains "no args shows usage" "$output" "usage:"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: completing one session doesn't affect others ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new session-a "Session A" > /dev/null 2>&1
"$AUTONOTE_BIN" new session-b "Session B" > /dev/null 2>&1
"$AUTONOTE_BIN" complete session-a > /dev/null 2>&1

python3 -c "
import json
with open('sessions.json') as f:
    data = json.load(f)
a = [s for s in data['sessions'] if s['slug'] == 'session-a'][0]
b = [s for s in data['sessions'] if s['slug'] == 'session-b'][0]
assert a['status'] == 'completed', 'session-a should be completed'
assert b['status'] == 'active', 'session-b should still be active'
" 2>&1
assert_success "completing one doesn't affect others" $?

popd > /dev/null
teardown_workspace "$test_dir"

test_summary
