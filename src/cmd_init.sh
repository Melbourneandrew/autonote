#!/usr/bin/env bash
# cmd_init.sh — initialize an autonote workspace in the current directory

cmd_init_help() {
  cat << 'EOF'
autonote init — initialize an autonote workspace

Usage:
  autonote init

Creates the following in the current directory:
  AGENTS.md        Agent instructions for any AI agent
  sessions.json    Session registry
  sessions/        Directory for session data

The current directory must not already be an autonote workspace.
EOF
}

cmd_init() {
  check_help_flag "$@" && { cmd_init_help; return 0; }

  if [[ -f "sessions.json" ]]; then
    die "already an autonote workspace (sessions.json exists)"
  fi

  local template_path="$AUTONOTE_HOME/templates/AGENTS.md"
  if [[ ! -f "$template_path" ]]; then
    die "AGENTS.md template not found at $template_path"
  fi

  cp "$template_path" AGENTS.md

  python3 -c "
import json
with open('sessions.json', 'w') as f:
    json.dump({'sessions': []}, f, indent=2)
    f.write('\n')
"

  mkdir -p sessions

  echo "initialized autonote workspace"
  echo "  AGENTS.md      — agent instructions"
  echo "  sessions.json  — session registry"
  echo "  sessions/      — session directories"
}
