#!/usr/bin/env bash
# test_bootstrap_qa.sh — Automated tests for qa-python/scripts/bootstrap_qa.sh
#
# Covers acceptance criteria:
#   1. Script exists and is executable
#   2. Accepts --project-dir, --venv, --dry-run, --force
#   3. Exits 0 on a fresh project directory (via --dry-run)
#   4. Skips existing ruff.toml / mypy.ini / .pre-commit-config.yaml with [SKIP] without --force
#   5. Overwrites existing configs with --force
#   6. Uses active VIRTUAL_ENV when set (does not create .venv)
#   7. Exits 1 if python3 not found
#   8. Exits 1 on invalid/unknown flag

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SUBJECT="${SCRIPT_DIR}/bootstrap_qa.sh"

PASS=0
FAIL=0

pass() { echo "[PASS] $1"; PASS=$((PASS + 1)); }
fail() { echo "[FAIL] $1"; FAIL=$((FAIL + 1)); }

assert_exit() {
  local desc="$1" expected="$2"; shift 2
  local actual=0
  "$@" || actual=$?
  if [[ "${actual}" -eq "${expected}" ]]; then
    pass "${desc} (exit ${actual})"
  else
    fail "${desc} — expected exit ${expected}, got ${actual}"
  fi
}

assert_output_contains() {
  local desc="$1" pattern="$2" output="$3"
  if echo "${output}" | grep -qF "${pattern}"; then
    pass "${desc}"
  else
    fail "${desc} — pattern '${pattern}' not found in output"
  fi
}

assert_file_absent() {
  local desc="$1" path="$2"
  if [[ ! -f "${path}" ]]; then
    pass "${desc}"
  else
    fail "${desc} — file exists: ${path}"
  fi
}

make_temp_project() {
  mktemp -d
}

echo "── Test 1: script exists and is executable ─────────────────────────────"
if [[ -x "${SUBJECT}" ]]; then
  pass "bootstrap_qa.sh exists and has executable bit set"
else
  fail "bootstrap_qa.sh not found or not executable at ${SUBJECT}"
fi

echo ""
echo "── Test 2: exits 0 on fresh project (--dry-run) ─────────────────────────"
TMPDIR_1=$(make_temp_project)
OUTPUT_1=$(bash "${SUBJECT}" --project-dir "${TMPDIR_1}" --dry-run 2>&1)
assert_exit "exits 0 on fresh project (--dry-run)" 0 \
  bash "${SUBJECT}" --project-dir "${TMPDIR_1}" --dry-run
assert_output_contains "[DRY RUN] lines printed" "[DRY RUN]" "${OUTPUT_1}"
assert_output_contains "Would install ruff mypy pytest pytest-cov" "Would install: ruff mypy pytest pytest-cov" "${OUTPUT_1}"
assert_output_contains "Would write ruff.toml" "Would write: ${TMPDIR_1}/ruff.toml" "${OUTPUT_1}"
assert_file_absent "ruff.toml not written under --dry-run" "${TMPDIR_1}/ruff.toml"
rm -rf "${TMPDIR_1}"

echo ""
echo "── Test 3: skips existing configs without --force ──────────────────────"
TMPDIR_2=$(make_temp_project)
echo "# existing ruff" > "${TMPDIR_2}/ruff.toml"
echo "# existing mypy" > "${TMPDIR_2}/mypy.ini"
OUTPUT_2=$(bash "${SUBJECT}" --project-dir "${TMPDIR_2}" --dry-run 2>&1)
assert_exit "exits 0 when configs present (no --force)" 0 \
  bash "${SUBJECT}" --project-dir "${TMPDIR_2}" --dry-run
assert_output_contains "[SKIP] ruff.toml message" "[SKIP]    ruff.toml already exists" "${OUTPUT_2}"
assert_output_contains "[SKIP] mypy.ini message" "[SKIP]    mypy.ini already exists" "${OUTPUT_2}"
rm -rf "${TMPDIR_2}"

echo ""
echo "── Test 4: overwrites configs with --force (--dry-run) ─────────────────"
TMPDIR_3=$(make_temp_project)
echo "# existing ruff" > "${TMPDIR_3}/ruff.toml"
OUTPUT_3=$(bash "${SUBJECT}" --project-dir "${TMPDIR_3}" --force --dry-run 2>&1)
assert_exit "exits 0 with --force" 0 \
  bash "${SUBJECT}" --project-dir "${TMPDIR_3}" --force --dry-run
assert_output_contains "Overwriting message printed" "Overwriting existing ruff.toml (--force)" "${OUTPUT_3}"
rm -rf "${TMPDIR_3}"

echo ""
echo "── Test 5: respect active VIRTUAL_ENV ──────────────────────────────────"
TMPDIR_4=$(make_temp_project)
OUTPUT_4=$(VIRTUAL_ENV="/custom/active/venv" bash "${SUBJECT}" --project-dir "${TMPDIR_4}" --dry-run 2>&1)
assert_exit "exits 0 when VIRTUAL_ENV is active" 0 \
  env VIRTUAL_ENV="/custom/active/venv" bash "${SUBJECT}" --project-dir "${TMPDIR_4}" --dry-run
assert_output_contains "Uses active venv" "Using active venv: /custom/active/venv" "${OUTPUT_4}"
rm -rf "${TMPDIR_4}"

echo ""
echo "── Test 6: exits 1 when python3 not found ──────────────────────────────"
TMPDIR_5=$(make_temp_project)
_exit_py=0
# Create a dummy bin dir with standard utilities except python3
DUMMY_BIN=$(mktemp -d)
for cmd in bash dirname basename pwd mkdir cp cat grep sed rm head chmod git env; do
  target=$(command -v "$cmd" || true)
  if [[ -n "$target" ]]; then
    ln -s "$target" "$DUMMY_BIN/$cmd" 2>/dev/null || true
  fi
done
set +e
OUTPUT_6=$(PATH="$DUMMY_BIN" "$SUBJECT" --project-dir "${TMPDIR_5}" --dry-run 2>&1)
_exit_py=$?
set -e
rm -rf "$DUMMY_BIN"

if [[ "${_exit_py}" -eq 1 ]]; then
  pass "exits 1 when python3 not in PATH"
else
  fail "exits 1 when python3 not in PATH — expected 1, got ${_exit_py}"
fi
assert_output_contains "Error message on missing python3" "python3 not found; install Python 3.9 or later" "${OUTPUT_6}"
rm -rf "${TMPDIR_5}"

echo ""
echo "── Test 7: exits 1 on unknown flag ─────────────────────────────────────"
_exit_flag=0
bash "${SUBJECT}" --unknown-flag 2>/dev/null || _exit_flag=$?
if [[ "${_exit_flag}" -eq 1 ]]; then
  pass "exits 1 on unknown flag"
else
  fail "exits 1 on unknown flag — expected 1, got ${_exit_flag}"
fi

echo ""
echo "────────────────────────────────────────────────────────────────────────"
echo "Results: ${PASS} passed, ${FAIL} failed"
echo "────────────────────────────────────────────────────────────────────────"

if [[ "${FAIL}" -gt 0 ]]; then
  exit 1
fi
