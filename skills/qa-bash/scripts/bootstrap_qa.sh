#!/usr/bin/env bash
# bootstrap_qa.sh — Idempotent Bash/POSIX QA configuration bootstrapper
#
# Copies starter .shellcheckrc, .editorconfig, and tests/test_example.bats
# templates into a target directory if absent, checks availability of
# shellcheck / shfmt / bats (printing install hints without auto-installing
# system packages), and optionally appends a read-only bash -n / shellcheck
# pre-commit hook when run inside a Git repository.
#
# Usage:
#   ./bootstrap_qa.sh [--project-dir <path>] [--dry-run] [--force]
#
# Flags:
#   --project-dir <path>  Target project directory (default: current dir)
#   --dry-run             Print planned actions without writing any files
#   --force               Overwrite existing template config files
#   -h, --help            Show this help message and exit
#
# Exit codes:
#   0 — success
#   1 — invalid arguments or missing target directory
#   2 — missing template or write failure

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
PROJECT_DIR="$(pwd)"
DRY_RUN=false
FORCE=false

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="${SCRIPT_DIR}/../templates"

usage() {
  cat <<'EOF'
Usage: bootstrap_qa.sh [--project-dir <path>] [--dry-run] [--force]

Flags:
  --project-dir <path>  Target project directory (default: current dir)
  --dry-run             Print planned actions without writing any files
  --force               Overwrite existing template config files
  -h, --help            Show this help message and exit
EOF
}

# ─────────────────────────────────────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir)
      if [[ $# -lt 2 ]]; then
        printf '[ERROR]   --project-dir requires a path argument.\n' >&2
        usage >&2
        exit 1
      fi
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
    -h | --help)
      usage
      exit 0
      ;;
    *)
      printf '[ERROR]   Unknown flag: %s\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────
log() { printf '[INFO]    %s\n' "$*"; }
dry_log() { printf '[DRY RUN] %s\n' "$*"; }
skip_log() { printf '[SKIP]    %s\n' "$*"; }
err_log() { printf '[ERROR]   %s\n' "$*" >&2; }

copy_template() {
  # copy_template <template-filename> <destination-path>
  local tmpl_name="$1"
  local dest="$2"
  local src="${TEMPLATE_DIR}/${tmpl_name}"

  if [[ ! -f "${src}" ]]; then
    err_log "Template not found: ${src}"
    exit 2
  fi

  if [[ -f "${dest}" && "${FORCE}" == false ]]; then
    skip_log "${dest} already exists (use --force to overwrite)"
    return 0
  fi

  if [[ "${DRY_RUN}" == true ]]; then
    if [[ -f "${dest}" ]]; then
      dry_log "Would overwrite ${dest} from ${src} (--force)"
    else
      dry_log "Would copy ${src} -> ${dest}"
    fi
    return 0
  fi

  mkdir -p -- "$(dirname "${dest}")" || {
    err_log "Failed to create directory for ${dest}"
    exit 2
  }
  cp -- "${src}" "${dest}" || {
    err_log "Failed to write ${dest}"
    exit 2
  }
  log "Written: ${dest}"
}

check_tool() {
  # check_tool <binary> <install-hint>
  local bin="$1"
  local hint="$2"
  if command -v "${bin}" >/dev/null 2>&1; then
    log "Found tool: ${bin} ($(command -v "${bin}"))"
  else
    log "Missing optional tool: ${bin} — install with: ${hint}"
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Validate project directory
# ─────────────────────────────────────────────────────────────────────────────
if [[ ! -d "${PROJECT_DIR}" ]]; then
  err_log "Project directory does not exist: ${PROJECT_DIR}"
  exit 1
fi

log "Target project directory: ${PROJECT_DIR}"

# ─────────────────────────────────────────────────────────────────────────────
# Check tool availability (never auto-installs system packages)
# ─────────────────────────────────────────────────────────────────────────────
check_tool "bash" "installed with OS"
check_tool "shellcheck" "apt-get install shellcheck | brew install shellcheck"
check_tool "shfmt" "apt-get install shfmt | brew install shfmt | go install mvdan.cc/sh/v3/cmd/shfmt@latest"
check_tool "bats" "apt-get install bats | brew install bats-core"

# ─────────────────────────────────────────────────────────────────────────────
# Copy starter config and test templates
# ─────────────────────────────────────────────────────────────────────────────
copy_template ".shellcheckrc" "${PROJECT_DIR}/.shellcheckrc"
copy_template ".editorconfig" "${PROJECT_DIR}/.editorconfig"
copy_template "test_example.bats" "${PROJECT_DIR}/tests/test_example.bats"

# ─────────────────────────────────────────────────────────────────────────────
# Install pre-commit hook (optional, only if inside a git repo)
# ─────────────────────────────────────────────────────────────────────────────
GIT_DIR="$(cd "${PROJECT_DIR}" && git rev-parse --git-dir 2>/dev/null || true)"
if [[ -z "${GIT_DIR}" ]]; then
  log "No git repository found in ${PROJECT_DIR} — skipping pre-commit hook installation."
else
  if [[ "${GIT_DIR}" = /* ]]; then
    HOOKS_DIR="${GIT_DIR}/hooks"
  else
    HOOKS_DIR="${PROJECT_DIR}/${GIT_DIR}/hooks"
  fi

  HOOK_FILE="${HOOKS_DIR}/pre-commit"
  HOOK_MARKER="# bootstrap_qa: qa-bash"

  if [[ -f "${HOOK_FILE}" ]] && grep -qF -- "${HOOK_MARKER}" "${HOOK_FILE}" 2>/dev/null; then
    skip_log "pre-commit hook already contains qa-bash entry — skipping."
  elif [[ "${DRY_RUN}" == true ]]; then
    dry_log "Would append qa-bash pre-commit hook to ${HOOK_FILE}"
  else
    mkdir -p -- "${HOOKS_DIR}" || {
      err_log "Failed to create hooks directory: ${HOOKS_DIR}"
      exit 2
    }
    {
      printf '\n%s\n' "${HOOK_MARKER}"
      printf '%s\n' 'find . -path "*/.git" -prune -o -type f -name "*.sh" -print0 | xargs -0 -r -n1 bash -n || { echo "[FAIL] bash -n pre-commit check failed"; exit 1; }'
    } >>"${HOOK_FILE}" || {
      err_log "Failed to write pre-commit hook: ${HOOK_FILE}"
      exit 2
    }
    chmod +x "${HOOK_FILE}" || {
      err_log "Failed to make hook executable: ${HOOK_FILE}"
      exit 2
    }
    log "Pre-commit hook installed: ${HOOK_FILE}"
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
