#!/usr/bin/env bash
# bootstrap_qa.sh — Idempotent Go QA environment bootstrapper
#
# Installs golangci-lint and goimports via `go install`, writes the template
# .golangci.yml if absent, and adds a pre-commit hook.
#
# Usage:
#   ./bootstrap_qa.sh [--project-dir <path>] [--dry-run] [--force]
#
# Flags:
#   --project-dir <path>  Target Go module directory (default: current dir)
#   --dry-run             Print [DRY RUN] lines without writing any files
#   --force               Overwrite existing .golangci.yml even if it exists
#
# Exit codes:
#   0 — success
#   1 — prerequisite error (go binary not found)
#   2 — write failure (permissions or I/O error)

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
PROJECT_DIR="$(pwd)"
DRY_RUN=false
FORCE=false

GOLANGCI_VERSION="v1.57.0"
GOIMPORTS_PKG="golang.org/x/tools/cmd/goimports@latest"
GOLANGCI_PKG="github.com/golangci/golangci-lint/cmd/golangci-lint@${GOLANGCI_VERSION}"

# Resolve the directory that contains this script so we can find templates
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="${SCRIPT_DIR}/../templates"

# ─────────────────────────────────────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir)
      PROJECT_DIR="$2"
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
      echo "Usage: $0 [--project-dir <path>] [--dry-run] [--force]" >&2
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
if ! command -v go &>/dev/null; then
  err_log "'go' binary not found. Install Go from https://go.dev/dl/ and ensure it is in PATH."
  exit 1
fi

GO_VERSION=$(go version)
log "Found: ${GO_VERSION}"

# ─────────────────────────────────────────────────────────────────────────────
# Validate project directory
# ─────────────────────────────────────────────────────────────────────────────
if [[ ! -d "${PROJECT_DIR}" ]]; then
  err_log "Project directory does not exist: ${PROJECT_DIR}"
  exit 1
fi

if [[ ! -f "${PROJECT_DIR}/go.mod" ]]; then
  err_log "No go.mod found in ${PROJECT_DIR}. Is this a Go module?"
  exit 1
fi

log "Target project directory: ${PROJECT_DIR}"

# ─────────────────────────────────────────────────────────────────────────────
# Install tools
# ─────────────────────────────────────────────────────────────────────────────
log "Installing goimports (${GOIMPORTS_PKG})..."
run_or_dry "go install goimports" go install "${GOIMPORTS_PKG}"

log "Installing golangci-lint (${GOLANGCI_PKG})..."
run_or_dry "go install golangci-lint" go install "${GOLANGCI_PKG}"

# ─────────────────────────────────────────────────────────────────────────────
# Write .golangci.yml
# ─────────────────────────────────────────────────────────────────────────────
GOLANGCI_DEST="${PROJECT_DIR}/.golangci.yml"
GOLANGCI_TEMPLATE="${TEMPLATE_DIR}/.golangci.yml"

if [[ ! -f "${GOLANGCI_TEMPLATE}" ]]; then
  err_log "Template not found: ${GOLANGCI_TEMPLATE}"
  err_log "Ensure the qa-go/templates directory is present relative to this script."
  exit 2
fi

if [[ -f "${GOLANGCI_DEST}" ]] && [[ "${FORCE}" == false ]]; then
  skip_log ".golangci.yml already exists at ${GOLANGCI_DEST} (use --force to overwrite)"
else
  if [[ -f "${GOLANGCI_DEST}" ]] && [[ "${FORCE}" == true ]]; then
    log "Overwriting existing .golangci.yml (--force)"
  fi
  write_file_safe "${GOLANGCI_DEST}" "${GOLANGCI_TEMPLATE}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Install pre-commit hook
# ─────────────────────────────────────────────────────────────────────────────
GIT_DIR=$(cd "${PROJECT_DIR}" && git rev-parse --git-dir 2>/dev/null || true)
if [[ -z "${GIT_DIR}" ]]; then
  log "No git repository found in ${PROJECT_DIR} — skipping pre-commit hook installation."
else
  HOOKS_DIR="${PROJECT_DIR}/${GIT_DIR}/hooks"
  # git rev-parse --git-dir may return an absolute path or a relative one
  if [[ "${GIT_DIR}" = /* ]]; then
    HOOKS_DIR="${GIT_DIR}/hooks"
  fi

  HOOK_FILE="${HOOKS_DIR}/pre-commit"
  HOOK_MARKER="# bootstrap_qa: golangci-lint"

  if [[ -f "${HOOK_FILE}" ]] && grep -qF "${HOOK_MARKER}" "${HOOK_FILE}" 2>/dev/null; then
    skip_log "pre-commit hook already contains golangci-lint entry — skipping."
  else
    if [[ "${DRY_RUN}" == true ]]; then
      dry_log "Would append golangci-lint pre-commit hook to ${HOOK_FILE}"
    else
      mkdir -p "${HOOKS_DIR}" || { err_log "Failed to create hooks directory: ${HOOKS_DIR}"; exit 2; }
      {
        echo ""
        echo "${HOOK_MARKER}"
        echo 'golangci-lint run ./... || { echo "[FAIL] golangci-lint pre-commit check failed"; exit 1; }'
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
