<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-ITGlueSpec.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the build\Get-ITGlueSpec.ps1 script

.DESCRIPTION
    Pester tests for the Get-ITGlueSpec.ps1 script

    No online requests are made, small spec files are used with the -ReferencePath parameter. The tests run
    against a copy of the repository layout in the temp folder so the docs folder of the repository is never changed

.PARAMETER ModuleName
    The name of the local module to import

    Not used by these tests, the parameter exists because every test file receives the same data

.PARAMETER Version
    The version of the local module to import

    Not used by these tests

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Not used by these tests

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ModuleName = 'Celerium.ITGlue',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [string]$BuildTarget
)

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    # Get-ITGlueSpec.ps1 requires PowerShell 7+ so that the converted JSON file is identical on every platform
    $IsPowerShell7  = $PSVersionTable.PSVersion.Major -ge 7
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $BuildPath = Join-Path -Path (Get-TestRootPath) -ChildPath 'build'

    $RepoPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.ITGlue_GetSpecTest_$([guid]::NewGuid().ToString('N'))"
    New-Item -Path (Join-Path $RepoPath 'build'), (Join-Path $RepoPath 'docs') -ItemType Directory -Force > $null
    Copy-Item -Path (Join-Path $BuildPath 'Get-ITGlueSpec.ps1'), (Join-Path $BuildPath 'Compare-ITGlueSpec.ps1') -Destination (Join-Path $RepoPath 'build')

    $GetScript      = Join-Path -Path (Join-Path $RepoPath 'build') -ChildPath 'Get-ITGlueSpec.ps1'
    $CompareScript  = Join-Path -Path (Join-Path $RepoPath 'build') -ChildPath 'Compare-ITGlueSpec.ps1'
    $DocsPath       = Join-Path -Path $RepoPath -ChildPath 'docs'

    function New-SpecFile {
        # Creates a small spec file & returns its path
        param ([string]$Name, [string]$SpecVersion = '1.0.0', [string]$Extra = '')

        $Json = '{ "openapi": "3.0.0", "info": { "title": "REST API - Documentation", "version": "' + $SpecVersion + '" }, "paths": { "/organizations": { "get": { "summary": "Organizations' + $Extra + '" } } } }'
        $Path = Join-Path -Path $RepoPath -ChildPath $Name
        [System.IO.File]::WriteAllText($Path, $Json)
        return $Path
    }

}

AfterAll {
    if ($RepoPath -and (Test-Path -Path $RepoPath)) { Remove-Item -Path $RepoPath -Recurse -Force -ErrorAction SilentlyContinue }
}

