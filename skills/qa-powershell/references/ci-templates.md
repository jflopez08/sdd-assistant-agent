# PowerShell CI/CD Templates

Ready-to-adapt CI/CD pipelines and pre-commit hooks for PowerShell projects running AST syntax checks, `PSScriptAnalyzer`, and `Pester` v5.

## Contents

- [GitHub Actions (Cross-Platform Matrix)](#github-actions-cross-platform-matrix)
- [GitLab CI](#gitlab-ci)
- [Azure Pipelines](#azure-pipelines)
- [Pre-Commit Hook](#pre-commit-hook)

---

## GitHub Actions (Cross-Platform Matrix)

```yaml
name: PowerShell QA

on:
  pull_request:
  push:
    branches: [main]

jobs:
  qa:
    name: QA (${{ matrix.os }})
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-latest, windows-latest]

    steps:
      - uses: actions/checkout@v4

      - name: Install QA modules
        shell: pwsh
        run: |
          Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
          Install-Module -Name PSScriptAnalyzer -Scope CurrentUser -Force
          Install-Module -Name Pester -MinimumVersion 5.0.0 -Scope CurrentUser -Force -SkipPublisherCheck

      - name: AST syntax check
        shell: pwsh
        run: |
          $files = Get-ChildItem -Path . -Include '*.ps1', '*.psm1', '*.psd1' -Recurse -File |
              Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }
          $hasErrors = $false
          foreach ($file in $files) {
              $tokens = $null; $errors = $null
              $null = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
              foreach ($err in $errors) {
                  Write-Error "$($file.FullName):$($err.Extent.StartLineNumber):$($err.Extent.StartColumnNumber) $($err.Message)"
                  $hasErrors = $true
              }
          }
          if ($hasErrors) { exit 1 }

      - name: PSScriptAnalyzer lint
        shell: pwsh
        run: |
          $params = @{ Path = '.'; Recurse = $true; Severity = @('Warning', 'Error') }
          if (Test-Path './PSScriptAnalyzerSettings.psd1') {
              $params.Settings = './PSScriptAnalyzerSettings.psd1'
          }
          $findings = Invoke-ScriptAnalyzer @params
          if ($findings) {
              $findings | Format-Table -AutoSize
              exit 1
          }

      - name: Pester v5 tests
        shell: pwsh
        run: |
          $config = New-PesterConfiguration
          $config.Run.Path = './tests'
          $config.Run.Exit = $true
          $config.Output.Verbosity = 'Normal'
          $config.TestResult.Enabled = $true
          $config.TestResult.OutputPath = './pester-results.xml'
          Invoke-Pester -Configuration $config
```

To also verify **Windows PowerShell 5.1**, add a separate Windows job using `shell: powershell` for syntax and Pester execution.

---

## GitLab CI

```yaml
stages:
  - qa

powershell-qa:
  stage: qa
  image: mcr.microsoft.com/powershell:latest
  before_script:
    - pwsh -NoProfile -NonInteractive -Command "Install-Module PSScriptAnalyzer -Scope CurrentUser -Force; Install-Module Pester -MinimumVersion 5.0.0 -Scope CurrentUser -Force"
  script:
    - bash skills/qa-powershell/scripts/run_checks.sh --project-dir . --scope all
```

---

## Azure Pipelines

```yaml
trigger:
  - main

strategy:
  matrix:
    linux:
      vmImage: 'ubuntu-latest'
    windows:
      vmImage: 'windows-latest'

pool:
  vmImage: $(vmImage)

steps:
  - pwsh: |
      Install-Module -Name PSScriptAnalyzer -Scope CurrentUser -Force
      Install-Module -Name Pester -MinimumVersion 5.0.0 -Scope CurrentUser -Force -SkipPublisherCheck
    displayName: 'Install PSScriptAnalyzer and Pester v5'

  - pwsh: |
      $files = Get-ChildItem -Recurse -Include '*.ps1','*.psm1','*.psd1' -File
      $errorsFound = $false
      foreach ($f in $files) {
          $t = $null; $e = $null
          $null = [System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$t, [ref]$e)
          if ($e.Count -gt 0) { $e | Out-String | Write-Error; $errorsFound = $true }
      }
      if ($errorsFound) { exit 1 }
    displayName: 'AST syntax validation'

  - pwsh: |
      $findings = Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1 -Severity Warning,Error
      if ($findings) { $findings | Format-Table -AutoSize; exit 1 }
    displayName: 'PSScriptAnalyzer'

  - pwsh: |
      $cfg = New-PesterConfiguration
      $cfg.Run.Path = './tests'
      $cfg.Run.Exit = $true
      $cfg.TestResult.Enabled = $true
      $cfg.TestResult.OutputFormat = 'NUnitXml'
      $cfg.TestResult.OutputPath = '$(Agent.TempDirectory)/pester.xml'
      Invoke-Pester -Configuration $cfg
    displayName: 'Pester v5 unit tests'

  - task: PublishTestResults@2
    condition: always()
    inputs:
      testResultsFormat: 'NUnit'
      testResultsFiles: '$(Agent.TempDirectory)/pester.xml'
```

---

## Pre-Commit Hook

Use the bundled read-only runner in `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: local
    hooks:
      - id: powershell-qa-syntax
        name: PowerShell AST syntax check
        entry: bash skills/qa-powershell/scripts/run_checks.sh --project-dir . --scope syntax
        language: system
        files: '\.(ps1|psm1|psd1)$'
        pass_filenames: false

      - id: powershell-qa-lint
        name: PSScriptAnalyzer lint
        entry: bash skills/qa-powershell/scripts/run_checks.sh --project-dir . --scope lint
        language: system
        files: '\.(ps1|psm1|psd1)$'
        pass_filenames: false
```

Install with `pip install pre-commit && pre-commit install`.
