#!/usr/bin/env bash
# run_checks.sh — Python QA check runner
#
# Runs ruff check, ruff format --check, mypy, and pytest against a Python
# project.  Prints [PASS] / [FAIL] per check and exits non-zero when any
# check in the selected scope fails.
#
# Does NOT manage virtual-environment activation.  Callers must ensure ruff,
# mypy, and pytest are available on PATH (i.e. a venv is already activated, or
# tools are installed system-wide).
#
# Usage:
#   bash qa-python/scripts/run_checks.sh [--project-dir <path>] [--scope unit|lint|types|all]
#
# Flags:
#   --project-dir <path>  Target project directory (default: current working directory)
#   --scope <scope>       Which checks to run (default: all)
#                           lint   — ruff check + ruff format --check
#                           unit   — pytest --tb=short
#                           types  — mypy .
#                           all    — all of the above
#
# Exit codes:
#   0   All checks in scope passed
#   1   One or more checks failed, or a required tool is missing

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
      echo "Usage: $0 [--project-dir <path>] [--scope unit|lint|types|all]" >&2
      exit 1
      ;;
  esac
done

# ─────────────────────────────────────────────────────────────────────────────
# Validate inputs
# ─────────────────────────────────────────────────────────────────────────────
case "${SCOPE}" in
  unit|lint|types|all) ;;
  *)
    echo "[ERROR] Invalid scope '${SCOPE}' — must be one of: unit lint types all" >&2
    exit 1
    ;;
esac

if [[ ! -d "${PROJECT_DIR}" ]]; then
  echo "[ERROR] Project directory does not exist: ${PROJECT_DIR}" >&2
  exit 1
fi

# ─────────────────────────────────────────────────────────────────────────────
# Tool pre-flight checks
# ─────────────────────────────────────────────────────────────────────────────
require_tool() {
  local tool="$1"
  if ! command -v "${tool}" &>/dev/null; then
    echo "ERROR: ${tool} not found — run bootstrap_qa.sh first, or activate your venv"
    exit 1
  fi
}

if [[ "${SCOPE}" == "lint" || "${SCOPE}" == "all" ]]; then
  require_tool ruff
fi
if [[ "${SCOPE}" == "types" || "${SCOPE}" == "all" ]]; then
  require_tool mypy
fi
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  require_tool pytest
fi

# ─────────────────────────────────────────────────────────────────────────────
# Tracking
# ─────────────────────────────────────────────────────────────────────────────
FAILED=0

# run_check <label> <command> [args...]
# Runs the command from PROJECT_DIR; prints [PASS] or [FAIL] with label.
run_check() {
  local label="$1"; shift
  local output exit_code

  output=$(cd "${PROJECT_DIR}" && "$@" 2>&1)
  exit_code=$?

  if [[ ${exit_code} -eq 0 ]]; then
    echo "[PASS] ${label}"
  else
    echo "[FAIL] ${label}"
    # Indent the tool output for readability
    echo "${output}" | sed 's/^/       /'
    FAILED=1
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Run checks according to scope
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "lint" || "${SCOPE}" == "all" ]]; then
  run_check "ruff check ."          ruff check .
  run_check "ruff format --check ." ruff format --check .
fi

if [[ "${SCOPE}" == "types" || "${SCOPE}" == "all" ]]; then
  run_check "mypy ." mypy .
fi

if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  run_check "pytest --tb=short" pytest --tb=short
fi

# ─────────────────────────────────────────────────────────────────────────────
# Summary exit
# ─────────────────────────────────────────────────────────────────────────────
if [[ ${FAILED} -ne 0 ]]; then
  exit 1
fi

exit 0
