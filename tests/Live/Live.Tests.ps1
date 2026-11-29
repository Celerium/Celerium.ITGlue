<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Live.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Optional read-only integration tests against the real ITGlue API

.DESCRIPTION
    Pester tests that make real GET requests against the ITGlue API

    These tests are tagged with 'Live' and are excluded by default. They are skipped unless
    the following environment variables are set:

        ITGLUE_API_KEY           An ITGlue API key (an API key without password access is recommended)
        ITGLUE_BASE_URI          Optional, by default https://api.itglue.com is used

    Every request is a read-only GET request, no write function is ever called. Tests that need
    data (an organization) are skipped when the account does not have any. The tests make about 12 requests

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    .\build\Invoke-PesterTests.ps1 -Version 2.0.0 -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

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

BeforeDiscovery {
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $LiveConfigured     = [bool]$env:ITGLUE_API_KEY
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if ($env:ITGLUE_API_KEY) {

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment
        if (-not $env:ITGLUE_BASE_URI) { Add-ITGlueBaseURI }

        # Data used by the tests that need an existing item, $null when the account does not have any
        $FirstOrganization = Get-ITGlueOrganization -PageSize 1 | Select-Object -First 1

    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') -Skip:(-not $LiveConfigured) {

    Context "Authentication" {

        It "Test-ITGlueAPIKey returns a 200 status code" {
            (Test-ITGlueAPIKey).StatusCode | Should -Be 200
        }

        It "Rejects an invalid API key with a 401 status code" {
            $Saved = Get-ITGlueAPIKey
            try {
                Add-ITGlueAPIKey -ApiKey 'invalid'
                { Get-ITGlueOrganizationStatus -PageSize 1 -WarningAction SilentlyContinue } | Should -Throw '*401*'
            }
            finally { Add-ITGlueAPIKey -ApiKeySecureString $Saved }
        }

    }

    Context "Organizations" {

        It "Get-ITGlueOrganization returns the requested page size" {
            $Organizations = @(Get-ITGlueOrganization -PageSize 2)
            $Organizations.Count | Should -BeLessOrEqual 2
            if ($Organizations.Count) {
                $Organizations[0].id | Should -Not -BeNullOrEmpty
                $Organizations[0].type | Should -Be 'organizations'
            }
        }

        It "Get-ITGlueOrganization -Raw returns the JSON:API meta data & links" {
            $Response = Get-ITGlueOrganization -PageSize 1 -Raw
            $Response.PSObject.Properties.Name | Should -Contain 'data'
            $Response.PSObject.Properties.Name | Should -Contain 'meta'
            $Response.meta.'total-count' | Should -Not -BeNullOrEmpty
        }

        It "Get-ITGlueOrganization gets a single organization & filters by name" {
            if (-not $FirstOrganization) { Set-ItResult -Skipped -Because 'the account does not have an organization'; return }
            (Get-ITGlueOrganization -Id $FirstOrganization.id).id | Should -Be $FirstOrganization.id
            @(Get-ITGlueOrganization -FilterName $FirstOrganization.attributes.name -PageSize 5).id | Should -Contain $FirstOrganization.id
        }

        It "Get-ITGlueConfiguration lists the configurations of an organization" {
            if (-not $FirstOrganization) { Set-ItResult -Skipped -Because 'the account does not have an organization'; return }
            { Get-ITGlueConfiguration -OrganizationId $FirstOrganization.id -PageSize 1 -Sort '-id' } | Should -Not -Throw
        }

    }

    Context "Paging" {

        It "Get-ITGlueOrganizationStatus -AllResults returns every item" {
            $Total = [int](Get-ITGlueOrganizationStatus -PageSize 1 -Raw).meta.'total-count'
            if ($Total -gt 20) { Set-ItResult -Skipped -Because 'the account has more than 20 organization statuses, the test keeps the number of requests small'; return }

            $All = @(Get-ITGlueOrganizationStatus -AllResults -PageSize 2)
            $All.Count | Should -Be $Total
            @($All.id | Select-Object -Unique).Count | Should -Be $Total
        }

    }

}
