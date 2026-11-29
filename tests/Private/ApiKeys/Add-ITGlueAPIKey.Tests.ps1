<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-ITGlueAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-ITGlueAPIKey, Get-ITGlueAPIKey, & Remove-ITGlueAPIKey functions

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.ITGlue',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing the API key functions with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Remove-ITGlueAPIKey -WarningAction SilentlyContinue
    }

    Context "[ Add-ITGlueAPIKey ] testing function" {

        It "Should have an alias of [ Set-ITGlueAPIKey ]" {
            Get-Alias -Name Set-ITGlueAPIKey | Should -Not -BeNullOrEmpty
        }

        It "Stores the API key as a SecureString" {
            Add-ITGlueAPIKey -ApiKey 'key123'
            Get-ITGlueAPIKey | Should -BeOfType [System.Security.SecureString]
            Get-ITGlueAPIKey -AsPlainText | Should -BeExactly 'key123'
        }

        It "Should accept the API key from the pipeline" {
            'key123' | Add-ITGlueAPIKey
            Get-ITGlueAPIKey -AsPlainText | Should -Be 'key123'
        }

        It "Should accept the API key by position" {
            Add-ITGlueAPIKey 'key123'
            Get-ITGlueAPIKey -AsPlainText | Should -Be 'key123'
        }

        It "Should accept a SecureString API key" {
            $Secure = ConvertTo-SecureString 'secure123' -AsPlainText -Force
            Add-ITGlueAPIKey -ApiKeySecureString $Secure
            Get-ITGlueAPIKey -AsPlainText | Should -Be 'secure123'
        }

        It "Prompts for the API key when none is provided" {
            Mock Read-Host -ModuleName $ModuleName { ConvertTo-SecureString 'prompted' -AsPlainText -Force }
            Add-ITGlueAPIKey
            Get-ITGlueAPIKey -AsPlainText | Should -Be 'prompted'
            Should -Invoke Read-Host -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Replaces an existing API key" {
            Add-ITGlueAPIKey -ApiKey 'first'
            Add-ITGlueAPIKey -ApiKey 'second'
            Get-ITGlueAPIKey -AsPlainText | Should -Be 'second'
        }

    }

    Context "[ Get-ITGlueAPIKey ] testing function" {

        It "Warns when no API key is set" {
            Get-ITGlueAPIKey -WarningVariable KeyWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $KeyWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns the API key as a SecureString by default" {
            Add-ITGlueAPIKey -ApiKey 'key123'
            Get-ITGlueAPIKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Returns plain text with -AsPlainText" {
            Add-ITGlueAPIKey -ApiKey 'key123'
            Get-ITGlueAPIKey -AsPlainText | Should -BeExactly 'key123'
        }

    }

    Context "[ Remove-ITGlueAPIKey ] testing function" {

        It "Removes the API key" {
            Add-ITGlueAPIKey -ApiKey 'key123'
            Remove-ITGlueAPIKey
            Get-ITGlueAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name ITGlueModuleApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-ITGlueAPIKey -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-ITGlueAPIKey -ApiKey 'key123'
            Remove-ITGlueAPIKey -WhatIf
            Get-ITGlueAPIKey -AsPlainText | Should -Be 'key123'
        }

    }

}
