<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-ITGlueBaseURI.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-ITGlueBaseURI, Get-ITGlueBaseURI, & Remove-ITGlueBaseURI functions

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

Describe "Testing the base uri functions with [ $PesterTestName ]" -Tag @('baseUri') {

    BeforeEach {
        Remove-ITGlueBaseURI -WarningAction SilentlyContinue
    }

    Context "[ Add-ITGlueBaseURI ] testing function" {

        It "Should have an alias of [ Set-ITGlueBaseURI ]" {
            Get-Alias -Name Set-ITGlueBaseURI | Should -Not -BeNullOrEmpty
        }

        It "Uses https://api.itglue.com by default" {
            Add-ITGlueBaseURI
            Get-ITGlueBaseURI | Should -Be 'https://api.itglue.com'
        }

        It "Uses the <DataCenter> data center" -ForEach @(
            @{ DataCenter = 'US'; Uri = 'https://api.itglue.com' }
            @{ DataCenter = 'EU'; Uri = 'https://api.eu.itglue.com' }
            @{ DataCenter = 'AU'; Uri = 'https://api.au.itglue.com' }
        ) {
            Add-ITGlueBaseURI -DataCenter $DataCenter
            Get-ITGlueBaseURI | Should -Be $Uri
        }

        It "Sets the base uri" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Get-ITGlueBaseURI | Should -Be 'https://api.example.org'
        }

        It "Should accept a value from the pipeline" {
            'https://api.example.org' | Add-ITGlueBaseURI
            Get-ITGlueBaseURI | Should -Be 'https://api.example.org'
        }

        It "Removes a trailing slash" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org/'
            Get-ITGlueBaseURI | Should -Be 'https://api.example.org'
        }

        It "Keeps the path of a gateway but removes the query string" {
            Add-ITGlueBaseURI -BaseURI 'https://gateway.example.org/itglue/?a=1'
            Get-ITGlueBaseURI | Should -Be 'https://gateway.example.org/itglue'
        }

        It "Rejects an invalid uri <_>" -ForEach 'http://api.example.org', 'api.example.org', 'ftp://api.example.org', 'not a uri' {
            { Add-ITGlueBaseURI -BaseURI $_ } | Should -Throw '*not valid*'
            Get-ITGlueBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

    Context "[ Get-ITGlueBaseURI ] testing function" {

        It "Warns when the base uri is not set" {
            Get-ITGlueBaseURI -WarningVariable uriWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $UriWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns the base uri" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Get-ITGlueBaseURI | Should -Be 'https://api.example.org'
        }

    }

    Context "[ Remove-ITGlueBaseURI ] testing function" {

        It "Removes the base uri" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Remove-ITGlueBaseURI
            Get-ITGlueBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-ITGlueBaseURI -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Remove-ITGlueBaseURI -WhatIf
            Get-ITGlueBaseURI | Should -Be 'https://api.example.org'
        }

    }

}
