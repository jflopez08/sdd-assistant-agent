#!/usr/bin/env bash
# test_bootstrap_qa.sh — Automated tests for bootstrap_qa.sh
#
# Covers all five acceptance-criteria checks (V10-19 through V10-23):
#   V10-19  script exists and is executable
#   V10-20  exits 0 on a fresh Go module directory (via --dry-run)
#   V10-21  skips existing .golangci.yml with [SKIP] message
#   V10-22  --dry-run prints [DRY RUN] lines and writes nothing
#   V10-23  exits 1 if go binary not found in PATH
#
# Usage:
#   ./test_bootstrap_qa.sh
#
# Prerequisites:
#   - go must be in PATH
#   - Run from any directory; script locates bootstrap_qa.sh via SCRIPT_DIR

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SUBJECT="${SCRIPT_DIR}/bootstrap_qa.sh"

# ─────────────────────────────────────────────────────────────────────────────
# Minimal test harness
# ─────────────────────────────────────────────────────────────────────────────
PASS=0
FAIL=0

pass() { echo "[PASS] $1"; PASS=$((PASS + 1)); }
fail() { echo "[FAIL] $1"; FAIL=$((FAIL + 1)); }

assert_exit() {
  local desc="$1" expected="$2"; shift 2
  local actual
  "$@"; actual=$?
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

# ─────────────────────────────────────────────────────────────────────────────
# Helper: create a throw-away Go module directory
# ─────────────────────────────────────────────────────────────────────────────
make_go_module() {
  local tmpdir
  tmpdir=$(mktemp -d)
  (cd "${tmpdir}" && go mod init testmodule 2>/dev/null)
  echo "${tmpdir}"
}

# ─────────────────────────────────────────────────────────────────────────────
# V10-19 — script exists and is executable
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "── V10-19: script exists and is executable ──────────────────────────────"

if [[ -x "${SUBJECT}" ]]; then
  pass "bootstrap_qa.sh exists and has executable bit set"
else
  fail "bootstrap_qa.sh not found or not executable at ${SUBJECT}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# V10-20 — exits 0 on a fresh Go module directory
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "── V10-20: exits 0 on fresh Go module directory ─────────────────────────"

TMPDIR_20=$(make_go_module)
assert_exit "exits 0 on fresh Go module (--dry-run)" 0 \
  bash "${SUBJECT}" --project-dir "${TMPDIR_20}" --dry-run
rm -rf "${TMPDIR_20}"

# ─────────────────────────────────────────────────────────────────────────────
# V10-21 — skips existing .golangci.yml with [SKIP] message
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "── V10-21: skips existing .golangci.yml with [SKIP] message ─────────────"

TMPDIR_21=$(make_go_module)
echo "# existing config" > "${TMPDIR_21}/.golangci.yml"
OUTPUT_21=$(bash "${SUBJECT}" --project-dir "${TMPDIR_21}" --dry-run 2>&1)
assert_exit "exits 0 when .golangci.yml present (no --force)" 0 \
  bash "${SUBJECT}" --project-dir "${TMPDIR_21}" --dry-run
assert_output_contains "[SKIP] message present" "[SKIP]" "${OUTPUT_21}"
rm -rf "${TMPDIR_21}"

# ─────────────────────────────────────────────────────────────────────────────
# V10-22 — --dry-run prints [DRY RUN] lines and writes nothing
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "── V10-22: --dry-run prints [DRY RUN] and writes no files ───────────────"

TMPDIR_22=$(make_go_module)
OUTPUT_22=$(bash "${SUBJECT}" --project-dir "${TMPDIR_22}" --dry-run 2>&1)
assert_output_contains "[DRY RUN] lines printed" "[DRY RUN]" "${OUTPUT_22}"
assert_file_absent ".golangci.yml not written under --dry-run" "${TMPDIR_22}/.golangci.yml"
rm -rf "${TMPDIR_22}"

# ─────────────────────────────────────────────────────────────────────────────
# V10-23 — exits 1 if go binary not found in PATH
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "── V10-23: exits 1 when go not in PATH ──────────────────────────────────"

TMPDIR_23=$(make_go_module)
# assert_exit uses set -e so we need a wrapper that always exits 0,
# with the inner exit code captured explicitly.
_exit23=0
PATH=/usr/bin:/bin bash "${SUBJECT}" --project-dir "${TMPDIR_23}" --dry-run 2>/dev/null || _exit23=$?
if [[ "${_exit23}" -eq 1 ]]; then
  pass "exits 1 when go not in PATH (exit ${_exit23})"
else
  fail "exits 1 when go not in PATH — expected 1, got ${_exit23}"
fi
rm -rf "${TMPDIR_23}"

# ─────────────────────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "────────────────────────────────────────────────────────────────────────"
echo "Results: ${PASS} passed, ${FAIL} failed"
echo "────────────────────────────────────────────────────────────────────────"

if [[ "${FAIL}" -gt 0 ]]; then
  exit 1
fi
