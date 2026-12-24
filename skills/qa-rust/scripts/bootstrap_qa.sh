#!/usr/bin/env bash
# bootstrap_qa.sh — Idempotent Rust QA environment bootstrapper
#
# Installs clippy and rustfmt via `rustup component add`, writes template
# config files if absent, and configures a pre-commit hook.
# Supports macOS and Linux.
#
# Usage:
#   ./bootstrap_qa.sh [--workspace <path>] [--dry-run] [--force]
#
# Flags:
#   --workspace <path>  Target Rust workspace directory (default: current dir)
#   --dry-run           Print [DRY RUN] lines without writing any files
#   --force             Overwrite existing clippy.toml/rustfmt.toml
#
# Exit codes:
#   0 — success
#   1 — prerequisite error (rustup binary not found, unknown flag, etc.)
#   2 — write failure (permissions or I/O error)

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
WORKSPACE_DIR="$(pwd)"
DRY_RUN=false
FORCE=false

# Resolve the directory that contains this script so we can find templates
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="${SCRIPT_DIR}/../templates"

# ─────────────────────────────────────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --workspace)
      WORKSPACE_DIR="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --force)
      FORCE=true
      shift
      ;;
    *)
      echo "[ERROR] Unknown flag: $1" >&2
      echo "Usage: $0 [--workspace <path>] [--dry-run] [--force]" >&2
      exit 1
      ;;
  esac
done

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────
log()      { echo "[INFO]    $*"; }
dry_log()  { echo "[DRY RUN] $*"; }
skip_log() { echo "[SKIP]    $*"; }
err_log()  { echo "[ERROR]   $*" >&2; }

run_or_dry() {
  # run_or_dry <description> <command> [args...]
  local desc="$1"; shift
  if [[ "${DRY_RUN}" == true ]]; then
    dry_log "${desc}: $*"
  else
    "$@"
  fi
}

write_file_safe() {
  # write_file_safe <dest> <src>
  local dest="$1" src="$2"
  if [[ "${DRY_RUN}" == true ]]; then
    dry_log "Would copy ${src} → ${dest}"
    return 0
  fi
  cp "${src}" "${dest}" || { err_log "Failed to write ${dest}"; exit 2; }
  log "Written: ${dest}"
}

# ─────────────────────────────────────────────────────────────────────────────
# Prerequisite checks
# ─────────────────────────────────────────────────────────────────────────────
if ! command -v rustup &>/dev/null; then
  err_log "'rustup' binary not found. Install Rust from https://rustup.rs/ and ensure it is in PATH."
  exit 1
fi

RUSTUP_VERSION=$(rustup --version 2>&1 | head -n 1)
log "Found: ${RUSTUP_VERSION}"

# ─────────────────────────────────────────────────────────────────────────────
# Validate workspace directory
# ─────────────────────────────────────────────────────────────────────────────
if [[ ! -d "${WORKSPACE_DIR}" ]]; then
  err_log "Workspace directory does not exist: ${WORKSPACE_DIR}"
  exit 1
fi

if [[ ! -f "${WORKSPACE_DIR}/Cargo.toml" ]]; then
  err_log "No Cargo.toml found in ${WORKSPACE_DIR}. Is this a Rust workspace?"
  exit 1
fi

log "Target workspace directory: ${WORKSPACE_DIR}"

# ─────────────────────────────────────────────────────────────────────────────
# Install components
# ─────────────────────────────────────────────────────────────────────────────
log "Adding clippy component..."
run_or_dry "rustup component add clippy" rustup component add clippy

log "Adding rustfmt component..."
run_or_dry "rustup component add rustfmt" rustup component add rustfmt

# ─────────────────────────────────────────────────────────────────────────────
# Write clippy.toml
# ─────────────────────────────────────────────────────────────────────────────
CLIPPY_DEST="${WORKSPACE_DIR}/clippy.toml"
CLIPPY_TEMPLATE="${TEMPLATE_DIR}/clippy.toml"

