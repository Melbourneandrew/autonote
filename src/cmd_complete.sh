#!/usr/bin/env bash
# cmd_complete.sh — mark an autonote session as completed

cmd_complete_help() {
  cat << 'EOF'
autonote complete — mark a session as completed

Usage:
  autonote complete <slug>

Arguments:
  slug                  The session slug to mark as completed

Options:
  --help, -h            Show this help

Updates the session status to 'completed' and records a completion
timestamp in sessions.json.
EOF
}

cmd_complete() {
  check_help_flag "$@" && { cmd_complete_help; return 0; }

  require_workspace

  if [[ $# -lt 1 ]]; then
    die "usage: autonote complete <slug>\nRun 'autonote complete --help' for details."
  fi

  local slug="$1"
  local completed_at
  completed_at=$(now_iso)

  python3 -c "
import json, sys

slug = sys.argv[1]
completed_at = sys.argv[2]

with open('sessions.json') as f:
    data = json.load(f)

found = False
for session in data['sessions']:
    if session['slug'] == slug:
        found = True
        if session['status'] == 'completed':
            print(f'session \"{slug}\" is already completed', file=sys.stderr)
            sys.exit(1)
        session['status'] = 'completed'
        session['completedAt'] = completed_at
        break

if not found:
    print(f'session \"{slug}\" not found', file=sys.stderr)
    sys.exit(1)

with open('sessions.json', 'w') as f:
    json.dump(data, f, indent=2)
    f.write('\n')
" "$slug" "$completed_at"

  echo "completed session: $slug"
}
