# qa-powershell

Comprehensive PowerShell quality assurance covering AST syntax validation, `PSScriptAnalyzer` linting and formatting, `Pester` v5 unit testing and mocking, strict mode, and cross-platform `pwsh` / Windows PowerShell 5.1+ compatibility.

## What it does

Provides complete guidance and tooling for PowerShell quality assurance across `.ps1`, `.psm1`, and `.psd1` files:
- Static AST syntax checking via `[System.Management.Automation.Language.Parser]::ParseFile`
- Linting and formatting checks with `PSScriptAnalyzer` (`Invoke-ScriptAnalyzer`, `Invoke-Formatter`)
- Unit testing, mocking, and code coverage with `Pester` v5 (`Invoke-Pester`)
- Defensive runtime defaults (`#Requires -Version 5.1`, `Set-StrictMode -Version Latest`, `$ErrorActionPreference = 'Stop'`)
- Cross-platform compatibility patterns for PowerShell 7+ (`pwsh`) and Windows PowerShell 5.1

## How to invoke

```text
write Pester v5 unit tests for this PowerShell script
configure PSScriptAnalyzerSettings.psd1
check PowerShell syntax with the AST parser
mock Invoke-RestMethod in Pester
make this PowerShell script compatible with pwsh and Windows PowerShell 5.1
add PowerShell QA checks to GitHub Actions
```

## Bundled scripts

| Script | Purpose |
|--------|---------|
| [`scripts/run_checks.sh`](scripts/run_checks.sh) | Read-only QA runner (`--project-dir <path> --scope syntax\|lint\|unit\|all`). Never modifies files or calls `Install-Module`. |
| [`scripts/bootstrap_qa.sh`](scripts/bootstrap_qa.sh) | Idempotent QA bootstrapper for `PSScriptAnalyzer`, `Pester` v5, and `PSScriptAnalyzerSettings.psd1` (`--dry-run` supported). |
| [`scripts/validate_skill.py`](scripts/validate_skill.py) | JSON wrapper around the repository's `scripts/validate-skill.sh`. |

## Templates

| Template | Purpose |
|----------|---------|
| [`templates/PSScriptAnalyzerSettings.psd1`](templates/PSScriptAnalyzerSettings.psd1) | Baseline `PSScriptAnalyzer` rules, formatting, and security configuration |
| [`templates/Example.Tests.ps1`](templates/Example.Tests.ps1) | Copy-paste Pester v5 test scaffold with `BeforeAll`, `Mock`, and `TestDrive:` |

## QA tools

| Tool | Purpose |
|------|---------|
| `Parser::ParseFile` | Built-in AST syntax check (no external modules required) |
| `PSScriptAnalyzer` | Official PowerShell linter, security scanner, and formatter |
| `Pester` v5 | Standard PowerShell testing, mocking, and coverage framework |

## Companion skills

| Skill | When to invoke |
|-------|----------------|
| task-verify | Run the full test suite and task-specific verification commands after implementation |
| git-workflows | Conventional commit conventions for test-fix commits |
| gh-cli-workflows | Check CI status for PowerShell test and lint pipelines after pushing |

## See also

- [`SKILL.md`](SKILL.md) — full LLM-facing instructions
- [`references/testing-patterns.md`](references/testing-patterns.md) — Pester v5 patterns and mocking
- [`references/linting-config.md`](references/linting-config.md) — `PSScriptAnalyzer` config reference
- [`references/ci-templates.md`](references/ci-templates.md) — CI/CD pipeline templates
- [`references/quick-reference-details.md`](references/quick-reference-details.md) — concise CLI and code snippets
- [`references/troubleshooting.md`](references/troubleshooting.md) — diagnostics and remediation
