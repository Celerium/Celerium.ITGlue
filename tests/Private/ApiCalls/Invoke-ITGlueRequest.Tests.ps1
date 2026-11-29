<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ITGlueRequest.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Invoke-ITGlueRequest function

.DESCRIPTION
    Pester tests for the Invoke-ITGlueRequest function

    No real API calls are made, Invoke-WebRequest is mocked in every test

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
    Add-FakeHttpException

    Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
    Add-ITGlueAPIKey -ApiKey 'test-api-key'

    function New-FakeResponse {
        param ([string]$Content, [string]$ContentType = 'application/vnd.api+json; charset=utf-8')
        [PSCustomObject]@{
            StatusCode          = 200
            Headers             = @{ 'Content-Type' = $ContentType }
            RawContentStream    = [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes($Content))
        }
    }

    function New-PagedResponse {
        # Creates a JSON:API paged response such as the /organizations endpoint returns
        param ([int]$Page, [int]$TotalPages, [switch]$Included)
        $Body = [ordered]@{
            data    = @( @{ id = "$Page-a"; type = 'organizations' }, @{ id = "$Page-b"; type = 'organizations' } )
            meta    = [ordered]@{
                'current-page'  = $Page
                'next-page'     = if ($Page -lt $TotalPages) { $Page + 1 } else { $null }
                'prev-page'     = if ($Page -gt 1) { $Page - 1 } else { $null }
                'total-pages'   = $TotalPages
                'total-count'   = $TotalPages * 2
            }
            links   = @{ self = "https://api.example.org/organizations?page[number]=$Page" }
        }
        if ($Included) { $Body['included'] = @( @{ id = "inc-$Page"; type = 'passwords' } ) }
        New-FakeResponse -Content ($Body | ConvertTo-Json -Depth 5 -Compress)
    }

    function ConvertFrom-Body {
        param ($Body)
        if ($Body -is [byte[]]) { return [System.Text.Encoding]::UTF8.GetString($Body) }
        return "$Body"
    }

    Mock Start-Sleep -ModuleName $ModuleName {}

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] write requests" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"data":{"id":"1","type":"organizations"}}' }
        }

        It "Exposes every method" {
            $Attribute = (Get-Command Invoke-ITGlueRequest).Parameters['Method'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] }
            $Attribute.ValidValues | Should -Be @('GET', 'POST', 'PUT', 'PATCH', 'DELETE')
        }

        It "Sends the [ <_> ] method with the JSON:API body & query string" -ForEach 'POST', 'PATCH', 'DELETE' {
            Invoke-ITGlueRequest -Method $_ -ResourceURI '/organizations/1' -UriFilter @{ 'filter[id]' = 5 } -Data @{ type = 'organizations' } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $_ -and "$Uri" -eq 'https://api.example.org/organizations/1?filter[id]=5' -and
                (ConvertFrom-Body $Body) -eq '{"data":{"type":"organizations"}}' -and $ContentType -like 'application/vnd.api+json*'
            }
        }

        It "Sends an object that already has a data property as is" {
            Invoke-ITGlueRequest -Method PATCH -ResourceURI '/organizations' -Data @{ data = @( @{ type = 'organizations' } ) } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (ConvertFrom-Body $Body) -eq '{"data":[{"type":"organizations"}]}' }
        }

        It "Sends an array as the data property" {
            Invoke-ITGlueRequest -Method DELETE -ResourceURI '/organizations' -Data @( @{ type = 'organizations' } ) > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (ConvertFrom-Body $Body) -eq '{"data":[{"type":"organizations"}]}' }
        }

        It "Sends a JSON string body as is" {
            Invoke-ITGlueRequest -Method PATCH -ResourceURI '/organizations/1' -Data '{"data":{"x":[1,2]}}' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (ConvertFrom-Body $Body) -eq '{"data":{"x":[1,2]}}' }
        }

        It "Sends non ASCII characters as UTF-8" {
            Invoke-ITGlueRequest -Method PATCH -ResourceURI '/organizations/1' -Data @{ name = ('Caf' + [char]0x00E9) } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Body -is [byte[]] -and [System.Text.Encoding]::UTF8.GetString($Body) -eq ('{"data":{"name":"Caf' + [char]0x00E9 + '"}}')
            }
        }

        It "Never retries a write request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-ITGlueRequest -Method PATCH -ResourceURI '/organizations/1' -WarningAction SilentlyContinue } | Should -Throw '*503*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Ignores -AllResults for a write request" {
            Invoke-ITGlueRequest -Method PATCH -ResourceURI '/organizations/1' -AllResults > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"data":[]}' }
        }

        AfterEach {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey 'test-api-key'
        }

        It "Throws when the base uri or API key is not set" {
            Remove-ITGlueAPIKey
            { Invoke-ITGlueRequest -ResourceURI '/organizations' } | Should -Throw '*Add-ITGlueAPIKey*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Sends a GET request with the x-api-key header, the user agent, & the JSON:API query string" {
            Invoke-ITGlueRequest -ResourceURI '/organizations' -UriFilter @{ 'page[number]' = 2; 'page[size]' = 10; 'filter[name]' = 'a b' } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Uri.OriginalString -eq 'https://api.example.org/organizations?filter[name]=a%20b&page[number]=2&page[size]=10' -and
                $Headers['x-api-key'] -eq 'test-api-key' -and $UserAgent -match '^Celerium.ITGlue/'
            }
        }

        It "Adds a missing leading slash to the resource uri" {
            Invoke-ITGlueRequest -ResourceURI 'organizations' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/organizations' }
        }

        It "Sends additional headers but never overwrites the x-api-key header" {
            Invoke-ITGlueRequest -ResourceURI '/organizations' -Headers @{ 'X-Test' = '1'; 'x-api-key' = 'other' } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Headers['X-Test'] -eq '1' -and $Headers['x-api-key'] -eq 'test-api-key'
            }
        }

        It "Does not store the API key in the debug variable" {
            Invoke-ITGlueRequest -ResourceURI '/organizations' > $null
            $DebugValue = Get-Variable -Name 'Invoke_ITGlueRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Headers['x-api-key'] | Should -Be '*******'
            ($DebugValue.Headers.Values -join ' ') | Should -Not -Match 'test-api-key'
        }

    }

    Context "[ $CommandName ] response handling" {

        It "Returns the data of a JSON:API response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 1 -TotalPages 3 }
            $Result = Invoke-ITGlueRequest -ResourceURI '/organizations'
            @($Result).Count | Should -Be 2
            $Result[0].id | Should -Be '1-a'
        }

        It "Returns the data object of a single item response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"data":{"id":"5","type":"organizations","attributes":{"name":"Celerium"}}}' }
            $Result = Invoke-ITGlueRequest -ResourceURI '/organizations/5'
            $Result.id | Should -Be '5'
            $Result.attributes.name | Should -Be 'Celerium'
        }

        It "Returns the full response with -Raw" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 1 -TotalPages 3 -Included }
            $Result = Invoke-ITGlueRequest -ResourceURI '/organizations' -Raw
            $Result.meta.'total-pages' | Should -Be 3
            @($Result.data).Count | Should -Be 2
            @($Result.included).Count | Should -Be 1
        }

        It "Returns nothing for an empty data array" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"data":[],"meta":{"total-pages":0,"total-count":0}}' }
            Invoke-ITGlueRequest -ResourceURI '/organizations' | Should -BeNullOrEmpty
        }

        It "Returns an empty object for an empty response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '' }
            $Result = Invoke-ITGlueRequest -Method DELETE -ResourceURI '/organizations' -Data @()
            $Result | Should -BeOfType [System.Management.Automation.PSCustomObject]
        }

        It "Returns text responses as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content 'OK' -ContentType 'text/plain' }
            Invoke-ITGlueRequest -ResourceURI '/example' | Should -Be 'OK'
        }

        It "Decodes non ASCII characters as UTF-8" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content ('{"data":{"name":"Caf' + [char]0x00E9 + '"}}') -ContentType 'application/vnd.api+json' }
            (Invoke-ITGlueRequest -ResourceURI '/organizations/1').name | Should -Be ('Caf' + [char]0x00E9)
        }

    }

    Context "[ $CommandName ] paging" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Page = if ("$Uri" -match 'page\[number\]=(\d+)') { [int]$Matches[1] } else { 1 }
                New-PagedResponse -Page $Page -TotalPages 3 -Included
            }
        }

        It "Returns only the first page by default" {
            @(Invoke-ITGlueRequest -ResourceURI '/organizations').Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requests every page with -AllResults" {
            $Result = Invoke-ITGlueRequest -ResourceURI '/organizations' -UriFilter @{ 'page[size]' = 2 } -AllResults

            @($Result).Count | Should -Be 6
            $Result.id | Should -Be @('1-a', '1-b', '2-a', '2-b', '3-a', '3-b')
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
            foreach ($Page in 1..3) {
                Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq "https://api.example.org/organizations?page[number]=$Page&page[size]=2" }
            }
        }

        It "Starts at the page[number] query parameter" {
            @(Invoke-ITGlueRequest -ResourceURI '/organizations' -UriFilter @{ 'page[number]' = 2 } -AllResults).Count | Should -Be 4
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Returns every item, the included items, & the meta data with -AllResults -Raw" {
            $Result = Invoke-ITGlueRequest -ResourceURI '/organizations' -AllResults -Raw
            @($Result.data).Count | Should -Be 6
            @($Result.included).Count | Should -Be 3
            $Result.meta.'total-pages' | Should -Be 1
            $Result.meta.'total-count' | Should -Be 6
            $Result.meta.'next-page' | Should -BeNullOrEmpty
        }

        It "Stops when the next page is null" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"data":[{"id":"1"}],"meta":{"current-page":1,"next-page":null,"total-pages":5}}' }
            @(Invoke-ITGlueRequest -ResourceURI '/organizations' -AllResults).Count | Should -Be 1
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops when the response does not have meta data" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"data":[{"id":"1"},{"id":"2"}]}' }
            @(Invoke-ITGlueRequest -ResourceURI '/organizations' -AllResults).Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops when there are no pages" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"data":[],"meta":{"current-page":1,"next-page":null,"total-pages":0,"total-count":0}}' }
            Invoke-ITGlueRequest -ResourceURI '/organizations' -AllResults | Should -BeNullOrEmpty
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Does not retry a [ <Status> ] response" -ForEach @(
            @{ Status = 400; Message = '*400*' }
            @{ Status = 401; Message = '*401*Unauthorized*' }
            @{ Status = 403; Message = '*403*Forbidden*' }
            @{ Status = 404; Message = '*404*not found*' }
            @{ Status = 422; Message = '*422*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('failed')
                $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                throw $Ex
            }
            { Invoke-ITGlueRequest -ResourceURI '/organizations' -WarningAction SilentlyContinue } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Retries a [ <_> ] response & then succeeds" -ForEach 429, 502, 503, 504 {
            $Script:Attempt = 0
            $Status = $_
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('unavailable')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                    throw $Ex
                }
                New-FakeResponse -Content '{"data":{"id":"5"}}'
            }

            (Invoke-ITGlueRequest -ResourceURI '/organizations/5' -WarningAction SilentlyContinue).id | Should -Be '5'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops after the maximum number of retries" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-ITGlueRequest -ResourceURI '/organizations' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
        }

        It "Honors the Retry-After header when rate limited" {
            $Script:Attempt = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('rate limited')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = 429; Headers = @{ 'Retry-After' = '7' } }
                    throw $Ex
                }
                New-FakeResponse -Content '{"data":{"id":"5"}}'
            }

            Invoke-ITGlueRequest -ResourceURI '/organizations/5' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It "Uses the JSON:API error detail in the exception message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Unprocessable Entity')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 422; Headers = @{} }
                $Record = [System.Management.Automation.ErrorRecord]::new($Ex, 'Unprocessable', 'InvalidOperation', $null)
                $Record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"errors":[{"status":"422","title":"Unprocessable Entity","detail":"Name can not be blank"}]}')
                throw $Record
            }
            { Invoke-ITGlueRequest -Method PATCH -ResourceURI '/organizations/1' -Data @{} -WarningAction SilentlyContinue } | Should -Throw '*Name can not be blank*'
        }

    }

}