if [[ ! -f "${CLIPPY_TEMPLATE}" ]]; then
  err_log "Template not found: ${CLIPPY_TEMPLATE}"
  err_log "Ensure the qa-rust/templates directory is present relative to this script."
  exit 2
fi

if [[ -f "${CLIPPY_DEST}" ]] && [[ "${FORCE}" == false ]]; then
  skip_log "clippy.toml already exists at ${CLIPPY_DEST} (use --force to overwrite)"
else
  if [[ -f "${CLIPPY_DEST}" ]] && [[ "${FORCE}" == true ]]; then
    log "Overwriting existing clippy.toml (--force)"
  fi
  write_file_safe "${CLIPPY_DEST}" "${CLIPPY_TEMPLATE}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Write rustfmt.toml
# ─────────────────────────────────────────────────────────────────────────────
RUSTFMT_DEST="${WORKSPACE_DIR}/rustfmt.toml"
RUSTFMT_TEMPLATE="${TEMPLATE_DIR}/rustfmt.toml"

if [[ ! -f "${RUSTFMT_TEMPLATE}" ]]; then
  err_log "Template not found: ${RUSTFMT_TEMPLATE}"
  err_log "Ensure the qa-rust/templates directory is present relative to this script."
  exit 2
fi

if [[ -f "${RUSTFMT_DEST}" ]] && [[ "${FORCE}" == false ]]; then
  skip_log "rustfmt.toml already exists at ${RUSTFMT_DEST} (use --force to overwrite)"
else
  if [[ -f "${RUSTFMT_DEST}" ]] && [[ "${FORCE}" == true ]]; then
    log "Overwriting existing rustfmt.toml (--force)"
  fi
  write_file_safe "${RUSTFMT_DEST}" "${RUSTFMT_TEMPLATE}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Install pre-commit hook
# ─────────────────────────────────────────────────────────────────────────────
GIT_DIR=$(cd "${WORKSPACE_DIR}" && git rev-parse --git-dir 2>/dev/null || true)
if [[ -z "${GIT_DIR}" ]]; then
  log "No git repository found in ${WORKSPACE_DIR} — skipping pre-commit hook installation."
else
  HOOKS_DIR="${WORKSPACE_DIR}/${GIT_DIR}/hooks"
  # git rev-parse --git-dir may return an absolute path or a relative one
  if [[ "${GIT_DIR}" = /* ]]; then
    HOOKS_DIR="${GIT_DIR}/hooks"
  fi

  HOOK_FILE="${HOOKS_DIR}/pre-commit"
  HOOK_MARKER="# bootstrap_qa: cargo clippy"

  if [[ -f "${HOOK_FILE}" ]] && grep -qF "${HOOK_MARKER}" "${HOOK_FILE}" 2>/dev/null; then
    skip_log "pre-commit hook already contains clippy entry — skipping."
  else
    if [[ "${DRY_RUN}" == true ]]; then
      dry_log "Would append cargo clippy pre-commit hook to ${HOOK_FILE}"
    else
      mkdir -p "${HOOKS_DIR}" || { err_log "Failed to create hooks directory: ${HOOKS_DIR}"; exit 2; }
      {
        echo ""
        echo "${HOOK_MARKER}"
        echo 'cargo clippy --all-targets --all-features -- -D warnings || { echo "[FAIL] clippy pre-commit check failed"; exit 1; }'
      } >> "${HOOK_FILE}" || { err_log "Failed to write pre-commit hook: ${HOOK_FILE}"; exit 2; }
      chmod +x "${HOOK_FILE}" || { err_log "Failed to make hook executable: ${HOOK_FILE}"; exit 2; }
      log "Pre-commit hook installed: ${HOOK_FILE}"
    fi
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${DRY_RUN}" == true ]]; then
  dry_log "Dry-run complete — no files were written."
else
  log "Bootstrap complete."
fi
