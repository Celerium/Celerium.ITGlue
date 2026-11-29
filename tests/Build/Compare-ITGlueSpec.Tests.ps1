<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Compare-ITGlueSpec.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the build\Compare-ITGlueSpec.ps1 script

.DESCRIPTION
    Pester tests for the Compare-ITGlueSpec.ps1 script

    No online requests are made, small spec files are compared with the -ReferencePath parameter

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
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $ScriptPath = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'build') -ChildPath 'Compare-ITGlueSpec.ps1'

    # A copy of the repository layout so that -UpdateLocal never touches the real spec
    $RepoPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.ITGlue_SpecTest_$([guid]::NewGuid().ToString('N'))"
    New-Item -Path (Join-Path $RepoPath 'build'), (Join-Path $RepoPath 'docs') -ItemType Directory -Force > $null
    Copy-Item -Path $ScriptPath -Destination (Join-Path $RepoPath 'build')
    $TestScript = Join-Path -Path (Join-Path $RepoPath 'build') -ChildPath 'Compare-ITGlueSpec.ps1'

    $BaseSpec = @'
{
  "openapi": "3.0.0",
  "info": { "title": "REST API - Documentation", "version": "1.0.0" },
  "paths": {
    "/organizations": {
      "get": { "summary": "Find all agents", "parameters": [ { "name": "filter", "in": "query", "schema": { "type": "string" } } ], "responses": { "200": { "description": "ok" } } },
      "post": { "summary": "Create an agent", "responses": { "200": { "description": "ok" } } }
    },
    "/organizations/{id}": {
      "get": { "summary": "Count agents", "responses": { "200": { "description": "ok" } } }
    }
  },
  "components": { "schemas": { "Agent": { "type": "object", "properties": { "id": { "type": "string" } } } } }
}
'@

    $LocalPath = Join-Path -Path (Join-Path -Path $RepoPath -ChildPath 'docs') -ChildPath 'ITGlue-1.0.0.json'
    [System.IO.File]::WriteAllText($LocalPath, $BaseSpec)

    function New-ReferenceSpec {
        # Creates a changed copy of the base spec & returns its path
        param ([string]$Name, [scriptblock]$Change)

        $Spec = $BaseSpec | ConvertFrom-Json
        & $Change $Spec
        $Path = Join-Path -Path $RepoPath -ChildPath $Name
        [System.IO.File]::WriteAllText($Path, ($Spec | ConvertTo-Json -Depth 20))
        return $Path
    }

}

AfterAll {
    if ($RepoPath -and (Test-Path -Path $RepoPath)) { Remove-Item -Path $RepoPath -Recurse -Force -ErrorAction SilentlyContinue }
}

