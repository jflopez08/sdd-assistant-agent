#!/usr/bin/env bash
# bootstrap_qa.sh — Idempotent Python QA environment bootstrapper
#
# Installs ruff, mypy, pytest, and pytest-cov into the active virtual
# environment (or creates one at .venv / specified path); writes template
# config files if absent; installs pre-commit hooks.
# Supports macOS and Linux.
#
# Usage:
#   ./bootstrap_qa.sh [--project-dir <path>] [--venv <path>] [--dry-run] [--force]
#
# Flags:
#   --project-dir <path>  Target project directory (default: current dir)
#   --venv <path>         Virtual environment path to use or create
#   --dry-run             Print [DRY RUN] lines without writing any files
#   --force               Overwrite existing config files even if they exist
#
# Exit codes:
#   0 — success (bootstrap complete or already up-to-date)
#   1 — prerequisite error (python3 binary not found, invalid flags, etc.)
#   2 — venv creation failed or pip install / file write failed

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
PROJECT_DIR="$(pwd)"
VENV_PATH=""
DRY_RUN=false
FORCE=false

REQUIRED_PACKAGES=("ruff" "mypy" "pytest" "pytest-cov")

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
    --venv)
      VENV_PATH="$2"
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
      echo "[ERROR]   Unknown flag: $1" >&2
      echo "Usage: $0 [--project-dir <path>] [--venv <path>] [--dry-run] [--force]" >&2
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
    dry_log "Would write: ${dest} (template)"
    return 0
  fi
  cp "${src}" "${dest}" || { err_log "Failed to write ${dest}"; exit 2; }
  log "Written: ${dest}"
}

# ─────────────────────────────────────────────────────────────────────────────
# Prerequisite checks
# ─────────────────────────────────────────────────────────────────────────────
if ! command -v python3 &>/dev/null; then
  err_log "python3 not found; install Python 3.9 or later"
  exit 1
fi

PYTHON_VERSION=$(python3 --version 2>&1 | head -n 1)
log "Found: ${PYTHON_VERSION}"

# ─────────────────────────────────────────────────────────────────────────────
# Validate project directory
# ─────────────────────────────────────────────────────────────────────────────
if [[ ! -d "${PROJECT_DIR}" ]]; then
  err_log "Project directory does not exist: ${PROJECT_DIR}"
  exit 1
fi

log "Target project directory: ${PROJECT_DIR}"

# ─────────────────────────────────────────────────────────────────────────────
# Venv resolution order:
#   1. $VIRTUAL_ENV is set      → install into the active venv
#   2. --venv <path> supplied   → use (or create) the specified path
#   3. default                  → create/use <project-dir>/.venv
# ─────────────────────────────────────────────────────────────────────────────
PIP_CMD="pip"

if [[ -n "${VIRTUAL_ENV:-}" ]]; then
  log "Using active venv: ${VIRTUAL_ENV}"
  PIP_CMD="${VIRTUAL_ENV}/bin/pip"
  if [[ ! -x "${PIP_CMD}" ]]; then
    PIP_CMD="pip"
  fi
else
  TARGET_VENV="${VENV_PATH:-${PROJECT_DIR}/.venv}"
  if [[ ! -d "${TARGET_VENV}" ]]; then
    log "Creating venv at ${TARGET_VENV}..."
    if [[ "${DRY_RUN}" == true ]]; then
      dry_log "Would create venv: ${TARGET_VENV}"
    else
      python3 -m venv "${TARGET_VENV}" || { err_log "Failed to create virtual environment at ${TARGET_VENV}"; exit 2; }
    fi
  else
    log "Using existing venv at ${TARGET_VENV}"
  fi
  PIP_CMD="${TARGET_VENV}/bin/pip"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Install packages
# ─────────────────────────────────────────────────────────────────────────────
log "Installing packages: ${REQUIRED_PACKAGES[*]}..."
if [[ "${DRY_RUN}" == true ]]; then
  dry_log "Would install: ${REQUIRED_PACKAGES[*]}"
else
  if command -v "${PIP_CMD}" &>/dev/null || [[ -x "${PIP_CMD}" ]]; then
    "${PIP_CMD}" install --upgrade "${REQUIRED_PACKAGES[@]}" || {
      err_log "Failed to install packages via ${PIP_CMD}"
      exit 2
    }
  else
    python3 -m pip install --upgrade "${REQUIRED_PACKAGES[@]}" || {
      err_log "Failed to install packages via python3 -m pip"
      exit 2
    }
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Write ruff.toml
# ─────────────────────────────────────────────────────────────────────────────
RUFF_DEST="${PROJECT_DIR}/ruff.toml"
RUFF_TEMPLATE="${TEMPLATE_DIR}/ruff.toml"

