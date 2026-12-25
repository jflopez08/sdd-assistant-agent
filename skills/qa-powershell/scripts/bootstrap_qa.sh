#!/usr/bin/env bash
# bootstrap_qa.sh — Idempotent PowerShell QA environment bootstrapper
#
# Installs PSScriptAnalyzer and Pester v5+ for the current user via pwsh, and
# copies PSScriptAnalyzerSettings.psd1 from templates/ into the target project
# directory if absent (or when --force is passed).
#
# Usage:
#   ./bootstrap_qa.sh [--project-dir <path>] [--dry-run] [--force]
#
# Flags:
#   --project-dir <path>  Target PowerShell project directory (default: current dir)
#   --dry-run             Print [DRY RUN] lines without installing modules or writing files
#   --force               Overwrite an existing PSScriptAnalyzerSettings.psd1
#
# Exit codes:
#   0 — success
#   1 — prerequisite error (missing pwsh outside --dry-run, unknown flag, bad path)
#   2 — write or template error

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Defaults
# ─────────────────────────────────────────────────────────────────────────────
PROJECT_DIR="$(pwd)"
DRY_RUN=false
FORCE=false

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="${SCRIPT_DIR}/../templates"

# ─────────────────────────────────────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir)
      if [[ $# -lt 2 ]]; then
        echo "[ERROR]   Missing value for --project-dir" >&2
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
    -h|--help)
      echo "Usage: $0 [--project-dir <path>] [--dry-run] [--force]"
      exit 0
      ;;
    *)
      echo "[ERROR]   Unknown flag: $1" >&2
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
warn_log() { echo "[WARN]    $*"; }
err_log()  { echo "[ERROR]   $*" >&2; }

# ─────────────────────────────────────────────────────────────────────────────
# Validate project directory
# ─────────────────────────────────────────────────────────────────────────────
if [[ ! -d "${PROJECT_DIR}" ]]; then
  err_log "Project directory does not exist: ${PROJECT_DIR}"
  exit 1
fi

PROJECT_DIR="$(cd "${PROJECT_DIR}" && pwd)"
log "Target project directory: ${PROJECT_DIR}"

# ─────────────────────────────────────────────────────────────────────────────
# Prerequisite check: pwsh
# ─────────────────────────────────────────────────────────────────────────────
if command -v pwsh >/dev/null 2>&1; then
  PWSH_VERSION="$(pwsh -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()' 2>/dev/null || echo 'unknown')"
  log "Found pwsh version: ${PWSH_VERSION}"
else
  if [[ "${DRY_RUN}" == true ]]; then
    warn_log "'pwsh' not found in PATH — continuing in --dry-run mode."
  else
    err_log "'pwsh' binary not found. Install PowerShell 7+ from https://learn.microsoft.com/powershell/scripting/install/installing-powershell"
    exit 1
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Install PowerShell QA modules
# ─────────────────────────────────────────────────────────────────────────────
INSTALL_PSSA='Install-Module -Name PSScriptAnalyzer -Scope CurrentUser -Force'
INSTALL_PESTER='Install-Module -Name Pester -MinimumVersion 5.0.0 -Scope CurrentUser -Force -SkipPublisherCheck'

if [[ "${DRY_RUN}" == true ]]; then
  dry_log "Would run: pwsh -NoProfile -NonInteractive -Command \"${INSTALL_PSSA}\""
  dry_log "Would run: pwsh -NoProfile -NonInteractive -Command \"${INSTALL_PESTER}\""
else
  log "Installing PSScriptAnalyzer (Scope: CurrentUser)..."
  pwsh -NoProfile -NonInteractive -Command "${INSTALL_PSSA}"
  log "Installing Pester v5+ (Scope: CurrentUser)..."
  pwsh -NoProfile -NonInteractive -Command "${INSTALL_PESTER}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Write PSScriptAnalyzerSettings.psd1
# ─────────────────────────────────────────────────────────────────────────────
SETTINGS_TEMPLATE="${TEMPLATE_DIR}/PSScriptAnalyzerSettings.psd1"
SETTINGS_DEST="${PROJECT_DIR}/PSScriptAnalyzerSettings.psd1"

if [[ ! -f "${SETTINGS_TEMPLATE}" ]]; then
  err_log "Template not found: ${SETTINGS_TEMPLATE}"
  exit 2
fi

if [[ -f "${SETTINGS_DEST}" ]] && [[ "${FORCE}" == false ]]; then
  skip_log "PSScriptAnalyzerSettings.psd1 already exists at ${SETTINGS_DEST} (use --force to overwrite)"
else
  if [[ -f "${SETTINGS_DEST}" ]] && [[ "${FORCE}" == true ]]; then
    log "Overwriting existing PSScriptAnalyzerSettings.psd1 (--force)"
  fi
  if [[ "${DRY_RUN}" == true ]]; then
    dry_log "Would copy ${SETTINGS_TEMPLATE} -> ${SETTINGS_DEST}"
  else
    cp "${SETTINGS_TEMPLATE}" "${SETTINGS_DEST}" || { err_log "Failed to write ${SETTINGS_DEST}"; exit 2; }
    log "Written: ${SETTINGS_DEST}"
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${DRY_RUN}" == true ]]; then
  dry_log "Dry-run complete — no modules were installed and no files were written."
else
  log "Bootstrap complete."
fi
