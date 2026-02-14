#!/usr/bin/env bash
# common.sh — shared helpers for autonote commands

AUTONOTE_VERSION="0.1.0"

die() {
  echo "error: $1" >&2
  exit 1
}

require_workspace() {
  if [[ ! -f "sessions.json" ]]; then
    die "not an autonote workspace (no sessions.json found). Run 'autonote init' first."
  fi
}

now_iso() {
  date -u +"%Y-%m-%dT%H:%M:%SZ"
}

# Check if the first argument is a help flag. Use at the top of each command:
#   check_help_flag "$@" && { show_cmd_help; return 0; }
check_help_flag() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]
}

# Resolve the root directory of the autonote installation.
# This is where src/, templates/, etc. live.
resolve_autonote_home() {
  local source="${BASH_SOURCE[1]:-$0}"
  local dir
  dir="$(cd "$(dirname "$source")" && pwd)"

  # If called from src/, go up one level
  if [[ "$(basename "$dir")" == "src" ]]; then
    dir="$(dirname "$dir")"
  fi

  echo "$dir"
}

AUTONOTE_HOME="$(resolve_autonote_home)"
