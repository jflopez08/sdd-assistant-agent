---
name: qa-powershell
description: Comprehensive PowerShell quality assurance guidance covering AST syntax checking, PSScriptAnalyzer linting and formatting, Pester v5 unit testing and mocking, strict mode, and cross-platform pwsh and Windows PowerShell 5.1 compatibility. Use when the user asks for PowerShell test creation, Pester setup, PSScriptAnalyzer rules, script syntax validation, strict-mode hardening, or CI/CD quality checks for .ps1, .psm1, and .psd1 files. Also trigger for phrases like "write a Pester test", "run PSScriptAnalyzer", "check PowerShell syntax", "mock cmdlets in Pester", "configure PSScriptAnalyzerSettings.psd1", or "cross-platform pwsh QA".
metadata:
  author: "Product Excellence Office"
  version: "1.34.0"
  display_name: PowerShell QA
  short_description: Comprehensive PowerShell QA — AST syntax parsing, PSScriptAnalyzer, Pester v5, strict mode, and cross-platform compatibility.
  iconName: checkmark
  example_prompts:
    - "Write Pester v5 unit tests for this PowerShell script"
    - "Configure PSScriptAnalyzerSettings.psd1 for strict linting"
    - "Add AST syntax checking to my PowerShell CI pipeline"
    - "Mock Invoke-RestMethod and file system calls in Pester"
    - "Make this PowerShell module compatible with both pwsh and Windows PowerShell 5.1"
---

Comprehensive PowerShell quality assurance covering AST syntax validation, `PSScriptAnalyzer` linting and formatting, `Pester` v5 testing and mocking, strict-mode hardening, and cross-platform `pwsh` / Windows PowerShell 5.1+ compatibility. Prefer automated tooling and read-only checks.

> **Companion files** (read these when you need full examples):
> - [`references/testing-patterns.md`](references/testing-patterns.md) — Pester v5 `Describe`/`Context`/`It`, `Mock`, `Should`, `InModuleScope`, `TestDrive`, and parametrized `-ForEach` tests
> - [`references/linting-config.md`](references/linting-config.md) — full `PSScriptAnalyzerSettings.psd1`, formatting rules, compatibility rules, and targeted suppressions
> - [`references/ci-templates.md`](references/ci-templates.md) — GitHub Actions, GitLab CI, Azure Pipelines, and pre-commit hook templates
> - [`references/quick-reference-details.md`](references/quick-reference-details.md) — core AST, `Invoke-ScriptAnalyzer`, `Invoke-Pester`, strict mode, and compatibility snippets
> - [`references/troubleshooting.md`](references/troubleshooting.md) — common failure modes, diagnostics, and remediation steps
> - [`templates/PSScriptAnalyzerSettings.psd1`](templates/PSScriptAnalyzerSettings.psd1) — ready-to-use `PSScriptAnalyzer` configuration
> - [`templates/Example.Tests.ps1`](templates/Example.Tests.ps1) — copy-paste Pester v5 test scaffold
> - [`scripts/run_checks.sh`](scripts/run_checks.sh) — read-only QA runner (`syntax`, `lint`, `unit`, `all`)
> - [`scripts/bootstrap_qa.sh`](scripts/bootstrap_qa.sh) — idempotent QA bootstrapper (`--dry-run` supported)

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never weaken, skip, or delete existing Pester tests or add blanket `[Diagnostics.CodeAnalysis.SuppressMessageAttribute(...)]` attributes without explicit user approval. | Do not mask failures with `-Skip`, empty `It` blocks, or broad rule suppressions. |
| Never modify source files, run `Install-Module`, or run git commands during read-only QA runs. | Do not mutate `.ps1`/`.psm1`/`.psd1` files, install modules unprompted, or stage/commit files while running checks. |
| Keep Pester tests strictly read-only regarding production state by mocking external cmdlets, HTTP calls, and filesystem side effects (or using `TestDrive:`). | Do not hit live APIs, modify host registries, or mutate real workspace files in unit tests. |

## Use When

