<#
.NOTES
    Copyright 1990-2025 Celerium

    NAME: ConvertTo-ITGlueQueryString.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the ConvertTo-ITGlueQueryString function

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

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] query string conversion" {

        It "Returns an empty string when there are no parameters" {
            ConvertTo-ITGlueQueryString -UriFilter @{} | Should -BeExactly ''
            ConvertTo-ITGlueQueryString | Should -BeExactly ''
        }

        It "Returns sorted key value pairs" {
            ConvertTo-ITGlueQueryString -UriFilter @{ limit = 10; accountIds = '123' } | Should -BeExactly 'accountIds=123&limit=10'
        }

        It "Skips null values" {
            ConvertTo-ITGlueQueryString -UriFilter @{ limit = 10; name = $null } | Should -BeExactly 'limit=10'
        }

        It "Sends arrays as comma separated lists" {
            ConvertTo-ITGlueQueryString -UriFilter @{ ids = 1, 2, 3 } | Should -BeExactly 'ids=1,2,3'
        }

        It "Keeps the square brackets of JSON:API keys" {
            ConvertTo-ITGlueQueryString -UriFilter @{ 'filter[organization_id]' = 5; 'page[size]' = 10; 'filter[range][my_glue_account_id]' = '1,2' } |
                Should -BeExactly 'filter[organization_id]=5&filter[range][my_glue_account_id]=1%2C2&page[size]=10'
        }

        It "Sends a switch as a lowercase value" {
            ConvertTo-ITGlueQueryString -UriFilter @{ 'show_password' = [switch]$true } | Should -BeExactly 'show_password=true'
        }

        It "Sends booleans as lowercase values" {
            ConvertTo-ITGlueQueryString -UriFilter @{ countOnly = $true; isDefault = $false } | Should -BeExactly 'countOnly=true&isDefault=false'
        }

        It "Converts dates to UTC" {
            $Date = [datetime]::new(2025, 1, 2, 3, 4, 5, [System.DateTimeKind]::Utc)
            ConvertTo-ITGlueQueryString -UriFilter @{ createdAt = $Date } | Should -BeExactly 'createdAt=2025-01-02T03%3A04%3A05.000Z'
        }

        It "Url encodes values" {
            ConvertTo-ITGlueQueryString -UriFilter @{ name = 'Celerium Stuff & Co/Lab' } | Should -BeExactly 'name=Celerium%20Stuff%20%26%20Co%2FLab'
        }

        It "Does not add quotes to string values" {
            ConvertTo-ITGlueQueryString -UriFilter @{ siteIds = [string[]]'1234567890123456789' } | Should -BeExactly 'siteIds=1234567890123456789'
        }

        It "Sends hashtables as compressed JSON" {
            ConvertTo-ITGlueQueryString -UriFilter @{ filter = @{ a = 1 } } | Should -BeExactly 'filter=%7B%22a%22%3A1%7D'
        }

        It "Uses the invariant culture for numbers" {
            ConvertTo-ITGlueQueryString -UriFilter @{ ratio = 1.5 } | Should -BeExactly 'ratio=1.5'
        }

    }

}
