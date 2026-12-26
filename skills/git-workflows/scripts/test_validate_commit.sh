#!/usr/bin/env bash

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VALIDATOR="${SCRIPT_DIR}/validate_commit.sh"
PY_VALIDATOR="${SCRIPT_DIR}/validate_commit.py"
PASS=0
FAIL=0

pass() { printf 'PASS: %s\n' "$1"; PASS=$((PASS + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; FAIL=$((FAIL + 1)); }

assert_valid() {
  local label="$1" message="$2"

  if printf '%s\n' "$message" | "${VALIDATOR}" >/dev/null 2>&1; then
    pass "[sh] $label"
  else
    fail "[sh] $label"
  fi
}

assert_invalid() {
  local label="$1" message="$2" expected="$3"
  local output exit_code

  output=$(printf '%s\n' "$message" | "${VALIDATOR}" 2>&1)
  exit_code=$?

  if [[ "${exit_code}" -eq 1 && "${output}" == *"${expected}"* ]]; then
    pass "[sh] $label"
  else
    fail "[sh] $label"
  fi
}

assert_py_valid() {
  local label="$1" message="$2"

  if python3 "${PY_VALIDATOR}" "$message" >/dev/null 2>&1; then
    pass "[py] $label"
  else
    fail "[py] $label"
  fi
}

assert_py_invalid() {
  local label="$1" message="$2" expected="$3"
  local output exit_code

  output=$(python3 "${PY_VALIDATOR}" "$message" 2>&1)
  exit_code=$?

  if [[ "${exit_code}" -eq 1 && "${output}" == *"${expected}"* ]]; then
    pass "[py] $label"
  else
    fail "[py] $label"
  fi
}

assert_both_valid() {
  local label="$1" message="$2"
  assert_valid "$label" "$message"
  assert_py_valid "$label" "$message"
}

assert_both_valid "accepts a type without a scope" "feat: add login"
assert_both_valid "accepts a scoped breaking change" "fix(auth)!: remove legacy login"

# Verify extended allowed Conventional Commit types across both validators
assert_both_valid "accepts test type" "test: add unit tests for parser"
assert_both_valid "accepts ci type" "ci: run commit validator in workflow"
assert_both_valid "accepts build type" "build: update bundling configuration"
assert_both_valid "accepts perf type" "perf: avoid redundant regex compilation"
assert_both_valid "accepts style type" "style: format trailing whitespace"
assert_both_valid "accepts revert type" "revert: undo faulty migration"

# Verify rejected types and invalid formats across both validators
assert_invalid "rejects a rejected type" "wip: invalid" 'ERROR: Commit message does not follow Conventional Commits format.'
assert_py_invalid "rejects a rejected type" "wip: invalid" "ERROR: 'wip' is not a valid conventional commit type."
assert_invalid "rejects an invalid message" "wip stuff" 'ERROR: Commit message does not follow Conventional Commits format.'
assert_py_invalid "rejects an invalid message" "wip stuff" "ERROR: subject does not match conventional commit format"
assert_invalid "rejects an empty message" "" 'ERROR: Commit message is empty'

if printf 'WIP: checkpoint\n' | "${VALIDATOR}" --allow-pattern '^WIP: .+$' >/dev/null 2>&1; then
  pass "[sh] accepts a message matching the allow pattern"
else
  fail "[sh] accepts a message matching the allow pattern"
fi

message_file=$(mktemp)
printf 'docs: update guide\n' > "${message_file}"
if "${VALIDATOR}" "${message_file}" >/dev/null 2>&1; then
  pass "[sh] accepts a message file"
else
  fail "[sh] accepts a message file"
fi
if python3 "${PY_VALIDATOR}" --file "${message_file}" >/dev/null 2>&1; then
  pass "[py] accepts a message file"
else
  fail "[py] accepts a message file"
fi
rm -f "${message_file}"

printf 'Results: %d passed, %d failed\n' "${PASS}" "${FAIL}"
[[ "${FAIL}" -eq 0 ]]