Use this skill when the user:
- asks for PowerShell test creation, coverage improvements, or TDD guidance
- mentions `Pester`, `Mock`, `Should`, `InModuleScope`, `TestDrive:`, or `*.Tests.ps1`
- wants static syntax validation via `[System.Management.Automation.Language.Parser]::ParseFile`
- wants linting or formatting setup with `PSScriptAnalyzer` (`Invoke-ScriptAnalyzer`, `Invoke-Formatter`)
- needs strict-mode hardening (`Set-StrictMode -Version Latest`, `$ErrorActionPreference = 'Stop'`, `#Requires -Version 5.1`)
- wants cross-platform compatibility checks for PowerShell 7+ (`pwsh`) and Windows PowerShell 5.1
- needs CI/CD quality check configuration for `.ps1`, `.psm1`, or `.psd1` projects

## Do Not Use When

- Python, Go, or Rust quality assurance — use `qa-python`, `qa-go`, or `qa-rust`.
- Full task verification orchestration across toolchains — use `task-verify`.
- General Bash/POSIX shell script QA — PowerShell AST/Pester rules do not apply to `.sh` files.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| task-verify | Step 4 PowerShell AST syntax, `PSScriptAnalyzer`, and `Pester` v5 verification |
| task-implement | Writing Pester tests or running PowerShell QA checks during implementation |
| task-merge | Re-running PowerShell QA checks during Phase 2 code review |
| User request | Direct PowerShell testing, linting, syntax validation, or CI QA setup |

## Operating Assumptions

- The target project contains PowerShell files (`*.ps1`, `*.psm1`, `*.psd1`) and optionally Pester tests (`*.Tests.ps1`).
- Automated execution requires PowerShell 7+ (`pwsh`) in `PATH`, plus `PSScriptAnalyzer` and `Pester` v5+ modules installed when running `lint` or `unit` scopes.
- When `pwsh`, `PSScriptAnalyzer`, or `Pester` is missing on the host, report the missing tool clearly instead of silently skipping checks or auto-installing modules.
- Read-only QA runs do not modify production files, run `Install-Module`, or execute Git commands.

## Quality assurance tools

| Tool | Purpose |
|------|---------|
| `Parser::ParseFile` | Built-in PowerShell AST syntax validator (zero external dependencies) |
| **PSScriptAnalyzer** | Official linter and formatter (`Invoke-ScriptAnalyzer`, `Invoke-Formatter`) |
| **Pester v5** | Standard testing and mocking framework (`Invoke-Pester`, `Describe`/`Context`/`It`, `Mock`) |
| Strict Mode | Runtime correctness guards (`Set-StrictMode -Version Latest`, `$ErrorActionPreference = 'Stop'`) |
| Cross-Platform Checks | Compatibility verification across `pwsh` 7+ (Linux/macOS/Windows) and Windows PowerShell 5.1 |

## Bundled QA runner

Use [`scripts/run_checks.sh`](scripts/run_checks.sh) for strictly read-only automated checks (on Windows, run `.sh` scripts via Git Bash/WSL, or execute the direct `pwsh` commands in §§1–3 below):

```bash
./skills/qa-powershell/scripts/run_checks.sh --project-dir . --scope all
./skills/qa-powershell/scripts/run_checks.sh --project-dir . --scope syntax
./skills/qa-powershell/scripts/run_checks.sh --project-dir . --scope lint
./skills/qa-powershell/scripts/run_checks.sh --project-dir . --scope unit
```

The runner emits `[PASS]` / `[FAIL]` per check, reports missing `pwsh`, `PSScriptAnalyzer`, or `Pester` cleanly, never modifies source files, and never runs `Install-Module`.

To preview or bootstrap `PSScriptAnalyzer`, `Pester` v5, and `PSScriptAnalyzerSettings.psd1`, use [`scripts/bootstrap_qa.sh`](scripts/bootstrap_qa.sh):

```bash
./skills/qa-powershell/scripts/bootstrap_qa.sh --project-dir . --dry-run
```

## 1. AST syntax checking

Validate syntax without executing script bodies by parsing every `.ps1`, `.psm1`, and `.psd1` file with the built-in PowerShell AST parser:

