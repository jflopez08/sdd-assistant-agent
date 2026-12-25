# PowerShell Testing Patterns (Pester v5)

Reference guide for writing fast, isolated, and cross-platform unit and integration tests using **Pester v5**.

## Contents

- [Pester v5 Lifecycle and Discovery Rules](#pester-v5-lifecycle-and-discovery-rules)
- [Describe, Context, It, and AAA Structure](#describe-context-it-and-aaa-structure)
- [Parametrized Tests with `-ForEach` and `-TestCases`](#parametrized-tests-with--foreach-and--testcases)
- [Mocking External Cmdlets and Parameter Filters](#mocking-external-cmdlets-and-parameter-filters)
- [Testing Private Module Functions with `InModuleScope`](#testing-private-module-functions-with-inmodulescope)
- [Isolating Filesystem Operations with `TestDrive:`](#isolating-filesystem-operations-with-testdrive)
- [Testing Errors, Exceptions, and Strict Mode](#testing-errors-exceptions-and-strict-mode)
- [Code Coverage with `New-PesterConfiguration`](#code-coverage-with-new-pesterconfiguration)

---

## Pester v5 Lifecycle and Discovery Rules

Pester v5 runs in two phases: **Discovery** and **Run**.

- Place module imports, dot-sourcing, and test-wide helpers inside `BeforeAll { ... }` — never at the script root or bare inside `Describe`/`Context`.
- Place per-test setup inside `BeforeEach { ... }` and cleanup inside `AfterEach { ... }`.
- Data passed to `-ForEach` must be available during Discovery (use `BeforeDiscovery { ... }` when computing dynamic test cases).

```powershell
BeforeDiscovery {
    $envCases = @(
        @{ Name = 'dev';  ExpectedPort = 8080 }
        @{ Name = 'prod'; ExpectedPort = 443  }
    )
}

BeforeAll {
    . "$PSScriptRoot/../src/Get-ServicePort.ps1"
}

Describe 'Get-ServicePort' {
    It 'Returns <ExpectedPort> for <Name>' -ForEach $envCases {
        Get-ServicePort -Environment $Name | Should -Be $ExpectedPort
    }
}
```

---

## Describe, Context, It, and AAA Structure

Structure each `It` block around **Arrange**, **Act**, and **Assert** with one clear behavior per test:

```powershell
Describe 'ConvertTo-NormalizedTag' {
    Context 'When input contains mixed case and whitespace' {
        It 'Trims whitespace and returns lowercase' {
            # Arrange
            $raw = '  Release-V1  '

            # Act
            $result = ConvertTo-NormalizedTag -Tag $raw

            # Assert
            $result | Should -Be 'release-v1'
        }
    }
}
```

Common Pester v5 `Should` assertions:

| Assertion | Meaning |
|-----------|---------|
| `Should -Be 'expected'` | Case-insensitive equality (`-BeExactly` for case-sensitive) |
| `Should -BeTrue` / `Should -BeFalse` | Boolean check |
| `Should -BeNullOrEmpty` | Null, empty string, or empty collection |
| `Should -HaveCount 3` | Exact collection length |
| `Should -Contain 'item'` | Collection membership |
| `Should -Match '^v\d+\.\d+$'` | Regex match |
| `Should -Throw '*message*'` | Script block throws matching error |
| `Should -Invoke Cmdlet -Times 1 -Exactly` | Verifies mock invocation count |

---

## Parametrized Tests with `-ForEach` and `-TestCases`

Use `-ForEach` on `Describe`, `Context`, or `It` in Pester v5 (preferred over legacy `-TestCases` for readability; variables in the hashtable are automatically bound inside the block):

```powershell
Describe 'Test-SemVer' {
    It 'Returns <Expected> for version string "<InputVersion>"' -ForEach @(
        @{ InputVersion = '1.2.3';        Expected = $true  }
        @{ InputVersion = '0.0.1-alpha';  Expected = $true  }
        @{ InputVersion = 'v1.2.3';       Expected = $false }
        @{ InputVersion = 'not-a-semver'; Expected = $false }
    ) {
        Test-SemVer -Version $InputVersion | Should -Be $Expected
    }
}
```

---

## Mocking External Cmdlets and Parameter Filters

Mock network, cloud CLI, registry, and filesystem-mutating cmdlets so unit tests stay deterministic and side-effect-free:

```powershell
Describe 'Publish-ReleaseNote' {
    BeforeEach {
        Mock -CommandName Invoke-RestMethod -MockWith {
            [PSCustomObject]@{ Status = 'Created'; Id = 99 }
        }
    }

    It 'Posts JSON payload to the expected URL' {
        # Act
        $response = Publish-ReleaseNote -Uri 'https://example.invalid/releases' -Body 'v1.2.3'

        # Assert
        $response.Id | Should -Be 99
        Should -Invoke -CommandName Invoke-RestMethod -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'Post' -and $Uri -eq 'https://example.invalid/releases'
        }
    }
}
```

Key mocking tips:
- Scope mocks to `BeforeEach` or `It` when different tests need different behavior.
- Use `-Verifiable` with `Should -InvokeVerifiable` when verifying multiple cooperating mocks.
- Never let a unit test call live HTTP endpoints or mutate real host resources.

---

## Testing Private Module Functions with `InModuleScope`

When testing a PowerShell module (`.psm1` + `.psd1`), import the module in `BeforeAll` and use `InModuleScope` only for internal helpers that are not exported:

```powershell
BeforeAll {
    Import-Module "$PSScriptRoot/../src/MyModule.psd1" -Force
}

Describe 'Internal helpers' {
    It 'Formats cache keys deterministically' {
        InModuleScope -ModuleName 'MyModule' {
            $key = Format-CacheKey -Namespace 'users' -Id 42
            $key | Should -Be 'users:42'
        }
    }
}
```

Note: When mocking commands called **inside** a module, pass `-ModuleName 'MyModule'` to both `Mock` and `Should -Invoke`.

---

## Isolating Filesystem Operations with `TestDrive:`

Use Pester's built-in `TestDrive:` temporary directory for file read/write tests so the workspace stays clean and tests work identically on Linux, macOS, and Windows:

```powershell
It 'Reads settings from a JSON file' {
    $file = Join-Path -Path $TestDrive -ChildPath 'settings.json'
    @{ Retries = 3 } | ConvertTo-Json | Set-Content -LiteralPath $file -Encoding UTF8

    $settings = Read-AppSettings -Path $file

    $settings.Retries | Should -Be 3
}
```

Use `$TestDrive` with `Join-Path` rather than hardcoded `/tmp` or `C:\Temp` paths.

---

## Testing Errors, Exceptions, and Strict Mode

Always test error paths and verify that scripts fail cleanly under `Set-StrictMode -Version Latest` and `$ErrorActionPreference = 'Stop'`:

```powershell
It 'Throws when required token is empty' {
    { Connect-Service -Token '' } | Should -Throw '*Cannot validate argument*'
}

It 'Throws terminating error when input file is missing' {
    $missing = Join-Path -Path $TestDrive -ChildPath 'does-not-exist.json'
    { Read-AppSettings -Path $missing } | Should -Throw '*not found*'
}
```

---

## Code Coverage with `New-PesterConfiguration`

Enable coverage reporting in CI via `New-PesterConfiguration`:

```powershell
$config = New-PesterConfiguration
$config.Run.Path = './tests'
$config.Run.Exit = $true
$config.Output.Verbosity = 'Normal'
$config.CodeCoverage.Enabled = $true
$config.CodeCoverage.Path = './src/**/*.ps1'
$config.CodeCoverage.OutputFormat = 'JaCoCo'
$config.CodeCoverage.OutputPath = './coverage.xml'
$config.CodeCoverage.CoveragePercentTarget = 80
Invoke-Pester -Configuration $config
```
