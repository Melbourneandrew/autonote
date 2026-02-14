#!/usr/bin/env bash
# cmd_doctor.sh — check installation and workspace health

cmd_doctor_help() {
  cat << 'EOF'
autonote doctor — check installation and workspace health

Usage:
  autonote doctor

Options:
  --help, -h            Show this help

Checks:
  Installation:
    - python3 is available
    - AGENTS.md template exists

  Workspace (if in an autonote workspace):
    - sessions.json is valid JSON
    - sessions/ directory exists
    - AGENTS.md exists
    - All registered sessions have directories
    - All session directories have session documents
    - No orphaned directories (dirs not in the registry)
    - Parent/child references are consistent
EOF
}

cmd_doctor() {
  check_help_flag "$@" && { cmd_doctor_help; return 0; }

  local issues=0
  local warnings=0
  local checks=0

  pass() {
    checks=$((checks + 1))
    echo "  ✓ $1"
  }

  warn() {
    warnings=$((warnings + 1))
    checks=$((checks + 1))
    echo "  ! $1"
  }

  fail() {
    issues=$((issues + 1))
    checks=$((checks + 1))
    echo "  ✗ $1"
  }

  echo "autonote doctor"
  echo ""

  # --- Installation checks ---
  echo "installation:"

  if command -v python3 &> /dev/null; then
    local python_version
    python_version=$(python3 --version 2>&1)
    pass "python3 available ($python_version)"
  else
    fail "python3 not found (required for JSON operations)"
  fi

  local template_path="$AUTONOTE_HOME/templates/AGENTS.md"
  if [[ -f "$template_path" ]]; then
    pass "AGENTS.md template found"
  else
    fail "AGENTS.md template missing at $template_path"
  fi

  if [[ -d "$AUTONOTE_HOME/src" ]]; then
    local src_files
    src_files=$(ls "$AUTONOTE_HOME/src"/cmd_*.sh 2>/dev/null | wc -l | tr -d ' ')
    pass "src/ directory found ($src_files command scripts)"
  else
    fail "src/ directory missing at $AUTONOTE_HOME/src"
  fi

  echo ""

  # --- Workspace checks ---
  if [[ ! -f "sessions.json" ]]; then
    echo "workspace:"
    echo "  (not an autonote workspace — skipping workspace checks)"
    echo ""
    echo "$checks checks, $issues issues, $warnings warnings"
    if [[ "$issues" -gt 0 ]]; then
      return 1
    fi
    return 0
  fi

  echo "workspace: $(pwd)"

  # AGENTS.md exists
  if [[ -f "AGENTS.md" ]]; then
    pass "AGENTS.md present"
  else
    fail "AGENTS.md missing (run 'autonote init' to regenerate)"
  fi

  # sessions/ directory exists
  if [[ -d "sessions" ]]; then
    pass "sessions/ directory present"
  else
    fail "sessions/ directory missing"
  fi

  # sessions.json is valid JSON
  local json_valid
  json_valid=$(python3 -c "
import json, sys
try:
    with open('sessions.json') as f:
        data = json.load(f)
    if 'sessions' not in data:
        print('missing_key')
    elif not isinstance(data['sessions'], list):
        print('not_list')
    else:
        print('ok')
except json.JSONDecodeError as e:
    print(f'invalid:{e}')
except Exception as e:
    print(f'error:{e}')
" 2>&1)

  case "$json_valid" in
    ok)
      pass "sessions.json is valid"
      ;;
    missing_key)
      fail "sessions.json missing 'sessions' key"
      ;;
    not_list)
      fail "sessions.json 'sessions' is not an array"
      ;;
    invalid:*)
      fail "sessions.json is not valid JSON: ${json_valid#invalid:}"
      ;;
    *)
      fail "sessions.json error: $json_valid"
      ;;
  esac

  # Only run detailed checks if JSON is valid
  if [[ "$json_valid" == "ok" ]]; then
    # Check each registered session (use process substitution to avoid subshell)
    while IFS= read -r line; do
      case "$line" in
        pass:*) pass "${line#pass:}" ;;
        warn:*) warn "${line#warn:}" ;;
        fail:*) fail "${line#fail:}" ;;
      esac
    done < <(python3 -c "
import json, os, sys

with open('sessions.json') as f:
    data = json.load(f)

slugs = {s['slug'] for s in data['sessions']}

for s in data['sessions']:
    slug = s['slug']
    session_dir = os.path.join('sessions', slug)
    session_doc = os.path.join(session_dir, f'{slug}-session.md')

    if not os.path.isdir(session_dir):
        print(f'fail:registered session \"{slug}\" has no directory at {session_dir}')
    elif not os.path.isfile(session_doc):
        print(f'fail:session \"{slug}\" missing document at {session_doc}')
    else:
        print(f'pass:session \"{slug}\" is intact')

    parent = s.get('parent')
    if parent and parent not in slugs:
        print(f'fail:session \"{slug}\" references nonexistent parent \"{parent}\"')

    for child in s.get('children', []):
        if child not in slugs:
            print(f'fail:session \"{slug}\" references nonexistent child \"{child}\"')

if os.path.isdir('sessions'):
    for dirname in sorted(os.listdir('sessions')):
        dirpath = os.path.join('sessions', dirname)
        if os.path.isdir(dirpath) and dirname not in slugs:
            print(f'warn:orphaned directory: sessions/{dirname} (not in registry)')
" 2>&1)
  fi

  echo ""
  echo "$checks checks, $issues issues, $warnings warnings"

  if [[ "$issues" -gt 0 ]]; then
    return 1
  fi
  return 0
}