```powershell
$tokens = $null
$errors = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile(
    $path,
    [ref]$tokens,
    [ref]$errors
)
if ($errors.Count -gt 0) {
    $errors | ForEach-Object {
        Write-Error ("{0}:{1}:{2} {3}" -f $path, $_.Extent.StartLineNumber, $_.Extent.StartColumnNumber, $_.Message)
    }
    exit 1
}
```

> Parse `.psd1` manifests with `Import-PowerShellDataFile` when you also need data-section safety validation (no executable code inside manifests). See [`references/quick-reference-details.md`](references/quick-reference-details.md#ast-syntax-checking) for recursive repo-wide snippets.

## 2. Linting and formatting with PSScriptAnalyzer

```powershell
# Lint recursively using project settings (read-only)
$findings = Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1 -Severity Warning,Error
if ($findings) {
    $findings | Format-Table -AutoSize
    exit 1
}

# Check formatting drift (read-only; compare without overwriting)
$original  = Get-Content -Path ./script.ps1 -Raw
$formatted = Invoke-Formatter -ScriptDefinition $original -Settings ./PSScriptAnalyzerSettings.psd1
if ($original -ne $formatted) { Write-Warning 'Formatting drift detected' }
```

Use [`templates/PSScriptAnalyzerSettings.psd1`](templates/PSScriptAnalyzerSettings.psd1) as the baseline. Enable `PSUseApprovedVerbs`, `PSAvoidUsingWriteHost`, `PSAvoidUsingPlainTextForPassword`, `PSAvoidUsingConvertToSecureStringWithPlainText`, `PSAvoidUsingInvokeExpression`, and `PSUseShouldProcessForStateChangingFunctions` along with consistent formatting rules (`PSPlaceOpenBrace`, `PSUseConsistentIndentation`, `PSUseConsistentWhitespace`).

> For the full annotated config, rule severity guide, and targeted `SuppressMessageAttribute` justification rules, see [`references/linting-config.md`](references/linting-config.md).

## 3. Unit testing and mocking with Pester v5

### File structure and naming

```text
src/
├── MyModule.psm1
├── MyModule.psd1
├── Public/
│   └── Get-Widget.ps1
└── Private/
    └── Convert-WidgetPayload.ps1
tests/
├── Get-Widget.Tests.ps1
└── Convert-WidgetPayload.Tests.ps1
```

- Test files: `*.Tests.ps1` (matching source basename)
- Structure: `BeforeAll` for dot-sourcing/module import, `Describe` -> `Context` -> `It`
- Assertions: Pester v5 `Should` syntax (`Should -Be`, `Should -Throw`, `Should -Invoke`, `Should -BeNullOrEmpty`)
- Never put executable setup code directly inside `Describe`/`Context` outside `BeforeAll`/`BeforeEach` (Pester v5 discovery phase rule)

### Test shape — AAA pattern

```powershell
BeforeAll {
    . "$PSScriptRoot/../src/Public/Get-Widget.ps1"
}

Describe 'Get-Widget' {
    Context 'When the API returns a valid widget' {
        It 'Returns the parsed widget object' {
            # Arrange
            Mock -CommandName Invoke-RestMethod -MockWith {
                [PSCustomObject]@{ Id = 42; Name = 'Sprocket' }
            }

            # Act
            $result = Get-Widget -Id 42

            # Assert
            $result.Name | Should -Be 'Sprocket'
            Should -Invoke -CommandName Invoke-RestMethod -Times 1 -Exactly
        }
    }
}
```

### Running Pester v5

```powershell
$config = New-PesterConfiguration
$config.Run.Path = './tests'
$config.Run.Exit = $true
$config.Output.Verbosity = 'Normal'
$config.CodeCoverage.Enabled = $true
$config.CodeCoverage.Path = './src/**/*.ps1'
Invoke-Pester -Configuration $config
```

> For `InModuleScope`, `TestDrive:`, parametrized `-ForEach` / `-TestCases`, parameter filters in `Mock`, and mocking native executables, see [`references/testing-patterns.md`](references/testing-patterns.md).

## 4. Strict mode and defensive script headers

Every production script and module should enforce strict runtime defaults:

```powershell
#Requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
```

- `#Requires -Version 5.1` prevents silent parse/runtime mismatches on legacy PowerShell hosts.
- `Set-StrictMode -Version Latest` catches uninitialized variables, nonexistent properties, and bad function call syntax (e.g., passing args as `Func(a, b)` instead of `Func a b`).
- `$ErrorActionPreference = 'Stop'` turns non-terminating errors into terminating errors so `try`/`catch` and CI exit codes fail reliably.
- In functions accepting pipeline or advanced parameters, add `[CmdletBinding()]` and explicit `[Parameter(Mandatory)]` / type constraints.
- For state-changing functions (`New-`, `Set-`, `Remove-`), support `SupportsShouldProcess` and guard side effects with `$PSCmdlet.ShouldProcess(...)`.

## 5. Cross-platform `pwsh` and Windows PowerShell 5.1+ compatibility

Key differences to check during QA:

| Area | Safe cross-platform pattern | Avoid |
|------|----------------------------|-------|
| Paths | `Join-Path`, `$PSScriptRoot`, `[System.IO.Path]::Combine(...)` | Hardcoded `\` or `C:\` paths |
| Line endings | UTF-8 without BOM; handle `\r?\n` in regex/splits | Assuming CRLF (`\r\n`) or UTF-16 LE |
| Cmdlets | Prefer cross-platform .NET APIs or guard OS logic with `$IsWindows` (fallback check for PS 5.1) | Unconditional `Get-WmiObject`, `Get-EventLog`, Registry `HKLM:` |
| Aliases | Always use full cmdlet names (`Where-Object`, `Get-ChildItem`, `Invoke-RestMethod`) | `where`, `ls`, `curl` (collides with native binaries on Linux/macOS) |
| Encoding | Explicitly pass `-Encoding UTF8` (PS 5.1 writes BOM for `UTF8`; use `[System.IO.File]::WriteAllText` with `UTF8Encoding($false)` when BOM-free is required) | Implicit default encoding on `Out-File` / `Set-Content` |
| Automatic variables | Define `$isWin = if ($PSVersionTable.PSVersion.Major -ge 6) { $IsWindows } else { $true }` | Bare `$IsWindows` / `$IsLinux` in PS 5.1 under `Set-StrictMode -Version Latest` |

Enable `PSUseCompatibleSyntax`, `PSUseCompatibleCommands`, and `PSUseCompatibleTypes` in `PSScriptAnalyzerSettings.psd1` when targeting both Windows PowerShell 5.1 and PowerShell 7+.

## Quality checklist

Before committing or approving a PowerShell change:
- [ ] All `.ps1`, `.psm1`, `.psd1` files parse with zero AST errors
- [ ] `Invoke-ScriptAnalyzer` reports zero `Error` / `Warning` findings
- [ ] `Invoke-Formatter` confirms consistent style (no drift)
- [ ] `Invoke-Pester` (v5+) passes all `*.Tests.ps1` suites
- [ ] `#Requires -Version 5.1`, `Set-StrictMode -Version Latest`, and `$ErrorActionPreference = 'Stop'` present on scripts/modules
- [ ] No hardcoded Windows paths, unexpanded aliases (`curl`, `ls`), or unguarded platform-only cmdlets
- [ ] External dependencies mocked or isolated via `TestDrive:`

## Recommendation pattern

When setting up QA for a PowerShell project:
1. Add AST syntax parsing (works immediately with zero module installs).
2. Add `PSScriptAnalyzer` with `PSScriptAnalyzerSettings.psd1` (linting, security rules, compatibility rules, formatting).
3. Add **Pester v5** with `BeforeAll`/`Describe`/`Context`/`It` and mocked external boundaries.
4. Enforce `#Requires -Version 5.1`, `Set-StrictMode -Version Latest`, and `$ErrorActionPreference = 'Stop'`.
5. Wire CI to run syntax, lint, and unit tests on both Linux (`pwsh`) and Windows (`pwsh` and/or `powershell` 5.1).
6. Add code coverage reporting (`JaCoCo` / `CoverageGutters` output via `New-PesterConfiguration`).
