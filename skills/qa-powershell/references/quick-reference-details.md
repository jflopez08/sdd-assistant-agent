# PowerShell QA Quick Reference Details

Extracted command snippets, AST checks, `PSScriptAnalyzer` invocations, `Pester` v5 configurations, strict-mode headers, and cross-platform idioms for `qa-powershell`. See [`../SKILL.md`](../SKILL.md) for the main workflow and mandatory rules.

## Contents

- [AST Syntax Checking](#ast-syntax-checking)
- [Manifest Validation (`*.psd1`)](#manifest-validation-psd1)
- [`PSScriptAnalyzer` Commands](#psscriptanalyzer-commands)
- [`Pester` v5 Commands](#pester-v5-commands)
- [Strict-Mode Boilerplate](#strict-mode-boilerplate)
- [Cross-Platform Compatibility Snippets](#cross-platform-compatibility-snippets)

---

## AST Syntax Checking

Recursive syntax check across `.ps1`, `.psm1`, and `.psd1` files without executing code:

```powershell
$files = Get-ChildItem -Path . -Include '*.ps1', '*.psm1', '*.psd1' -Recurse -File |
    Where-Object { $_.FullName -notmatch '[\\/](\.git|node_modules)[\\/]' }

$failed = $false
foreach ($file in $files) {
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile(
        $file.FullName,
        [ref]$tokens,
        [ref]$errors
    )
    foreach ($err in $errors) {
        Write-Host ("[FAIL] {0}:{1}:{2} {3}" -f $file.FullName, $err.Extent.StartLineNumber, $err.Extent.StartColumnNumber, $err.Message)
        $failed = $true
    }
}
if ($failed) { exit 1 }
```

---

## Manifest Validation (`*.psd1`)

For module manifests (`*.psd1`), validate structure safely with `Test-ModuleManifest` (for module manifests) or `Import-PowerShellDataFile` (for pure data files):

```powershell
$data = Import-PowerShellDataFile -Path ./config.psd1
Test-ModuleManifest -Path ./src/MyModule.psd1
```

---

## `PSScriptAnalyzer` Commands

```powershell
# Lint with project settings
Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1 -Severity Warning,Error

# Lint a single file
Invoke-ScriptAnalyzer -Path ./src/MyScript.ps1 -Severity Warning,Error

# Format check (read-only)
$src = Get-Content -LiteralPath ./src/MyScript.ps1 -Raw
$fmt = Invoke-Formatter -ScriptDefinition $src -Settings ./PSScriptAnalyzerSettings.psd1
$src -ceq $fmt

# Inspect available built-in rules
Get-ScriptAnalyzerRule | Select-Object RuleName, Severity
```

---

## `Pester` v5 Commands

```powershell
# Minimal Pester v5 run with non-zero exit on failure
$config = New-PesterConfiguration
$config.Run.Path = './tests'
$config.Run.Exit = $true
$config.Output.Verbosity = 'Detailed'
Invoke-Pester -Configuration $config

# Filter by tag
$config.Filter.Tag = @('Unit')
$config.Filter.ExcludeTag = @('Integration')
Invoke-Pester -Configuration $config

# Enable JaCoCo code coverage report
$config.CodeCoverage.Enabled = $true
$config.CodeCoverage.Path = './src/**/*.ps1'
$config.CodeCoverage.OutputFormat = 'JaCoCo'
$config.CodeCoverage.OutputPath = './coverage.xml'
Invoke-Pester -Configuration $config
```

---

## Strict-Mode Boilerplate

Standard header for production scripts:

```powershell
#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$TargetPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
```

---

## Cross-Platform Compatibility Snippets

### Safe OS detection (PS 5.1 and PS 7+)

```powershell
$IsRunningWindows = if ($PSVersionTable.PSVersion.Major -ge 6) {
    $IsWindows
} else {
    $true
}
```

### Safe UTF-8 file write without BOM

```powershell
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText($outputPath, $content, $utf8NoBom)
```

### Cross-platform path joining

```powershell
$configPath = Join-Path -Path $PSScriptRoot -ChildPath 'config'
$settingsFile = Join-Path -Path $configPath -ChildPath 'settings.json'
```

> Using nested `Join-Path` calls avoids the PS 7-only `-AdditionalChildPath` parameter when Windows PowerShell 5.1 compatibility is required.
