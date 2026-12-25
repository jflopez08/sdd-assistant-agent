#!/usr/bin/env bash
# run_checks.sh — Read-only Bash/POSIX shell QA check runner
#
# Runs bash -n (syntax), shellcheck (lint), shfmt -d (format), and bats (unit)
# against *.sh (and *.bats) files under a target directory. Never modifies files
# or installs packages. Prints clear [PASS] / [FAIL] lines per check and exits
# non-zero when one or more checks fail.
#
# Usage:
#   ./run_checks.sh [--project-dir <path>] [--scope syntax|lint|format|unit|all]
#
# Flags:
#   --project-dir <path>                   Target directory to scan (default: current dir)
#   --scope syntax|lint|format|unit|all    Which checks to run (default: all)
#                                            syntax — bash -n on discovered *.sh files
#                                            lint   — shellcheck -x on discovered *.sh files
#                                            format — shfmt -d -i 2 -ci on discovered *.sh files
#                                            unit   — bats on discovered *.bats files
#                                            all    — all four checks
#   -h, --help                             Show this help message and exit
#
# Exit codes:
#   0 — all selected checks passed
#   1 — invalid arguments or one or more checks failed

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
PROJECT_DIR="$(pwd)"
SCOPE="all"

usage() {
  cat <<'EOF'
Usage: run_checks.sh [--project-dir <path>] [--scope syntax|lint|format|unit|all]

Flags:
  --project-dir <path>                   Target directory to scan (default: current dir)
  --scope syntax|lint|format|unit|all    Which checks to run (default: all)
  -h, --help                             Show this help message and exit
EOF
}

