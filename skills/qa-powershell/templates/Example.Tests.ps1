#Requires -Version 5.1

<#
.SYNOPSIS
    Example Pester v5 unit test scaffold.
.NOTES
    Requires Pester 5.x (New-PesterConfiguration / Invoke-Pester).
#>

BeforeAll {
    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'

    # Dot-source the target script or import the module under test.
    # Example:
    # . "$PSScriptRoot/../src/Public/Get-ExampleItem.ps1"
    function Get-ExampleItem {
        [CmdletBinding()]
        param(
            [Parameter(Mandatory)]
            [ValidateNotNullOrEmpty()]
            [string]$Name,

            [Parameter()]
            [string]$ConfigPath
        )

        if ($ConfigPath) {
            if (-not (Test-Path -LiteralPath $ConfigPath)) {
                throw "Configuration file not found: $ConfigPath"
            }
            $content = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
            return [PSCustomObject]@{
                Name   = $Name
                Source = $content.Source
            }
        }

        return Invoke-RestMethod -Uri "https://example.invalid/items/$Name"
    }
}

Describe 'Get-ExampleItem' {
    Context 'When fetching from a remote endpoint' {
        BeforeEach {
            Mock -CommandName Invoke-RestMethod -MockWith {
                [PSCustomObject]@{
                    Name   = 'Widget'
                    Source = 'Remote'
                }
            }
        }

        It 'Returns the mocked item and invokes Invoke-RestMethod once' {
            # Arrange
            $itemName = 'Widget'

            # Act
            $result = Get-ExampleItem -Name $itemName

            # Assert
            $result.Name | Should -Be 'Widget'
            $result.Source | Should -Be 'Remote'
            Should -Invoke -CommandName Invoke-RestMethod -Times 1 -Exactly -ParameterFilter {
                $Uri -eq 'https://example.invalid/items/Widget'
            }
        }
    }

    Context 'When reading from a configuration file' {
        It 'Loads the source from TestDrive without touching real files' {
            # Arrange
            $configFile = Join-Path -Path $TestDrive -ChildPath 'config.json'
            @{ Source = 'LocalFile' } | ConvertTo-Json | Set-Content -LiteralPath $configFile -Encoding UTF8

            # Act
            $result = Get-ExampleItem -Name 'Gadget' -ConfigPath $configFile

            # Assert
            $result.Name | Should -Be 'Gadget'
            $result.Source | Should -Be 'LocalFile'
        }

        It 'Throws when the configuration file does not exist' {
            # Arrange
            $missingPath = Join-Path -Path $TestDrive -ChildPath 'missing.json'

            # Act & Assert
            { Get-ExampleItem -Name 'Gadget' -ConfigPath $missingPath } |
                Should -Throw '*Configuration file not found*'
        }
    }

    Context 'When given parametrized names' {
        It 'Queries the expected endpoint for <Name>' -ForEach @(
            @{ Name = 'alpha'; ExpectedUri = 'https://example.invalid/items/alpha' }
            @{ Name = 'beta';  ExpectedUri = 'https://example.invalid/items/beta'  }
        ) {
            # Arrange
            Mock -CommandName Invoke-RestMethod -MockWith {
                [PSCustomObject]@{ Name = $Name; Source = 'Remote' }
            }

            # Act
            $result = Get-ExampleItem -Name $Name

            # Assert
            $result.Name | Should -Be $Name
            Should -Invoke -CommandName Invoke-RestMethod -Times 1 -Exactly -ParameterFilter {
                $Uri -eq $ExpectedUri
            }
        }
    }
}