if [[ ! -f "${RUFF_TEMPLATE}" ]]; then
  err_log "Template not found: ${RUFF_TEMPLATE}"
  err_log "Ensure the qa-python/templates directory is present relative to this script."
  exit 2
fi

if [[ -f "${RUFF_DEST}" ]] && [[ "${FORCE}" == false ]]; then
  skip_log "ruff.toml already exists — not overwriting (use --force to overwrite)"
else
  if [[ -f "${RUFF_DEST}" ]] && [[ "${FORCE}" == true ]]; then
    log "Overwriting existing ruff.toml (--force)"
  fi
  write_file_safe "${RUFF_DEST}" "${RUFF_TEMPLATE}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Write mypy.ini
# ─────────────────────────────────────────────────────────────────────────────
MYPY_DEST="${PROJECT_DIR}/mypy.ini"
MYPY_TEMPLATE="${TEMPLATE_DIR}/mypy.ini"

if [[ ! -f "${MYPY_TEMPLATE}" ]]; then
  err_log "Template not found: ${MYPY_TEMPLATE}"
  err_log "Ensure the qa-python/templates directory is present relative to this script."
  exit 2
fi

if [[ -f "${MYPY_DEST}" ]] && [[ "${FORCE}" == false ]]; then
  skip_log "mypy.ini already exists — not overwriting (use --force to overwrite)"
else
  if [[ -f "${MYPY_DEST}" ]] && [[ "${FORCE}" == true ]]; then
    log "Overwriting existing mypy.ini (--force)"
  fi
  write_file_safe "${MYPY_DEST}" "${MYPY_TEMPLATE}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Write .pre-commit-config.yaml
# ─────────────────────────────────────────────────────────────────────────────
PRECOMMIT_DEST="${PROJECT_DIR}/.pre-commit-config.yaml"
PRECOMMIT_TEMPLATE="${TEMPLATE_DIR}/pre-commit-config.yaml"

if [[ -f "${PRECOMMIT_TEMPLATE}" ]]; then
  if [[ -f "${PRECOMMIT_DEST}" ]] && [[ "${FORCE}" == false ]]; then
    skip_log ".pre-commit-config.yaml already exists — not overwriting (use --force to overwrite)"
  else
    if [[ -f "${PRECOMMIT_DEST}" ]] && [[ "${FORCE}" == true ]]; then
      log "Overwriting existing .pre-commit-config.yaml (--force)"
    fi
    write_file_safe "${PRECOMMIT_DEST}" "${PRECOMMIT_TEMPLATE}"
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Install pre-commit hook (git repo integration)
# ─────────────────────────────────────────────────────────────────────────────
GIT_DIR=$(cd "${PROJECT_DIR}" && git rev-parse --git-dir 2>/dev/null || true)
if [[ -z "${GIT_DIR}" ]]; then
  log "No git repository found in ${PROJECT_DIR} — skipping pre-commit hook installation."
else
  HOOKS_DIR="${PROJECT_DIR}/${GIT_DIR}/hooks"
  if [[ "${GIT_DIR}" = /* ]]; then
    HOOKS_DIR="${GIT_DIR}/hooks"
  fi

  HOOK_FILE="${HOOKS_DIR}/pre-commit"
  HOOK_MARKER="# bootstrap_qa: qa-python checks"

  if [[ -f "${HOOK_FILE}" ]] && grep -qF "${HOOK_MARKER}" "${HOOK_FILE}" 2>/dev/null; then
    skip_log "pre-commit hook already contains qa-python entry — skipping."
  else
    if [[ "${DRY_RUN}" == true ]]; then
      dry_log "Would append qa-python pre-commit hook to ${HOOK_FILE}"
    else
      mkdir -p "${HOOKS_DIR}" || { err_log "Failed to create hooks directory: ${HOOKS_DIR}"; exit 2; }
      {
        echo ""
        echo "${HOOK_MARKER}"
        echo 'ruff check . || { echo "[FAIL] ruff check pre-commit failed"; exit 1; }'
        echo 'ruff format --check . || { echo "[FAIL] ruff format pre-commit failed"; exit 1; }'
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
