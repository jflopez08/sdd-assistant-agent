#!/usr/bin/env bash
# run_checks.sh — Rust QA check runner
#
# Runs cargo fmt --check, cargo clippy -- -D warnings, cargo test, and
# optionally cargo tarpaulin for coverage. Prints a [PASS] / [FAIL] / [SKIP]
# summary per check and exits non-zero on any failure.
#
# Usage:
#   ./run_checks.sh [--workspace <path>] [--scope unit|clippy|all] [--coverage]
#
# Flags:
#   --workspace <path>     Target Rust workspace directory (default: current dir)
#   --scope unit|clippy|all
#                          Which checks to run (default: all)
#                            unit    — cargo fmt + cargo test
#                            clippy  — cargo fmt + cargo clippy
#                            all     — cargo fmt + cargo clippy + cargo test
#   --coverage             Also run cargo tarpaulin after tests (implies --scope all)
#
# Exit codes:
#   0 — all selected checks passed
#   1 — one or more checks failed or were skipped due to compile error

set -uo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
WORKSPACE_DIR="$(pwd)"
SCOPE="all"
COVERAGE=false

# ─────────────────────────────────────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --workspace)
      WORKSPACE_DIR="$2"
      shift 2
      ;;
    --scope)
      SCOPE="$2"
      shift 2
      ;;
    --coverage)
      COVERAGE=true
      shift
      ;;
    *)
      echo "[ERROR] Unknown flag: $1" >&2
      echo "Usage: $0 [--workspace <path>] [--scope unit|clippy|all] [--coverage]" >&2
      exit 1
      ;;
  esac
done

# Validate --scope value
case "${SCOPE}" in
  unit|clippy|all) ;;
  *)
    echo "[ERROR] Invalid --scope '${SCOPE}'. Must be one of: unit, clippy, all" >&2
    exit 1
    ;;
esac

# --coverage implies running all checks
if [[ "${COVERAGE}" == true ]]; then
  SCOPE="all"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────
PASS_COUNT=0
FAIL_COUNT=0
SKIP_COUNT=0

pass_log() { echo "[PASS] $*"; (( PASS_COUNT++ )) || true; }
fail_log() { echo "[FAIL] $*"; (( FAIL_COUNT++ )) || true; }
skip_log() { echo "[SKIP] $*"; (( SKIP_COUNT++ )) || true; }
info_log() { echo "[INFO] $*"; }

# run_check <label> <command> [args...]
# Returns 0 on success, 1 on failure. Never exits directly — failures are
# accumulated so the full summary can always be printed.
run_check() {
  local label="$1"; shift
  info_log "Running: $*"
  if "$@"; then
    pass_log "${label}"
    return 0
  else
    fail_log "${label}"
    return 1
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Validate prerequisites
# ─────────────────────────────────────────────────────────────────────────────
if ! command -v cargo &>/dev/null; then
  echo "[ERROR] 'cargo' not found. Install Rust from https://rustup.rs/" >&2
  exit 1
fi

# ─────────────────────────────────────────────────────────────────────────────
# Validate workspace
# ─────────────────────────────────────────────────────────────────────────────
if [[ ! -d "${WORKSPACE_DIR}" ]]; then
  echo "[ERROR] Workspace directory does not exist: ${WORKSPACE_DIR}" >&2
  exit 1
fi

if [[ ! -f "${WORKSPACE_DIR}/Cargo.toml" ]]; then
  echo "[ERROR] No Cargo.toml found in ${WORKSPACE_DIR}. Is this a Rust workspace?" >&2
  exit 1
fi

info_log "Workspace: ${WORKSPACE_DIR}"
info_log "Scope:     ${SCOPE}"
info_log "Coverage:  ${COVERAGE}"

# ─────────────────────────────────────────────────────────────────────────────
# Compilation guard
# If the workspace does not compile, skip all downstream checks.
# ─────────────────────────────────────────────────────────────────────────────
COMPILES=true
info_log "Running: cargo check (compilation guard)"
if ! (cd "${WORKSPACE_DIR}" && cargo check --quiet 2>&1); then
  fail_log "cargo check — workspace does not compile"
  COMPILES=false
fi

if [[ "${COMPILES}" == false ]]; then
  # Mark every selected check as skipped
  skip_log "cargo fmt --check  (skipped: workspace does not compile)"
  case "${SCOPE}" in
    clippy|all)
      skip_log "cargo clippy       (skipped: workspace does not compile)"
      ;;
  esac
  case "${SCOPE}" in
    unit|all)
      skip_log "cargo test         (skipped: workspace does not compile)"
      ;;
  esac
  if [[ "${COVERAGE}" == true ]]; then
    skip_log "cargo tarpaulin    (skipped: workspace does not compile)"
  fi
  echo ""
  echo "─────────────────────────────────────────────────────"
  echo " Summary: ${PASS_COUNT} passed  ${FAIL_COUNT} failed  ${SKIP_COUNT} skipped"
  echo "─────────────────────────────────────────────────────"
  exit 1
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check 1 — Format (always runs regardless of scope)
# ─────────────────────────────────────────────────────────────────────────────
run_check "cargo fmt --check" \
  bash -c "cd '${WORKSPACE_DIR}' && cargo fmt --all --check" || true

# ─────────────────────────────────────────────────────────────────────────────
# Check 2 — Clippy (scope: clippy | all)
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "clippy" || "${SCOPE}" == "all" ]]; then
  run_check "cargo clippy -- -D warnings" \
    bash -c "cd '${WORKSPACE_DIR}' && cargo clippy --all-targets --all-features -- -D warnings" || true
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check 3 — Tests (scope: unit | all)
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  run_check "cargo test" \
    bash -c "cd '${WORKSPACE_DIR}' && cargo test" || true
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check 4 — Coverage via tarpaulin (optional)
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${COVERAGE}" == true ]]; then
  if ! command -v cargo-tarpaulin &>/dev/null && ! (cargo tarpaulin --version &>/dev/null 2>&1); then
    skip_log "cargo tarpaulin    (not installed — run: cargo install cargo-tarpaulin)"
    (( SKIP_COUNT++ )) || true
  else
    run_check "cargo tarpaulin" \
      bash -c "cd '${WORKSPACE_DIR}' && cargo tarpaulin --out Stdout" || true
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Final summary
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "─────────────────────────────────────────────────────"
echo " Summary: ${PASS_COUNT} passed  ${FAIL_COUNT} failed  ${SKIP_COUNT} skipped"
echo "─────────────────────────────────────────────────────"

if [[ ${FAIL_COUNT} -gt 0 || ${SKIP_COUNT} -gt 0 ]]; then
  exit 1
fi

exit 0
