#!/usr/bin/env bash
# cmd_help.sh — display autonote usage information

cmd_help() {
  cat << EOF
autonote $AUTONOTE_VERSION — agentic note-taking for structured ideation

Usage:
  autonote <command> [options]

Commands:
  init                  Initialize workspace in current directory
  new <slug> "<title>"  Create a new session
  list                  List sessions
  complete <slug>       Mark a session as completed
  doctor                Check installation and workspace health

Options:
  --help, -h            Show help (works globally and per-command)
  --version, -v         Show version

Run 'autonote <command> --help' for details on a specific command.

Examples:
  autonote init
  autonote new lehman-laws "Lehman's Laws of Software Evolution"
  autonote new s-type-decomp "S-Type Decomposition" --parent lehman-laws --seed "Explore kernel decomposition"
  autonote list
  autonote list --status active
  autonote complete lehman-laws
  autonote doctor
EOF
}
