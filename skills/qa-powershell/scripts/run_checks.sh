#!/usr/bin/env bash
# run_checks.sh — Read-only PowerShell QA check runner
#
# Runs AST syntax parsing (syntax), PSScriptAnalyzer linting (lint), and
# Pester v5 unit tests (unit) against a PowerShell project directory.
# Strictly read-only: never edits project files and never runs Install-Module.
#
# Usage:
#   ./run_checks.sh [--project-dir <path>] [--scope syntax|lint|unit|all]
#
# Flags:
#   --project-dir <path>  Target PowerShell project directory (default: current dir)
#   --scope <scope>       Which checks to run (default: all)
#                           syntax — AST ParseFile on *.ps1, *.psm1, *.psd1
#                           lint   — Invoke-ScriptAnalyzer (Warning, Error)
#                           unit   — Invoke-Pester v5+ on *.Tests.ps1
#                           all    — syntax + lint + unit
#
# Exit codes:
#   0 — all selected checks passed
#   1 — one or more checks failed, invalid arguments, or missing tool/module

set -euo pipefail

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
      if [[ $# -lt 2 ]]; then
        echo "[FAIL] Missing value for --project-dir" >&2
        exit 1
      fi
      PROJECT_DIR="$2"
      shift 2
      ;;
    --scope)
      if [[ $# -lt 2 ]]; then
        echo "[FAIL] Missing value for --scope" >&2
        exit 1
      fi
      SCOPE="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: $0 [--project-dir <path>] [--scope syntax|lint|unit|all]"
      exit 0
      ;;
    *)
      echo "[FAIL] Unknown flag: $1" >&2
      echo "Usage: $0 [--project-dir <path>] [--scope syntax|lint|unit|all]" >&2
      exit 1
      ;;
  esac
done

# ─────────────────────────────────────────────────────────────────────────────
# Input validation
# ─────────────────────────────────────────────────────────────────────────────
case "${SCOPE}" in
  syntax|lint|unit|all) ;;
  *)
    echo "[FAIL] Invalid --scope '${SCOPE}'. Must be one of: syntax, lint, unit, all" >&2
    exit 1
    ;;
esac

if [[ ! -d "${PROJECT_DIR}" ]]; then
  echo "[FAIL] Project directory does not exist: ${PROJECT_DIR}" >&2
  exit 1
fi

PROJECT_DIR="$(cd "${PROJECT_DIR}" && pwd)"

# ─────────────────────────────────────────────────────────────────────────────
# Tool pre-flight check (read-only — never installs pwsh or modules)
# ─────────────────────────────────────────────────────────────────────────────
if ! command -v pwsh >/dev/null 2>&1; then
  echo "[FAIL] pwsh is not installed or not found in PATH." >&2
  echo "[INFO] Install PowerShell 7+ (pwsh) from https://learn.microsoft.com/powershell/scripting/install/installing-powershell" >&2
  echo "[INFO] No files were modified and Install-Module was not run." >&2
  exit 1
fi

echo "[INFO] Project dir: ${PROJECT_DIR}"
echo "[INFO] Scope:       ${SCOPE}"

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────
FAILED=0

run_pwsh_check() {
  local label="$1"
  local ps_command="$2"
  local output=""

  if output=$(SDD_QA_PROJECT_DIR="${PROJECT_DIR}" pwsh -NoProfile -NonInteractive -Command "${ps_command}" 2>&1); then
    echo "[PASS] ${label}"
    if [[ -n "${output}" ]]; then
      printf '%s\n' "${output}" | sed 's/^/       /'
    fi
  else
    echo "[FAIL] ${label}"
    if [[ -n "${output}" ]]; then
      printf '%s\n' "${output}" | sed 's/^/       /'
    fi
    FAILED=1
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Check 1 — AST Syntax Check (scope: syntax | all)
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "syntax" || "${SCOPE}" == "all" ]]; then
  SYNTAX_CMD='
$ErrorActionPreference = "Stop"
$root = $env:SDD_QA_PROJECT_DIR
$files = @(Get-ChildItem -Path $root -Include "*.ps1", "*.psm1", "*.psd1" -Recurse -File |
    Where-Object { $_.FullName -notmatch "[\\/](\.git|node_modules)[\\/]" })
if ($files.Count -eq 0) {
    Write-Output "No PowerShell files (*.ps1, *.psm1, *.psd1) found under $root"
    exit 0
}
$hasErrors = $false
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    foreach ($err in $errors) {
        Write-Output ("{0}:{1}:{2} {3}" -f $file.FullName, $err.Extent.StartLineNumber, $err.Extent.StartColumnNumber, $err.Message)
        $hasErrors = $true
    }
}
if ($hasErrors) {
    exit 1
}
Write-Output ("Parsed {0} file(s) with zero AST errors." -f $files.Count)
'
  run_pwsh_check "PowerShell AST syntax check" "${SYNTAX_CMD}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check 2 — PSScriptAnalyzer Lint (scope: lint | all)
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "lint" || "${SCOPE}" == "all" ]]; then
  LINT_CMD='
$ErrorActionPreference = "Stop"
if (-not (Get-Module -ListAvailable -Name PSScriptAnalyzer)) {
    Write-Output "PSScriptAnalyzer module is not installed. Run bootstrap_qa.sh or install it manually with user approval."
    exit 1
}
Import-Module -Name PSScriptAnalyzer -ErrorAction Stop
$root = $env:SDD_QA_PROJECT_DIR
$params = @{
    Path     = $root
    Recurse  = $true
    Severity = @("Warning", "Error")
}
$settings = Join-Path -Path $root -ChildPath "PSScriptAnalyzerSettings.psd1"
if (Test-Path -LiteralPath $settings -PathType Leaf) {
    $params.Settings = $settings
}
$findings = @(Invoke-ScriptAnalyzer @params)
if ($findings.Count -gt 0) {
    $findings | Format-Table ScriptName, Line, RuleName, Severity, Message -AutoSize | Out-String | Write-Output
    exit 1
}
Write-Output "PSScriptAnalyzer reported 0 Warning/Error findings."
'
  run_pwsh_check "PSScriptAnalyzer lint" "${LINT_CMD}"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check 3 — Pester v5 Unit Tests (scope: unit | all)
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${SCOPE}" == "unit" || "${SCOPE}" == "all" ]]; then
  UNIT_CMD='
$ErrorActionPreference = "Stop"
$pesterModule = Get-Module -ListAvailable -Name Pester |
    Where-Object { $_.Version.Major -ge 5 } |
    Sort-Object -Property Version -Descending |
    Select-Object -First 1
if (-not $pesterModule) {
    Write-Output "Pester v5+ module is not installed. Run bootstrap_qa.sh or install Pester >= 5.0.0 manually with user approval."
    exit 1
}
Import-Module -Name Pester -MinimumVersion 5.0.0 -ErrorAction Stop
$root = $env:SDD_QA_PROJECT_DIR
$tests = @(Get-ChildItem -Path $root -Filter "*.Tests.ps1" -Recurse -File |
    Where-Object { $_.FullName -notmatch "[\\/](\.git|node_modules)[\\/]" })
if ($tests.Count -eq 0) {
    Write-Output "No *.Tests.ps1 files found under $root"
    exit 0
}
$config = New-PesterConfiguration
$config.Run.Path = $root
$config.Run.Exit = $true
$config.Output.Verbosity = "Normal"
Invoke-Pester -Configuration $config
'
  run_pwsh_check "Pester v5 unit tests" "${UNIT_CMD}"
fi

if [[ "${FAILED}" -ne 0 ]]; then
  exit 1
fi

exit 0
