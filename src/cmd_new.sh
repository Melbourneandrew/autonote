#!/usr/bin/env bash
# cmd_new.sh — create a new autonote session

cmd_new_help() {
  cat << 'EOF'
autonote new — create a new session

Usage:
  autonote new <slug> "<title>" [options]

Arguments:
  slug                  URL-friendly session identifier (lowercase, hyphens)
  title                 Human-readable session title

Options:
  --parent <slug>       Parent session slug (for spawned sessions)
  --seed "<text>"       Seed context paragraph for the session document
  --help, -h            Show this help

The slug becomes the directory name under sessions/ and the prefix
for the session document (<slug>-session.md).

Examples:
  autonote new lehman-laws "Lehman's Laws of Software Evolution"
  autonote new s-type-decomp "S-Type Decomposition" --parent lehman-laws --seed "Explore kernel decomposition"
EOF
}

cmd_new() {
  check_help_flag "$@" && { cmd_new_help; return 0; }

  require_workspace

  local slug=""
  local title=""
  local parent=""
  local seed=""

  # Parse positional args
  if [[ $# -lt 2 ]]; then
    die "usage: autonote new <slug> \"<title>\" [--parent <slug>] [--seed \"<text>\"]\nRun 'autonote new --help' for details."
  fi

  slug="$1"
  title="$2"
  shift 2

  # Parse optional flags
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --parent)
        parent="$2"
        shift 2
        ;;
      --seed)
        seed="$2"
        shift 2
        ;;
      --help|-h)
        cmd_new_help
        return 0
        ;;
      *)
        die "unknown option: $1"
        ;;
    esac
  done

  # Validate slug
  if [[ ! "$slug" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
    die "slug must be lowercase alphanumeric with hyphens (e.g., 'lehman-laws')"
  fi

  # Check for duplicates
  if [[ -d "sessions/$slug" ]]; then
    die "session '$slug' already exists"
  fi

  # Validate parent exists if specified
  if [[ -n "$parent" ]]; then
    python3 -c "
import json, sys
with open('sessions.json') as f:
    data = json.load(f)
parent = sys.argv[1]
found = any(s['slug'] == parent for s in data['sessions'])
if not found:
    print(f'parent session \"{parent}\" not found', file=sys.stderr)
    sys.exit(1)
" "$parent" || exit 1
  fi

  # Create session directory
  mkdir -p "sessions/$slug"

  # Build seed frontmatter
  local frontmatter="---\nseed:\n  topic: $title"
  if [[ -n "$parent" ]]; then
    frontmatter="$frontmatter\n  parent: $parent"
  fi
  if [[ -n "$seed" ]]; then
    frontmatter="$frontmatter\n  context: >\n    $seed"
  fi
  frontmatter="$frontmatter\n---\n"

  printf "%b\n" "$frontmatter" > "sessions/$slug/$slug-session.md"

  # Update sessions.json
  local created_at
  created_at=$(now_iso)

  python3 -c "
import json, sys

slug = sys.argv[1]
title = sys.argv[2]
parent = sys.argv[3] if sys.argv[3] else None
created_at = sys.argv[4]

with open('sessions.json') as f:
    data = json.load(f)

data['sessions'].append({
    'slug': slug,
    'title': title,
    'status': 'active',
    'createdAt': created_at,
    'completedAt': None,
    'parent': parent,
    'children': []
})

if parent:
    for session in data['sessions']:
        if session['slug'] == parent:
            if slug not in session['children']:
                session['children'].append(slug)
            break

with open('sessions.json', 'w') as f:
    json.dump(data, f, indent=2)
    f.write('\n')
" "$slug" "$title" "${parent:-}" "$created_at"

  echo "created session: $slug"
  echo "  sessions/$slug/$slug-session.md"
  if [[ -n "$parent" ]]; then
    echo "  parent: $parent"
  fi
}
