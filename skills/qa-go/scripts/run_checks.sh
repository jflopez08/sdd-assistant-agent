#!/usr/bin/env bash
# run_checks.sh — Go QA check runner
#
# Runs go vet, golangci-lint, gofmt -l, and go test ./... -race -cover against a
# Go module directory.  Prints a [PASS] / [FAIL] summary per check and exits
# non-zero when one or more checks fail.
#
# Usage:
#   ./run_checks.sh [--project-dir <path>] [--scope unit|lint|all]
#
# Flags:
#   --project-dir <path>       Target Go module directory (default: current dir)
#   --scope unit|lint|all      Which checks to run (default: all)
#                                unit  — go vet + go test only
#                                lint  — golangci-lint + gofmt only
#                                all   — all four checks
#
# Exit codes:
#   0 — all selected checks passed
#   1 — one or more checks failed

set -uo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
PROJECT_DIR="$(pwd)"
SCOPE="all"

# ─────────────────────────────────────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir)
      PROJECT_DIR="$2"
      shift 2
      ;;
    --scope)
      SCOPE="$2"
      shift 2
      ;;
    *)
      echo "[ERROR] Unknown flag: $1" >&2
      echo "Usage: $0 [--project-dir <path>] [--scope unit|lint|all]" >&2
      exit 1
      ;;
  esac
done

# ─────────────────────────────────────────────────────────────────────────────
# Validate scope
# ─────────────────────────────────────────────────────────────────────────────
case "${SCOPE}" in
  unit|lint|all) ;;
  *)
    echo "[ERROR] --scope must be one of: unit, lint, all (got: '${SCOPE}')" >&2
    exit 1
    ;;
esac

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────
PASS_COUNT=0
FAIL_COUNT=0

pass() { echo "[PASS] $*"; (( PASS_COUNT++ )) || true; }
fail() { echo "[FAIL] $*"; (( FAIL_COUNT++ )) || true; }

run_check() {
  # run_check <label> <command> [args...]
  local label="$1"; shift
  local output
  if output=$("$@" 2>&1); then
    pass "${label}"
  else
    fail "${label}"
    # Indent captured output so it reads as detail under the FAIL line
    while IFS= read -r line; do echo "       ${line}"; done <<< "${output}"
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Prerequisite checks
# ─────────────────────────────────────────────────────────────────────────────
if ! command -v go &>/dev/null; then
  echo "[ERROR] 'go' binary not found. Install Go from https://go.dev/dl/ and ensure it is in PATH." >&2
  exit 1
fi

if [[ ! -d "${PROJECT_DIR}" ]]; then
  echo "[ERROR] Project directory does not exist: ${PROJECT_DIR}" >&2
  exit 1
fi

if [[ ! -f "${PROJECT_DIR}/go.mod" ]]; then
  echo "[ERROR] No go.mod found in ${PROJECT_DIR}. Is this a Go module?" >&2
  exit 1
fi

echo "[INFO] Target: ${PROJECT_DIR}"
echo "[INFO] Scope:  ${SCOPE}"
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# Change into project directory for the duration of the checks
# ─────────────────────────────────────────────────────────────────────────────
cd "${PROJECT_DIR}" || exit 1

# ─────────────────────────────────────────────────────────────────────────────
# Checks
# ─────────────────────────────────────────────────────────────────────────────

# ── go vet ────────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  run_check "go vet" go vet ./...
fi

# ── golangci-lint ─────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "lint" || "${SCOPE}" == "all" ]]; then
  if command -v golangci-lint &>/dev/null; then
    run_check "golangci-lint" golangci-lint run ./...
  else
    fail "golangci-lint (binary not found — run bootstrap_qa.sh first)"
  fi
fi

# ── gofmt -l ─────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "lint" || "${SCOPE}" == "all" ]]; then
  gofmt_out=$(gofmt -l . 2>&1)
  if [[ -z "${gofmt_out}" ]]; then
    pass "gofmt -l"
  else
    fail "gofmt -l (unformatted files)"
    while IFS= read -r line; do echo "       ${line}"; done <<< "${gofmt_out}"
  fi
fi

# ── go test -race -cover ──────────────────────────────────────────────────────
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  run_check "go test -race -cover" go test ./... -race -cover
fi

# ─────────────────────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "────────────────────────────────────────"
echo "  Results: ${PASS_COUNT} passed, ${FAIL_COUNT} failed"
echo "────────────────────────────────────────"

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  echo "[FAIL] One or more checks failed."
  exit 1
fi

echo "[PASS] All checks passed."
exit 0
