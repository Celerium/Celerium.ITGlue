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

    BeforeAll {

        $StructLocal = @'
{
  "openapi": "3.0.0",
  "info": { "title": "T", "version": "1.0.0", "description": "old text" },
  "paths": {
    "/a": {
      "get": {
        "parameters": [
          { "name": "filter", "in": "query", "schema": { "type": "string" } },
          { "name": "include", "in": "query", "schema": { "type": "array", "items": { "enum": [ "x", "y" ] } } }
        ],
        "responses": { "200": { "description": "ok" } }
      }
    }
  },
  "components": { "schemas": { "Agent": { "type": "object", "properties": { "old": { "type": "string" }, "kept": { "type": "number", "maximum": 1 }, "flag": { "type": "boolean" } } } } },
  "x-count": 1,
  "x-value": "text"
}
'@

        $StructUpstream = @'
{
  "x-value": 5,
  "x-count": 1.0,
  "components": { "schemas": { "Agent": { "properties": { "kept": { "maximum": 1.0, "type": "number" }, "flag": { "type": "boolean" } }, "type": "object" } } },
  "paths": {
    "/b": { "get": { "responses": { "200": { "description": "ok" } } } },
    "/a": {
      "get": {
        "responses": { "200": { "description": "ok" } },
        "parameters": [
          { "name": "include", "in": "query", "schema": { "type": "array", "items": { "enum": [ "x", "y", "z" ] } } },
          { "name": "filter", "in": "query", "schema": { "type": "integer" } }
        ]
      }
    }
  },
  "info": { "version": "1.0.0", "title": "T", "description": "new text" },
  "openapi": "3.0.0"
}
'@

        $StructLocalPath    = Join-Path -Path $RepoPath -ChildPath 'struct-local.json'
        $StructUpstreamPath = Join-Path -Path $RepoPath -ChildPath 'struct-upstream.json'
        [System.IO.File]::WriteAllText($StructLocalPath, $StructLocal)
        [System.IO.File]::WriteAllText($StructUpstreamPath, $StructUpstream)

        $StructResult = & $TestScript -LocalPath $StructLocalPath -ReferencePath $StructUpstreamPath
        $StructChange = @{}
        foreach ($Change in $StructResult.Changes) { $StructChange["$($Change.Category) $($Change.Path)"] = $Change }

    }

    Context "Structural changes" {

        It "Ignores the same number written differently" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'struct-same.json'
            [System.IO.File]::WriteAllText($Path, ($StructLocal -replace '"x-count": 1', '"x-count": 1.0' -replace '"maximum": 1 ', '"maximum": 1.00 '))
            $Result = & $TestScript -LocalPath $StructLocalPath -ReferencePath $Path
            $Result.Identical | Should -BeTrue
            @($Result.Changes).Count | Should -Be 0
        }

        It "Reports a date string written in a different format" -Skip:(-not (Get-Command -Name ConvertFrom-Json).Parameters.ContainsKey('DateKind') -and $PSVersionTable.PSEdition -eq 'Core') {
            $LocalDate      = Join-Path -Path $RepoPath -ChildPath 'struct-date-local.json'
            $UpstreamDate   = Join-Path -Path $RepoPath -ChildPath 'struct-date-upstream.json'
            [System.IO.File]::WriteAllText($LocalDate, ($StructLocal -replace '"x-value": "text"', '"x-value": "2024-01-01T00:00:00Z"'))
            [System.IO.File]::WriteAllText($UpstreamDate, ($StructLocal -replace '"x-value": "text"', '"x-value": "2024-01-01T00:00:00.000Z"'))
            $Result = & $TestScript -LocalPath $LocalDate -ReferencePath $UpstreamDate
            @($Result.Changes).Count | Should -Be 1
            $Result.Changes[0].Path | Should -Be '$.x-value'
        }

        It "Reports the added endpoint" {
            $Change = $StructChange["Added `$.paths['/b']"]
            $Change.Area | Should -Be 'Path /b'
            $Change.Description | Should -BeLike '*added*'
        }

        It "Reports the removed property" {
            $Change = $StructChange['Removed $.components.schemas.Agent.properties.old']
            $Change.Area | Should -Be 'Schema `Agent`'
            $Change.Description | Should -Be 'Property `old` removed (type: string)'
        }

        It "Reports the modified description" {
            $Change = $StructChange['Modified $.info.description']
            $Change.Description | Should -Be '`description` changed from `old text` to `new text`'
        }

        It "Reports the added enum value" {
            $Change = $StructChange["Added `$.paths['/a'].get.parameters[?(@.name=='include' && @.in=='query')].schema.items.enum[?(@=='z')]"]
            $Change.Area | Should -Be 'Endpoint GET /a'
            $Change.Description | Should -Be 'Value `z` added to `enum`'
        }

        It "Matches parameters by name & in" {
            $Change = $StructChange["Modified `$.paths['/a'].get.parameters[?(@.name=='filter' && @.in=='query')].schema.type"]
            $Change.Description | Should -Be '`type` changed from `string` to `integer`'
        }

        It "Ignores a different order of matched items such as parameters" {
            $StructChange.ContainsKey('Modified $.paths[''/a''].get.parameters') | Should -BeFalse

            $Path = Join-Path -Path $RepoPath -ChildPath 'struct-reordered.json'
            $Reordered = $StructLocal | ConvertFrom-Json
            $Reordered.paths.'/a'.get.parameters = @($Reordered.paths.'/a'.get.parameters[1], $Reordered.paths.'/a'.get.parameters[0])
            [System.IO.File]::WriteAllText($Path, ($Reordered | ConvertTo-Json -Depth 20))

            $Result = & $TestScript -LocalPath $StructLocalPath -ReferencePath $Path
            $Result.Identical | Should -BeTrue
            @($Result.Changes).Count | Should -Be 0
            @($Result.ChangedEndpoints).Count | Should -Be 0
        }

        It "Reports a type change" {
            $Change = $StructChange['Modified $.x-value']
            $Change.Description | Should -Be '`x-value` value type changed from `string` to `number`'
        }

        It "Reports nothing else (a different property order is not a change) & sorts the changes by category" {
            @($StructResult.Changes).Count | Should -Be 6
            @($StructResult.Changes.Category) | Should -Be @('Added', 'Added', 'Removed', 'Modified', 'Modified', 'Modified')
        }

    }

    Context "Markdown report" {

        It "Writes the full report & appends a limited summary" {
            $Report  = Join-Path -Path $RepoPath -ChildPath 'out\report.md'
            $Summary = Join-Path -Path $RepoPath -ChildPath 'summary.md'
            [System.IO.File]::WriteAllText($Summary, "existing`n")

            $null = & $TestScript -LocalPath $StructLocalPath -ReferencePath $StructUpstreamPath -ReportPath $Report -SummaryPath $Summary -MaxSummaryRows 1

            $ReportText  = [System.IO.File]::ReadAllText($Report)
            $SummaryText = [System.IO.File]::ReadAllText($Summary)

            $ReportText | Should -BeLike '## ITGlue API spec comparison*'
            $ReportText | Should -Match ([regex]::Escape('| Local spec | `struct-local.json` (version `1.0.0`) |'))
            $ReportText | Should -BeLike '*| Area | JSON path | Change |*'
            $ReportText | Should -BeLike '*Modified (3)*'
            $ReportText | Should -Match ([regex]::Escape('| Property `old` removed'))
            $ReportText | Should -Not -BeLike '*the full list is in*'
            [System.IO.File]::ReadAllBytes($Report)[0] | Should -Not -Be 0xEF

            $SummaryText | Should -BeLike 'existing*## ITGlue API spec comparison*'
            $SummaryText | Should -BeLike '*Modified (3)*'
            $SummaryText | Should -BeLike '*Showing the first 1 of 3 changes*'
        }

        It "Reports identical specs as up to date" {
            $Summary = Join-Path -Path $RepoPath -ChildPath 'summary-identical.md'
            $null = & $TestScript -LocalPath $StructLocalPath -ReferencePath $StructLocalPath -SummaryPath $Summary

            $SummaryText = [System.IO.File]::ReadAllText($Summary)
            $SummaryText | Should -BeLike ('*{0} The specs are identical*' -f [char]::ConvertFromUtf32(0x2705))
            $SummaryText | Should -Not -BeLike '*### *'
        }

    }

    Context "Invalid specs" {

        It "Throws which spec is not valid JSON" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'broken.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", "paths": ')
            { & $TestScript -ReferencePath $Path } | Should -Throw '*not valid JSON*'
            { & $TestScript -LocalPath $Path -ReferencePath $StructLocalPath } | Should -Throw '*local spec*not valid JSON*'
        }

        It "Throws when the reference is not an OpenAPI spec" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'notspec.json'
            [System.IO.File]::WriteAllText($Path, '{ "name": "value" }')
            { & $TestScript -ReferencePath $Path } | Should -Throw '*reference spec*not an OpenAPI spec*openapi*'
        }

        It "Throws when the spec does not have paths" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'nopaths.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", "info": { "version": "1" } }')
            { & $TestScript -ReferencePath $Path } | Should -Throw '*not an OpenAPI spec*paths*'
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