Describe "Testing the [ Get-ITGlueSpec ] script with [ $PesterTestName ]" -Tag @('build') -Skip:(-not $IsPowerShell7) {

    Context "File name" {

        It "Saves the spec as {product}-{version}.json in the docs folder" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref1.json' -SpecVersion '1.0.0')
            $Result.Status | Should -Be 'Created'
            $Result.Path | Should -Be (Join-Path -Path $DocsPath -ChildPath 'ITGlue-1.0.0.json')
            $Result.Path | Should -Exist
            $Result.Endpoints | Should -Be 1
        }

        It "Uses the version of the spec in the file name" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref2.json' -SpecVersion '2.3.1')
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'ITGlue-2.3.1.json'
        }

        It "Uses a custom product name" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref3.json') -Product 'Example'
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'Example-1.0.0.json'
        }

        It "Replaces characters that are not safe in a file name" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref4.json' -SpecVersion '3.0/beta?') -Product 'Unsafe'
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'Unsafe-3.0_beta_.json'
        }

    }

    Context "Existing files" {

        It "Does not change a file that is identical" {
            $Reference = New-SpecFile -Name 'ref5.json' -SpecVersion '5.0.0'
            & $GetScript -ReferencePath $Reference > $null
            $Before = (Get-Item -Path (Join-Path $DocsPath 'ITGlue-5.0.0.json')).LastWriteTimeUtc

            $Result = & $GetScript -ReferencePath $Reference

            $Result.Status | Should -Be 'Unchanged'
            $Result.ArchivePath | Should -BeNullOrEmpty
            (Get-Item -Path $Result.Path).LastWriteTimeUtc | Should -Be $Before
        }

        It "Copies a different file with the same name to the archive before it is replaced" {
            & $GetScript -ReferencePath (New-SpecFile -Name 'ref6a.json' -SpecVersion '6.0.0') > $null
            $Original = (Get-FileHash -Path (Join-Path $DocsPath 'ITGlue-6.0.0.json')).Hash

            $New    = New-SpecFile -Name 'ref6b.json' -SpecVersion '6.0.0' -Extra ' changed'
            $Result = & $GetScript -ReferencePath $New

            $Result.Status | Should -Be 'Replaced'
            (Get-FileHash -Path $Result.Path).Hash | Should -Be (Get-FileHash -Path $New).Hash
            $Result.ArchivePath | Should -Exist
            (Get-FileHash -Path $Result.ArchivePath).Hash | Should -Be $Original
        }

        It "Does not write anything with -WhatIf" {
            $Reference = New-SpecFile -Name 'ref7.json' -SpecVersion '7.0.0'
            & $GetScript -ReferencePath $Reference -WhatIf > $null
            (Join-Path $DocsPath 'ITGlue-7.0.0.json') | Should -Not -Exist
        }

    }

    Context "Validation" {

        It "Throws when the reference file does not exist" {
            { & $GetScript -ReferencePath (Join-Path $RepoPath 'missing.json') } | Should -Throw '*not found*'
        }

        It "Throws when the file is not valid JSON" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'bad.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", ')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*not valid JSON*'
        }

        It "Throws when an HTML page is returned instead of a spec" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'page.html'
            [System.IO.File]::WriteAllText($Path, '<html>not a spec</html>')
            { & $GetScript -ReferencePath $Path } | Should -Throw
        }

        It "Throws when the file is not an OpenAPI spec" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'notspec.json'
            [System.IO.File]::WriteAllText($Path, '{ "hello": "world" }')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*not an OpenAPI spec*'
        }

        It "Throws when the spec does not have a version" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'noversion.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", "info": { "title": "x" }, "paths": { "/a": { "get": {} } } }')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*info.version*'
        }

        It "Throws when the spec does not have paths" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'nopaths.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", "info": { "title": "x", "version": "1.0.0" }, "paths": {} }')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*any paths*'
        }

    }

    Context "JSON text" {

        It "Saves the spec with LF line endings" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'ref8.json'
            [System.IO.File]::WriteAllText($Path, "{`r`n  `"openapi`": `"3.0.3`",`r`n  `"info`": { `"title`": `"IT Glue API`", `"version`": `"8.0.0`" },`r`n  `"paths`": { `"/organizations`": { `"get`": { `"summary`": `"Organizations`" } } }`r`n}")

            $Result = & $GetScript -ReferencePath $Path

            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'ITGlue-8.0.0.json'
            [System.IO.File]::ReadAllText($Result.Path) | Should -Not -Match "`r"
            (Get-Content -Path $Result.Path -Raw | ConvertFrom-Json).paths.'/organizations'.get.summary | Should -Be 'Organizations'
        }

        It "Creates an identical file from the same spec" {
            $Result = & $GetScript -ReferencePath (Join-Path -Path $RepoPath -ChildPath 'ref8.json')
            $Result.Status | Should -Be 'Unchanged'
        }

        It "Downloads the raw file of a github.com blob url" {
            $Definition = Get-Content -Path $GetScript -Raw
            $Definition | Should -Match 'raw\.githubusercontent\.com/Celerium/ITGlue-OpenAPI/main/ITGlue\.json'
            $Definition | Should -Match 'github\\.com'
        }

    }
    Context "Newest spec" {

        It "Is used by Compare-ITGlueSpec.ps1 when more than one spec is in the docs folder" {
            # The docs folder now has ITGlue-1.0.0, 2.3.1, 5.0.0, 6.0.0, & 8.0.0 files, 8.0.0 is the newest
            $Newest = if (Test-Path -Path (Join-Path $DocsPath 'ITGlue-8.0.0.json')) { 'ITGlue-8.0.0.json' } else { 'ITGlue-6.0.0.json' }
            $Result = & $CompareScript -ReferencePath (Join-Path $DocsPath $Newest)
            (Split-Path -Path $Result.LocalPath -Leaf) | Should -Be $Newest
            $Result.Identical | Should -BeTrue
        }

    }

}
