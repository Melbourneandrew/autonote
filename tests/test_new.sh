#!/usr/bin/env bash
# test_new.sh — tests for autonote new

source "$(dirname "${BASH_SOURCE[0]}")/test_helpers.sh"

echo "test: new"

# --- Test: basic session creation ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" new my-session "My Session" 2>&1)
assert_success "new succeeds" $?
assert_dir_exists "creates session directory" "sessions/my-session"
assert_file_exists "creates session document" "sessions/my-session/my-session-session.md"
assert_output_contains "prints confirmation" "$output" "created session: my-session"
assert_file_contains "session doc has frontmatter" "sessions/my-session/my-session-session.md" "topic: My Session"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: session with parent and seed ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new parent-session "Parent" > /dev/null 2>&1
output=$("$AUTONOTE_BIN" new child-session "Child" --parent parent-session --seed "Context from parent" 2>&1)
assert_success "new with parent succeeds" $?
assert_file_contains "child doc has parent ref" "sessions/child-session/child-session-session.md" "parent: parent-session"
assert_file_contains "child doc has seed context" "sessions/child-session/child-session-session.md" "Context from parent"
assert_output_contains "shows parent in output" "$output" "parent: parent-session"

# Verify parent's children array was updated
python3 -c "
import json
with open('sessions.json') as f:
    data = json.load(f)
parent = [s for s in data['sessions'] if s['slug'] == 'parent-session'][0]
assert 'child-session' in parent['children'], 'child not in parent children'
" 2>&1
assert_success "parent children array updated" $?

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: duplicate session fails ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new dupe-test "Dupe Test" > /dev/null 2>&1
output=$("$AUTONOTE_BIN" new dupe-test "Dupe Test Again" 2>&1 || true)
assert_output_contains "duplicate shows error" "$output" "already exists"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: invalid slug fails ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" new "UPPER-CASE" "Bad Slug" 2>&1 || true)
assert_output_contains "uppercase slug rejected" "$output" "slug must be lowercase"

output=$("$AUTONOTE_BIN" new "-starts-with-dash" "Bad Slug" 2>&1 || true)
assert_output_contains "leading dash slug rejected" "$output" "slug must be lowercase"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: invalid parent fails ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" new child "Child" --parent nonexistent 2>&1 || true)
assert_output_contains "nonexistent parent rejected" "$output" "not found"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: missing args fails ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

output=$("$AUTONOTE_BIN" new 2>&1 || true)
assert_output_contains "no args shows usage" "$output" "usage:"

popd > /dev/null
teardown_workspace "$test_dir"

# --- Test: sessions.json structure ---
test_dir=$(setup_initialized_workspace)
pushd "$test_dir" > /dev/null

"$AUTONOTE_BIN" new test-json "Test JSON" > /dev/null 2>&1

python3 -c "
import json
with open('sessions.json') as f:
    data = json.load(f)
s = data['sessions'][0]
assert s['slug'] == 'test-json', f'slug: {s[\"slug\"]}'
assert s['title'] == 'Test JSON', f'title: {s[\"title\"]}'
assert s['status'] == 'active', f'status: {s[\"status\"]}'
assert s['createdAt'] is not None, 'missing createdAt'
assert s['completedAt'] is None, 'completedAt should be null'
assert s['parent'] is None, 'parent should be null'
assert s['children'] == [], 'children should be empty'
" 2>&1
assert_success "sessions.json has correct structure" $?

popd > /dev/null
teardown_workspace "$test_dir"

test_summary