Describe "Testing the [ Compare-ITGlueSpec ] script with [ $PesterTestName ]" -Tag @('build') {

    Context "Identical specs" {

        It "Reports a copy of the spec as identical" {
            $Copy = Join-Path -Path $RepoPath -ChildPath 'copy.json'
            Copy-Item -Path $LocalPath -Destination $Copy
            $Result = & $TestScript -ReferencePath $Copy
            $Result.Identical | Should -BeTrue
            @($Result.AddedEndpoints).Count | Should -Be 0
        }

        It "Reports a spec that only has different formatting as identical" {
            $Reformatted = New-ReferenceSpec -Name 'reformatted.json' -Change { param($S) }
            (Get-FileHash -Path $Reformatted).Hash | Should -Not -Be (Get-FileHash -Path $LocalPath).Hash
            $Result = & $TestScript -ReferencePath $Reformatted
            $Result.Identical | Should -BeTrue
        }

    }

    Context "Different specs" {

        It "Reports a spec that only has different line endings as identical" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'crlf.json'
            [System.IO.File]::WriteAllText($Path, ($BaseSpec -replace "`r?`n", "`r`n"))
            $Result = & $TestScript -ReferencePath $Path
            $Result.Identical | Should -BeTrue
        }

        It "Throws when the reference is an HTML page" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'page.html'
            [System.IO.File]::WriteAllText($Path, '<html>github blob page</html>')
            { & $TestScript -ReferencePath $Path } | Should -Throw '*not JSON*'
        }
        It "Finds an added endpoint" {
            $Path = New-ReferenceSpec -Name 'added.json' -Change { param($S) $S.paths | Add-Member -NotePropertyName '/regions' -NotePropertyValue ([PSCustomObject]@{ get = [PSCustomObject]@{ summary = 'flags' } }) }
            $Result = & $TestScript -ReferencePath $Path
            $Result.Identical | Should -BeFalse
            $Result.AddedEndpoints | Should -Be @('GET /regions')
        }

        It "Finds a removed endpoint" {
            $Path = New-ReferenceSpec -Name 'removed.json' -Change { param($S) $S.paths.PSObject.Properties.Remove('/organizations/{id}') }
            $Result = & $TestScript -ReferencePath $Path
            $Result.RemovedEndpoints | Should -Be @('GET /organizations/{id}')
        }

        It "Finds a changed endpoint & which part changed" {
            $Path = New-ReferenceSpec -Name 'changed.json' -Change { param($S) $S.paths.'/organizations'.get.summary = 'Changed'; $S.paths.'/organizations'.get.parameters[0].name = 'where' }
            $Result = & $TestScript -ReferencePath $Path
            @($Result.ChangedEndpoints).Count | Should -Be 1
            $Result.ChangedEndpoints[0].Endpoint | Should -Be 'GET /organizations'
            $Result.ChangedEndpoints[0].Changes | Should -Contain 'summary'
            $Result.ChangedEndpoints[0].Changes | Should -Contain 'parameters'
        }

        It "Finds a changed schema" {
            $Path = New-ReferenceSpec -Name 'schema.json' -Change { param($S) $S.components.schemas.Agent.properties | Add-Member -NotePropertyName 'name' -NotePropertyValue ([PSCustomObject]@{ type = 'string' }) }
            $Result = & $TestScript -ReferencePath $Path
            $Result.ChangedSchemas | Should -Be @('schemas/Agent')
        }

        It "Compares a spec without components" {
            $Path = New-ReferenceSpec -Name 'nocomponents.json' -Change { param($S) $S.PSObject.Properties.Remove('components') }
            $Result = & $TestScript -ReferencePath $Path
            $Result.Identical | Should -BeFalse
            $Result.RemovedSchemas | Should -Be @('schemas/Agent')
        }

        It "Throws with -FailOnDifference" {
            $Path = New-ReferenceSpec -Name 'fail.json' -Change { param($S) $S.paths.PSObject.Properties.Remove('/organizations/{id}') }
            { & $TestScript -ReferencePath $Path -FailOnDifference } | Should -Throw '*different*'
        }

        It "Throws when the reference spec does not exist" {
            { & $TestScript -ReferencePath (Join-Path $RepoPath 'missing.json') } | Should -Throw '*not found*'
        }

    }

    Context "Updating the local spec" {

        It "Does not change anything with -WhatIf" {
            $Before = (Get-FileHash -Path $LocalPath).Hash
            $Path = New-ReferenceSpec -Name 'whatif.json' -Change { param($S) $S.paths.PSObject.Properties.Remove('/organizations/{id}') }
            & $TestScript -ReferencePath $Path -UpdateLocal -WhatIf > $null
            (Get-FileHash -Path $LocalPath).Hash | Should -Be $Before
        }

        It "Replaces the local spec & copies the old spec to the archive" {
            $Before = (Get-FileHash -Path $LocalPath).Hash
            $Path = New-ReferenceSpec -Name 'update.json' -Change { param($S) $S.paths.PSObject.Properties.Remove('/organizations/{id}') }

            $Result = & $TestScript -ReferencePath $Path -UpdateLocal

            $Result.Updated | Should -BeTrue
            [System.IO.File]::ReadAllText($LocalPath) | Should -Be ([System.IO.File]::ReadAllText($Path) -replace "`r`n", "`n")
            $Result.ArchivePath | Should -Exist
            (Get-FileHash -Path $Result.ArchivePath).Hash | Should -Be $Before
        }

        It "Saves a spec with a new version as a new file & moves the old spec to the archive" {
            $Path = New-ReferenceSpec -Name 'newversion.json' -Change { param($S) $S.info.version = '2.0.0' }

            $Result = & $TestScript -ReferencePath $Path -UpdateLocal

            $Result.Updated | Should -BeTrue
            Split-Path -Path $Result.LocalPath -Leaf | Should -Be 'ITGlue-2.0.0.json'
            $Result.LocalPath | Should -Exist
            $LocalPath | Should -Not -Exist
            $Result.ArchivePath | Should -Exist
        }

        It "Does not touch the spec of the repository" {
            $RealSpec = Get-TestSpecPath
            $RealSpec | Should -Exist
            (Get-Item -Path $RealSpec).Length | Should -BeGreaterThan 50000
        }

    }

}
