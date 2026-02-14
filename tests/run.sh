#!/usr/bin/env bash
set -euo pipefail

# run.sh — run all autonote tests

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$TESTS_DIR")"
TOTAL_PASSED=0
TOTAL_FAILED=0
TOTAL_RUN=0
SUITES_PASSED=0
SUITES_FAILED=0
FAILED_SUITES=()

# --- Pre-flight: snapshot project directory ---
# Detect if tests leak files into the project directory.
before_snapshot=$(ls -1 "$PROJECT_DIR" | sort)

echo "autonote test suite"
echo "==================="
echo ""

for test_file in "$TESTS_DIR"/test_*.sh; do
  suite_name=$(basename "$test_file" .sh)

  # Run each test file in a subshell so failures don't stop the runner
  output=$(bash "$test_file" 2>&1) || true
  exit_code=${PIPESTATUS[0]:-0}

  echo "$output"

  # Parse the summary line to aggregate counts
  summary_line=$(echo "$output" | tail -1)
  if [[ "$summary_line" =~ ([0-9]+)\ tests,\ ([0-9]+)\ passed,\ ([0-9]+)\ failed ]]; then
    run="${BASH_REMATCH[1]}"
    passed="${BASH_REMATCH[2]}"
    failed="${BASH_REMATCH[3]}"
    TOTAL_RUN=$((TOTAL_RUN + run))
    TOTAL_PASSED=$((TOTAL_PASSED + passed))
    TOTAL_FAILED=$((TOTAL_FAILED + failed))

    if [[ "$failed" -gt 0 ]]; then
      SUITES_FAILED=$((SUITES_FAILED + 1))
      FAILED_SUITES+=("$suite_name")
    else
      SUITES_PASSED=$((SUITES_PASSED + 1))
    fi
  fi

  echo ""
done

echo "==================="
echo "total: $TOTAL_RUN tests, $TOTAL_PASSED passed, $TOTAL_FAILED failed"
echo "suites: $((SUITES_PASSED + SUITES_FAILED)) run, $SUITES_PASSED passed, $SUITES_FAILED failed"

if [[ "$TOTAL_FAILED" -gt 0 ]]; then
  echo ""
  echo "failed suites:"
  for suite in "${FAILED_SUITES[@]}"; do
    echo "  - $suite"
  done
fi

# --- Post-flight: check for leaked files ---
after_snapshot=$(ls -1 "$PROJECT_DIR" | sort)

if [[ "$before_snapshot" != "$after_snapshot" ]]; then
  leaked_files=$(diff <(echo "$before_snapshot") <(echo "$after_snapshot") | grep "^>" | sed 's/^> //')
  removed_files=$(diff <(echo "$before_snapshot") <(echo "$after_snapshot") | grep "^<" | sed 's/^< //')

  echo ""
  echo "WARNING: tests modified the project directory!"
  if [[ -n "$leaked_files" ]]; then
    echo "  leaked files:"
    echo "$leaked_files" | while IFS= read -r f; do echo "    + $f"; done
  fi
  if [[ -n "$removed_files" ]]; then
    echo "  removed files:"
    echo "$removed_files" | while IFS= read -r f; do echo "    - $f"; done
  fi
  echo ""
  echo "Tests must run in temp directories only. Fix the offending test suite."
  exit 1
fi

if [[ "$TOTAL_FAILED" -gt 0 ]]; then
  exit 1
fi
