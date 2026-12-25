# PSScriptAnalyzer Linting and Formatting Config

Complete reference for configuring `PSScriptAnalyzer` (`Invoke-ScriptAnalyzer` and `Invoke-Formatter`) using `PSScriptAnalyzerSettings.psd1`.

## Contents

- [Baseline `PSScriptAnalyzerSettings.psd1`](#baseline-psscriptanalyzersettingspsd1)
- [Core Security and Correctness Rules](#core-security-and-correctness-rules)
- [Formatting Rules](#formatting-rules)
- [Cross-Platform Compatibility Rules](#cross-platform-compatibility-rules)
- [Read-Only Formatting Checks](#read-only-formatting-checks)
- [Targeted Rule Suppressions](#targeted-rule-suppressions)

---

## Baseline `PSScriptAnalyzerSettings.psd1`

Copy [`../templates/PSScriptAnalyzerSettings.psd1`](../templates/PSScriptAnalyzerSettings.psd1) into the repository root and run:

```powershell
Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1 -Severity Warning,Error
```

Setting `Severity = @('Error', 'Warning')` fails CI on high-signal issues while keeping noisy `Information` hints separate until the codebase opts in.

---

## Core Security and Correctness Rules

| Rule | Severity | Why it matters |
|------|----------|----------------|
| `PSAvoidUsingPlainTextForPassword` | Warning | Prevents plaintext password parameters; prefer `[SecureString]` or `[PSCredential]` |
| `PSAvoidUsingConvertToSecureStringWithPlainText` | Error | Flags hardcoded/plaintext secrets converted to `SecureString` |
| `PSAvoidUsingInvokeExpression` | Warning | Prevents script-injection vulnerabilities from `Invoke-Expression` |
| `PSAvoidUsingCmdletAliases` | Warning | Replaces aliases (`ls`, `curl`, `where`, `%`) that conflict across OSes |
| `PSUseApprovedVerbs` | Warning | Ensures exported cmdlets follow `Get-Verb` conventions |
| `PSUseShouldProcessForStateChangingFunctions` | Warning | Requires `SupportsShouldProcess` (`-WhatIf` / `-Confirm`) on mutating functions |
| `PSUseDeclaredVarsMoreThanAssignments` | Warning | Catches typos and dead variables |
| `PSAvoidUsingWriteHost` | Warning | Encourages pipeline output (`Write-Output`) or structured streams (`Write-Information`, `Write-Verbose`) |
| `PSAvoidGlobalVars` | Warning | Prevents hidden shared state across scripts/modules |

---

## Formatting Rules

`Invoke-Formatter` and `Invoke-ScriptAnalyzer` share the same rule definitions inside `PSScriptAnalyzerSettings.psd1`:

- `PSPlaceOpenBrace` — opening brace on same line, newline after, allow one-line blocks
- `PSPlaceCloseBrace` — consistent closing brace placement
- `PSUseConsistentIndentation` — 4 spaces (`Kind = 'space'`), indent first pipeline segment
- `PSUseConsistentWhitespace` — single spaces around operators, braces, pipes, and separators
- `PSUseCorrectCasing` — canonical casing for cmdlets and parameters

---

## Cross-Platform Compatibility Rules

When targeting both **Windows PowerShell 5.1** and **PowerShell 7+ (`pwsh`)**, enable compatibility rules inside `Rules = @{ ... }`:

```powershell
PSUseCompatibleSyntax = @{
    Enable = $true
    TargetVersions = @('5.1', '7.2', '7.4')
}
PSUseCompatibleCommands = @{
    Enable = $true
    TargetProfiles = @(
        'win-48_x64_10.0.17763.0_5.1.17763.316_x64_4.0.30319.42000_framework',
        'ubuntu_x64_22.04_7.4.0_x64_8.0.0_core'
    )
}
PSUseCompatibleTypes = @{
    Enable = $true
    TargetProfiles = @(
        'win-48_x64_10.0.17763.0_5.1.17763.316_x64_4.0.30319.42000_framework',
        'ubuntu_x64_22.04_7.4.0_x64_8.0.0_core'
    )
}
```

> Confirm installed profile names in your environment with `Get-ChildItem "$(Split-Path (Get-Module -ListAvailable PSScriptAnalyzer | Select-Object -First 1).Path)/Settings"`.

---

## Read-Only Formatting Checks

Never overwrite files during read-only QA runs. Compare `Invoke-Formatter` output in memory:

```powershell
$files = Get-ChildItem -Path . -Include '*.ps1', '*.psm1', '*.psd1' -Recurse -File
$drift = @()
foreach ($file in $files) {
    $original  = Get-Content -LiteralPath $file.FullName -Raw
    $formatted = Invoke-Formatter -ScriptDefinition $original -Settings ./PSScriptAnalyzerSettings.psd1
    if ($original -ne $formatted) {
        $drift += $file.FullName
    }
}
if ($drift.Count -gt 0) {
    $drift | ForEach-Object { Write-Warning "Formatting drift: $_" }
    exit 1
}
```

---

## Targeted Rule Suppressions

Avoid file-wide or blanket suppressions. When a single function has a legitimate exception, attach a narrowly scoped `SuppressMessageAttribute` with a `Justification`:

```powershell
function Write-Banner {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute(
        'PSAvoidUsingWriteHost',
        '',
        Justification = 'Interactive CLI banner must render directly to the console host.'
    )]
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Message)

    Write-Host $Message -ForegroundColor Cyan
}
```

Always require explicit user approval before introducing new suppressions or adding entries to `ExcludeRules`.