# ─────────────────────────────────────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir)
      if [[ $# -lt 2 ]]; then
        echo "[ERROR] --project-dir requires a path argument." >&2
        usage >&2
        exit 1
      fi
      PROJECT_DIR="$2"
      shift 2
      ;;
    --scope)
      if [[ $# -lt 2 ]]; then
        echo "[ERROR] --scope requires a value (syntax|lint|format|unit|all)." >&2
        usage >&2
        exit 1
      fi
      SCOPE="$2"
      shift 2
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown flag: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# ─────────────────────────────────────────────────────────────────────────────
# Validate arguments
# ─────────────────────────────────────────────────────────────────────────────
case "${SCOPE}" in
  syntax | lint | format | unit | all) ;;
  *)
    echo "[ERROR] --scope must be one of: syntax, lint, format, unit, all (got: '${SCOPE}')" >&2
    exit 1
    ;;
esac

if [[ ! -d "${PROJECT_DIR}" ]]; then
  echo "[ERROR] Project directory does not exist: ${PROJECT_DIR}" >&2
  exit 1
fi

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────
PASS_COUNT=0
FAIL_COUNT=0

pass() {
  printf '[PASS] %s\n' "$*"
  PASS_COUNT=$((PASS_COUNT + 1))
}

fail() {
  printf '[FAIL] %s\n' "$*"
  FAIL_COUNT=$((FAIL_COUNT + 1))
}

print_detail() {
  local text="$1"
  local line
  while IFS= read -r line; do
    printf '       %s\n' "${line}"
  done <<<"${text}"
}

run_check() {
  # run_check <label> <command> [args...]
  local label="$1"
  shift
  local output
  if output="$("$@" 2>&1)"; then
    pass "${label}"
  else
    fail "${label}"
    if [[ -n "${output}" ]]; then
      print_detail "${output}"
    fi
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Discover files (read-only; excludes .git directories)
# ─────────────────────────────────────────────────────────────────────────────
SH_FILES=()
while IFS= read -r -d '' file; do
  SH_FILES+=("${file}")
done < <(find "${PROJECT_DIR}" -path '*/.git' -prune -o -type f -name '*.sh' -print0 | LC_ALL=C sort -z)

BATS_FILES=()
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  while IFS= read -r -d '' file; do
    BATS_FILES+=("${file}")
  done < <(find "${PROJECT_DIR}" -path '*/.git' -prune -o -type f -name '*.bats' -print0 | LC_ALL=C sort -z)
fi

printf '[INFO] Target: %s\n' "${PROJECT_DIR}"
printf '[INFO] Scope:  %s\n' "${SCOPE}"
printf '[INFO] Found %d *.sh file(s)\n' "${#SH_FILES[@]}"
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  printf '[INFO] Found %d *.bats file(s)\n' "${#BATS_FILES[@]}"
fi
printf '\n'

# ─────────────────────────────────────────────────────────────────────────────
# Checks
# ─────────────────────────────────────────────────────────────────────────────

# ── syntax (bash -n) ──────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "syntax" || "${SCOPE}" == "all" ]]; then
  if ! command -v bash >/dev/null 2>&1; then
    fail "bash -n (binary not found in PATH)"
  elif [[ "${#SH_FILES[@]}" -eq 0 ]]; then
    pass "bash -n (no *.sh files found)"
  else
    syntax_failed=0
    syntax_errors=""
    for sh_file in "${SH_FILES[@]}"; do
      if ! err_out="$(bash -n "${sh_file}" 2>&1)"; then
        syntax_failed=$((syntax_failed + 1))
        if [[ -n "${syntax_errors}" ]]; then
          syntax_errors+=$'\n'
        fi
        syntax_errors+="${err_out}"
      fi
    done
    if [[ "${syntax_failed}" -eq 0 ]]; then
      pass "bash -n (${#SH_FILES[@]} file(s))"
    else
      fail "bash -n (${syntax_failed}/${#SH_FILES[@]} file(s) failed)"
      if [[ -n "${syntax_errors}" ]]; then
        print_detail "${syntax_errors}"
      fi
    fi
  fi
fi

# ── lint (shellcheck) ─────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "lint" || "${SCOPE}" == "all" ]]; then
  if ! command -v shellcheck >/dev/null 2>&1; then
    fail "shellcheck (binary not found in PATH — install shellcheck or run: apt-get install shellcheck / brew install shellcheck)"
  elif [[ "${#SH_FILES[@]}" -eq 0 ]]; then
    pass "shellcheck (no *.sh files found)"
  else
    run_check "shellcheck (${#SH_FILES[@]} file(s))" shellcheck -x "${SH_FILES[@]}"
  fi
fi

# ── format (shfmt -d) ─────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "format" || "${SCOPE}" == "all" ]]; then
  if ! command -v shfmt >/dev/null 2>&1; then
    fail "shfmt (binary not found in PATH — install shfmt or run: brew install shfmt / go install mvdan.cc/sh/v3/cmd/shfmt@latest)"
  elif [[ "${#SH_FILES[@]}" -eq 0 ]]; then
    pass "shfmt (no *.sh files found)"
  else
    run_check "shfmt -d -i 2 -ci (${#SH_FILES[@]} file(s))" shfmt -d -i 2 -ci "${SH_FILES[@]}"
  fi
fi

# ── unit (bats) ───────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  if ! command -v bats >/dev/null 2>&1; then
    fail "bats (binary not found in PATH — install bats-core or run: apt-get install bats / brew install bats-core)"
  elif [[ "${#BATS_FILES[@]}" -eq 0 ]]; then
    pass "bats (no *.bats files found)"
  else
    run_check "bats (${#BATS_FILES[@]} file(s))" bats "${BATS_FILES[@]}"
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────────────────────
printf '\n'
printf '%s\n' "────────────────────────────────────────"
printf '  Results: %d passed, %d failed\n' "${PASS_COUNT}" "${FAIL_COUNT}"
printf '%s\n' "────────────────────────────────────────"

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  printf '[FAIL] One or more checks failed.\n'
  exit 1
fi

printf '[PASS] All checks passed.\n'
exit 0
