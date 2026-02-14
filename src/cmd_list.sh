#!/usr/bin/env bash
# cmd_list.sh — list autonote sessions

cmd_list_help() {
  cat << 'EOF'
autonote list — list sessions

Usage:
  autonote list [options]

Options:
  --status <status>     Filter by status (active, completed)
  --help, -h            Show this help

Output:
  ● slug    active      Title             Active sessions
  ○ slug    completed   Title             Completed sessions
  (from: parent-slug)                     Spawned from parent
  → N child(ren)                          Has child sessions
EOF
}

cmd_list() {
  check_help_flag "$@" && { cmd_list_help; return 0; }

  require_workspace

  local status_filter=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --status)
        status_filter="$2"
        shift 2
        ;;
      --help|-h)
        cmd_list_help
        return 0
        ;;
      *)
        die "unknown option: $1"
        ;;
    esac
  done

  python3 -c "
import json, sys

status_filter = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] else None

with open('sessions.json') as f:
    data = json.load(f)

sessions = data['sessions']
if not sessions:
    print('no sessions')
    sys.exit(0)

if status_filter:
    sessions = [s for s in sessions if s['status'] == status_filter]

if not sessions:
    print(f'no {status_filter} sessions')
    sys.exit(0)

max_slug = max(len(s['slug']) for s in sessions)

for s in sessions:
    status_icon = '●' if s['status'] == 'active' else '○'
    parent_info = f'  (from: {s[\"parent\"]})' if s.get('parent') else ''
    children_info = f'  → {len(s[\"children\"])} child(ren)' if s.get('children', []) else ''
    print(f'  {status_icon} {s[\"slug\"]:<{max_slug}}  {s[\"status\"]:<10} {s[\"title\"]}{parent_info}{children_info}')
" "${status_filter:-}"
}
