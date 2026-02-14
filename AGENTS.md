# Autonote — Development Guide

You are working on the Autonote codebase. This file describes the project structure, conventions, and how to make changes.

**Important:** This is NOT the template that gets deployed to workspaces. That lives at `templates/AGENTS.md`. Do not confuse the two.

---

## Project Overview

Autonote is a CLI tool + agent protocol for structured note-taking. Users run `autonote init` in any directory to create a workspace, then collaborate with an AI agent through sessions that produce papers.

The project has three layers:
1. **CLI** (`autonote` + `src/`) — bash scripts that manage workspaces and sessions
2. **Template** (`templates/AGENTS.md`) — the agent instructions deployed into workspaces
3. **Tests** (`tests/`) — bash test suite validating all CLI commands

## Directory Structure

```
autonote              # Entry point — thin router, sources src/ scripts
README.md             # User-facing documentation
AGENTS.md             # This file — development guide for agents
src/
  common.sh           # Shared helpers: die, require_workspace, now_iso, check_help_flag
  cmd_help.sh         # autonote help / --help / -h
  cmd_version.sh      # autonote version / --version / -v
  cmd_init.sh         # autonote init — creates workspace (AGENTS.md, sessions.json, sessions/)
  cmd_new.sh          # autonote new — creates session directory + document, updates registry
  cmd_list.sh         # autonote list — displays sessions with status/parent/child info
  cmd_complete.sh     # autonote complete — marks session done with timestamp
  cmd_doctor.sh       # autonote doctor — installation and workspace health checks
templates/
  AGENTS.md           # The agent instructions template deployed by `autonote init`
tests/
  run.sh              # Test runner — aggregates suites, detects leaked files
  test_helpers.sh     # Assert functions, workspace setup/teardown utilities
  test_help.sh        # Tests for help/version flags (global + per-command)
  test_init.sh        # Tests for init command
  test_new.sh         # Tests for new command
  test_list.sh        # Tests for list command
  test_complete.sh    # Tests for complete command
  test_doctor.sh      # Tests for doctor command
```

## Conventions

### Adding a New Command

1. Create `src/cmd_<name>.sh` with:
   - A `cmd_<name>_help()` function that prints usage to stdout
   - A `cmd_<name>()` function that starts with `check_help_flag "$@" && { cmd_<name>_help; return 0; }`
   - Use `require_workspace` at the top if the command needs `sessions.json`
   - Use `die "message"` for errors
2. Source it in the main `autonote` script
3. Add a `case` entry in the router's `case "$command"` block
4. Add it to the help text in `cmd_help.sh`
5. Create `tests/test_<name>.sh` following the pattern of existing test files
6. Add `--help`/`-h` tests to `tests/test_help.sh` (the subcommand loop)

### Writing Tests

- Source `test_helpers.sh` at the top of every test file
- Use `setup_workspace` (bare temp dir) or `setup_initialized_workspace` (with init done)
- Always `pushd "$test_dir"` before running commands and `popd` after
- Always `teardown_workspace "$test_dir"` at the end of each test case
- **Never run commands in the project directory** — the test runner detects leaked files
- Available assertions: `assert_success`, `assert_failure`, `assert_file_exists`, `assert_dir_exists`, `assert_file_contains`, `assert_output_contains`, `assert_output_not_contains`, `assert_files_identical`
- End every test file with `test_summary`

### JSON Operations

All JSON read/write is done through inline `python3 -c "..."` blocks. This is intentional — python3 is universally available and avoids a `jq` dependency. When writing python blocks:
- Pass arguments via `sys.argv`, not string interpolation
- Always write JSON with `indent=2` and a trailing newline
- Read from `sessions.json` with `json.load`, write back with `json.dump`

### The Template

`templates/AGENTS.md` is the most important file in the project. It defines the entire Autonote protocol — notation, threads, session lifecycle, paper production, agent behavior. Changes here affect every workspace created after the change.

When editing the template:
- Keep it self-contained — the agent reading it has no other context
- Keep the notation section precise — it's a protocol definition
- Keep the behavioral guidelines actionable — "do X" not "consider X"

## Running Tests

```bash
bash tests/run.sh
```

The runner:
- Executes all `tests/test_*.sh` files
- Aggregates pass/fail counts across suites
- Snapshots the project directory before and after to detect leaked files
- Exits non-zero if any test fails or any files leak

## Dependencies

- `bash` (4.0+)
- `python3` (for JSON operations)
- Standard Unix tools (`mktemp`, `date`, `mkdir`, `cp`, `diff`)
