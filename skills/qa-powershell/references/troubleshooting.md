# Troubleshooting — `qa-powershell`

Common failure modes encountered when running AST syntax validation, `PSScriptAnalyzer`, and `Pester` v5 through the `qa-powershell` skill, with diagnostic steps and remediation actions.

## Contents

- [Failure Mode 1 — `pwsh` Not Installed on Host](#failure-mode-1--pwsh-not-installed-on-host)
- [Failure Mode 2 — `PSScriptAnalyzer` or `Pester` v5 Module Missing](#failure-mode-2--psscriptanalyzer-or-pester-v5-module-missing)
- [Failure Mode 3 — Pester v3/v4 Syntax Running on Pester v5 (or Vice Versa)](#failure-mode-3--pester-v3v4-syntax-running-on-pester-v5-or-vice-versa)
- [Failure Mode 4 — `Set-StrictMode -Version Latest` Failures on Windows PowerShell 5.1](#failure-mode-4--set-strictmode--version-latest-failures-on-windows-powershell-51)
- [Failure Mode 5 — Encoding and Line-Ending Drift](#failure-mode-5--encoding-and-line-ending-drift)
- [See Also](#see-also)

---

## Failure Mode 1 — `pwsh` Not Installed on Host

**Symptom**

`run_checks.sh` exits `1` with `[FAIL] pwsh is not installed or not found in PATH`.

**Diagnosis**

```bash
command -v pwsh || echo "pwsh not found"
```

**Remediation**

- Report the missing tool clearly instead of silently skipping PowerShell QA checks.
- Do not install packages or run `Install-Module` during read-only QA runs.
- Ask the user via `ask_followup_question` whether to install PowerShell 7+ (`pwsh`) from https://learn.microsoft.com/powershell/scripting/install/installing-powershell or run QA in CI (see [`ci-templates.md`](ci-templates.md)).

---

## Failure Mode 2 — `PSScriptAnalyzer` or `Pester` v5 Module Missing

**Symptom**

`run_checks.sh --scope lint` or `--scope unit` reports `[FAIL] PSScriptAnalyzer module is not installed` or `[FAIL] Pester v5+ module is not installed`.

**Diagnosis**

```powershell
Get-Module -ListAvailable -Name PSScriptAnalyzer, Pester | Select-Object Name, Version, Path
```

**Remediation**

- Remember that `run_checks.sh` is strictly read-only and never runs `Install-Module`.
- Preview installation commands with:
  ```bash
  ./skills/qa-powershell/scripts/bootstrap_qa.sh --project-dir . --dry-run
  ```
- Ask the user via `ask_followup_question` before running `Install-Module -Name PSScriptAnalyzer -Scope CurrentUser -Force` or `Install-Module -Name Pester -MinimumVersion 5.0.0 -Scope CurrentUser -Force`.

---

## Failure Mode 3 — Pester v3/v4 Syntax Running on Pester v5 (or Vice Versa)

**Symptom**

Tests fail with errors like `Cannot bind parameter 'Path'`, `CommandNotFoundException: New-PesterConfiguration`, or `Assert-MockCalled is deprecated`, or setup code runs in the wrong phase with `$null` variables.

**Diagnosis**

```powershell
Get-Module -ListAvailable -Name Pester | Sort-Object Version -Descending | Select-Object Name, Version
```

**Remediation**

- Windows often pre-installs Pester `3.4.0`. Always require Pester `5.0.0+` (`Import-Module Pester -MinimumVersion 5.0.0`).
- Replace legacy Pester v3/v4 idioms with v5 equivalents:
  - `Assert-MockCalled` -> `Should -Invoke`
  - `It '...' -TestCases @(...)` -> `It '...' -ForEach @(...)`
  - `Should Be 'x'` -> `Should -Be 'x'`
  - Top-level dot-sourcing / setup inside `Describe` -> move into `BeforeAll` / `BeforeEach`

---

## Failure Mode 4 — `Set-StrictMode -Version Latest` Failures on Windows PowerShell 5.1

**Symptom**

Scripts pass on Linux `pwsh` 7+ but throw `The variable '$IsWindows' cannot be retrieved because it has not been set` or `A positional parameter cannot be found` on Windows PowerShell 5.1.

**Diagnosis**

1. Check `$IsWindows`, `$IsLinux`, `$IsMacOS`, and PS 7-only operators (`??`, `?:`, `&&`, `||`, `Join-Path -AdditionalChildPath`).
2. Enable `PSUseCompatibleSyntax` in `PSScriptAnalyzerSettings.psd1` targeting `'5.1'`.

**Remediation**

- Guard OS variables with `$PSVersionTable.PSVersion.Major -ge 6`.
- Replace ternary/null-coalescing operators with `if`/`else` when Windows PowerShell 5.1 support is required.
- Use nested `Join-Path -Path $a -ChildPath $b` calls instead of `-AdditionalChildPath`.

---

## Failure Mode 5 — Encoding and Line-Ending Drift

**Symptom**

Scripts parse on `pwsh` 7+ but fail with garbled characters or unexpected tokens on Windows PowerShell 5.1, or `Invoke-Formatter` flags whitespace mismatches on every line.

**Diagnosis**

Inspect file encoding and line endings (read-only):

```bash
file src/*.ps1
```

**Remediation**

- Save scripts containing non-ASCII characters as UTF-8 with BOM if Windows PowerShell 5.1 compatibility is required; otherwise standardize on UTF-8 without BOM for `pwsh` 7+.
- Never rewrite files during read-only QA runs; report affected paths and offer formatting fixes only after user approval.

---

## See Also

- [`testing-patterns.md`](testing-patterns.md) — Pester v5 lifecycle, mocking, and `TestDrive:`
- [`linting-config.md`](linting-config.md) — `PSScriptAnalyzerSettings.psd1` and compatibility rules
- [`ci-templates.md`](ci-templates.md) — cross-platform CI templates
- [`quick-reference-details.md`](quick-reference-details.md) — copy-paste CLI and AST snippets
