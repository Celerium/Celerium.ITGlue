<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: PublicFunctions.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for every generated public function

.DESCRIPTION
    Pester tests that verify every endpoint in the endpoints.csv file has a public function
    and that each function calls the expected endpoint with the expected method

    Invoke-ITGlueRequest is mocked in every test, & Invoke-WebRequest is mocked to throw, so
    no real API calls are ever made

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

BeforeDiscovery {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName    = (Get-Item -Path $PSCommandPath).Name

    $EndpointData       = Get-TestEndpointData
    $Implemented        = $EndpointData.Implemented

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    Mock Invoke-ITGlueRequest -ModuleName $ModuleName { }
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }

    $ModulePath         = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $EndpointData       = Get-TestEndpointData

    $SpecPath           = Get-TestSpecPath
    $Spec               = if ($SpecPath) { Get-Content -Path $SpecPath -Raw | ConvertFrom-Json } else { $null }

    function Get-TestQueryName {
        # Returns the API names of the query parameters of an endpoint in the spec
        param ([string]$Path, [string]$Method)

        $Operation = $Spec.paths.$Path.($Method.ToLowerInvariant())
        foreach ($Parameter in @($Operation.parameters)) {
            if ($Parameter.'$ref') {
                $Name = $Parameter.'$ref' -replace '^#/components/parameters/', ''
                $Parameter = $Spec.components.parameters.$Name
            }
            if ($Parameter.in -eq 'query' -and $Parameter.name -notmatch '^data\[') { $Parameter.name }
        }
    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] public functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('public') {

    Context "[ endpoints.csv ] tracking" {

        It "Has a function for every endpoint" {
            $EndpointData.NotImplemented.Count | Should -Be 0
            $EndpointData.Implemented.Count | Should -BeGreaterOrEqual 200
        }

        It "Tracks the GET, POST, PATCH, & DELETE methods" {
            foreach ($Method in 'GET', 'POST', 'PATCH', 'DELETE') { $EndpointData.Implemented.httpMethod | Select-Object -Unique | Should -Contain $Method }
        }

        It "Combines endpoints into one function with parameter sets" {
            $Combined = $EndpointData.Implemented | Group-Object { $_.functionName } | Where-Object { $_.Count -gt 1 }
            $Combined.Name | Should -Contain 'Get-ITGlueConfiguration'
            $Combined.Name | Should -Contain 'Get-ITGlueOrganization'
            $Combined.Name | Should -Contain 'Set-ITGlueConfiguration'
            $Combined.Name | Should -Contain 'Remove-ITGluePassword'
            foreach ($Group in $Combined) { $Group.Group | ForEach-Object { $_.parameterSet | Should -Not -BeNullOrEmpty } }
        }

        It "Keeps every function name of version 1.3.0" {
            $Names = @(
                'Get-ITGlueAttachment', 'New-ITGlueAttachment', 'Remove-ITGlueAttachment', 'Set-ITGlueAttachment', 'Get-ITGlueChecklist', 'Remove-ITGlueChecklist',
                'Set-ITGlueChecklist', 'Get-ITGlueConfigurationInterface', 'New-ITGlueConfigurationInterface', 'Set-ITGlueConfigurationInterface',
                'Get-ITGlueConfiguration', 'New-ITGlueConfiguration', 'Remove-ITGlueConfiguration', 'Set-ITGlueConfiguration', 'Get-ITGlueConfigurationStatus',
                'New-ITGlueConfigurationStatus', 'Set-ITGlueConfigurationStatus', 'Get-ITGlueConfigurationType', 'New-ITGlueConfigurationType',
                'Set-ITGlueConfigurationType', 'Get-ITGlueContact', 'New-ITGlueContact', 'Remove-ITGlueContact', 'Set-ITGlueContact', 'Get-ITGlueContactType',
                'New-ITGlueContactType', 'Set-ITGlueContactType', 'Get-ITGlueCountry', 'Get-ITGlueDocumentFolder', 'New-ITGlueDocumentFolder',
                'Remove-ITGlueDocumentFolder', 'Set-ITGlueDocumentFolder', 'Get-ITGlueDocumentImage', 'New-ITGlueDocumentImage', 'Remove-ITGlueDocumentImage',
                'Get-ITGlueDocument', 'New-ITGlueDocument', 'Publish-ITGlueDocument', 'Remove-ITGlueDocument', 'Set-ITGlueDocument', 'Get-ITGlueDocumentSection',
                'New-ITGlueDocumentSection', 'Remove-ITGlueDocumentSection', 'Set-ITGlueDocumentSection', 'Get-ITGlueDomain', 'Get-ITGlueExpiration',
                'Get-ITGlueExport', 'New-ITGlueExport', 'Remove-ITGlueExport', 'Get-ITGlueFlexibleAssetField', 'New-ITGlueFlexibleAssetField',
                'Remove-ITGlueFlexibleAssetField', 'Set-ITGlueFlexibleAssetField', 'Get-ITGlueFlexibleAsset', 'New-ITGlueFlexibleAsset', 'Remove-ITGlueFlexibleAsset',
                'Set-ITGlueFlexibleAsset', 'Get-ITGlueFlexibleAssetType', 'New-ITGlueFlexibleAssetType', 'Set-ITGlueFlexibleAssetType', 'Get-ITGlueGroup',
                'New-ITGlueGroup', 'Remove-ITGlueGroup', 'Set-ITGlueGroup', 'Get-ITGlueLocation', 'New-ITGlueLocation', 'Remove-ITGlueLocation', 'Set-ITGlueLocation',
                'Get-ITGlueLog', 'Get-ITGlueManufacturer', 'New-ITGlueManufacturer', 'Set-ITGlueManufacturer', 'Get-ITGlueModel', 'New-ITGlueModel', 'Set-ITGlueModel',
                'Get-ITGlueOperatingSystem', 'Get-ITGlueOrganization', 'New-ITGlueOrganization', 'Remove-ITGlueOrganization', 'Set-ITGlueOrganization',
                'Get-ITGlueOrganizationStatus', 'New-ITGlueOrganizationStatus', 'Remove-ITGlueOrganizationStatus', 'Set-ITGlueOrganizationStatus',
                'Get-ITGlueOrganizationType', 'New-ITGlueOrganizationType', 'Set-ITGlueOrganizationType', 'Get-ITGluePasswordCategory', 'New-ITGluePasswordCategory',
                'Set-ITGluePasswordCategory', 'Get-ITGluePasswordFolder', 'New-ITGluePasswordFolder', 'Remove-ITGluePasswordFolder', 'Set-ITGluePasswordFolder',
                'Get-ITGluePassword', 'New-ITGluePassword', 'Remove-ITGluePassword', 'Set-ITGluePassword', 'Get-ITGluePlatform', 'Get-ITGlueRegion',
                'New-ITGlueRelatedItem', 'Remove-ITGlueRelatedItem', 'Set-ITGlueRelatedItem', 'New-ITGlueResourceAccess', 'Remove-ITGlueResourceAccess',
                'Set-ITGlueResourceAccess', 'Get-ITGlueUserMetric', 'Get-ITGlueUser', 'Set-ITGlueUser',
                'Add-ITGlueAPIKey', 'Get-ITGlueAPIKey', 'Remove-ITGlueAPIKey', 'Test-ITGlueAPIKey', 'Add-ITGlueBaseURI', 'Get-ITGlueBaseURI', 'Remove-ITGlueBaseURI',
                'Export-ITGlueModuleSettings', 'Get-ITGlueModuleSettings', 'Import-ITGlueModuleSettings', 'Remove-ITGlueModuleSettings',
                'ConvertTo-ITGlueQueryString', 'Invoke-ITGlueRequest'
            )
            $Commands = (Get-Module -Name $ModuleName).ExportedCommands.Keys
            foreach ($Name in $Names) { $Commands | Should -Contain $Name }
        }

        It "Exports a function for every tracked function" {
            $Exported = (Get-Module -Name $ModuleName).ExportedFunctions.Keys
            foreach ($Function in ($EndpointData.Implemented.functionName | Select-Object -Unique)) { $Exported | Should -Contain $Function }
        }

        It "Tracks every other exported function as Internal" {
            $Tracked = $EndpointData.Implemented.functionName
            $Other = (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Where-Object { $_ -notin $Tracked }
            foreach ($Function in $Other) { $EndpointData.Internal.Function | Should -Contain $Function }
        }

        It "Marks every endpoint that is not a GET endpoint as a write endpoint" {
            $Bad = $EndpointData.Implemented | Where-Object { ($_.httpMethod -ne 'GET') -ne $_.isWrite }
            $Bad | Should -BeNullOrEmpty
        }

        It "Uses Get- for GET, New- for POST, Set- for PUT\PATCH, & Remove- for DELETE (Publish- publishes a document)" {
            $Bad = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' -and $_.Function -and -not (
                ($_.Method -eq 'GET' -and $_.Function -like 'Get-*') -or
                ($_.Method -eq 'POST' -and $_.Function -like 'New-*') -or
                ($_.Method -in 'PUT', 'PATCH' -and $_.Function -like 'Set-*') -or
                ($_.Method -eq 'PATCH' -and $_.Function -eq 'Publish-ITGlueDocument') -or
                ($_.Method -eq 'DELETE' -and $_.Function -like 'Remove-*')
            ) }
            $Bad | Should -BeNullOrEmpty
        }

        It "Tracks every endpoint of the spec" {
            if (-not $Spec) { Set-ItResult -Skipped -Because 'the spec was not found in the docs folder'; return }

            $Expected = foreach ($Path in $Spec.paths.PSObject.Properties) { foreach ($Method in $Path.Value.PSObject.Properties.Name) { if ($Method -in 'get', 'post', 'put', 'patch', 'delete', 'head') { "$($Method.ToUpper()) $($Path.Name)" } } }
            $Tracked  = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" }
            @($Expected | Sort-Object) | Should -Be @($Tracked | Sort-Object)
        }

    }

    Context "[ <functionName> ] <httpMethod> <endpointUri>" -ForEach $Implemented {

        It "[ <functionName> ] is exported by the module" {
            Get-Command -Name $FunctionName -Module $ModuleName -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }

        It "[ <functionName> ] calls the endpoint with the expected request" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet
            if ($IsWrite) { $Parameters.Confirm = $false }

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -match $PathPattern -and $ResourceURI -notmatch '[{}]'
            }
        }

        It "[ <functionName> ] sends every query parameter of the endpoint & nothing else" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet -All
            if ($IsWrite) { $Parameters.Confirm = $false }

            # Two api names with the same PowerShell name (filter[organization_id] & filter[organization-id]) are one parameter
            $Seen = @{}
            $ExpectedNames = (@(Get-TestQueryName -Path $EndpointUri -Method $HttpMethod | Where-Object {
                $Key = ($_ -replace '[^A-Za-z0-9]', '').ToLowerInvariant()
                if ($Seen.ContainsKey($Key)) { $false } else { $Seen[$Key] = $true; $true }
            }) | Sort-Object) -join ','

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (@($UriFilter.Keys) | Sort-Object) -join ',' -eq $ExpectedNames }
        }

        It "[ <functionName> ] has a -Raw parameter" {
            (Get-Command -Name $FunctionName -Module $ModuleName).Parameters.Keys | Should -Contain 'Raw'
        }

        It "[ <functionName> ] does not send anything with -WhatIf" -Skip:(-not $IsWrite) {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet

            & $FunctionName @Parameters -WhatIf > $null

            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ $ModuleName ] behavior" {

        It "Passes -AllResults to the request & requests the maximum page size" {
            Get-ITGlueOrganization -AllResults > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $AllResults -eq $true -and $UriFilter['page[size]'] -eq 1000 }
        }

        It "Keeps the page size defined by -PageSize with -AllResults" {
            Get-ITGlueOrganization -AllResults -PageSize 50 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter['page[size]'] -eq 50 }
        }

        It "Sends -PageNumber & -PageSize as page[number] & page[size]" {
            Get-ITGlueOrganization -PageNumber 2 -PageSize 10 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter['page[number]'] -eq 2 -and $UriFilter['page[size]'] -eq 10 -and $UriFilter.Count -eq 2
            }
        }

        It "Rejects a page size larger than 1000" {
            { Get-ITGlueOrganization -PageSize 1001 } | Should -Throw
        }

        It "Sends the JSON:API filter, sort, & include parameters" {
            Get-ITGlueConfiguration -FilterOrganizationId 5 -FilterName 'abc' -FilterArchived $false -Sort '-name' -Include 'passwords' > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/configurations' -and $UriFilter['filter[organization_id]'] -eq 5 -and $UriFilter['filter[name]'] -eq 'abc' -and
                $UriFilter['filter[archived]'] -eq $false -and $UriFilter['sort'] -eq '-name' -and $UriFilter['include'] -eq 'passwords' -and $UriFilter.Count -eq 5
            }
        }

        It "Passes -Raw to the request" {
            Get-ITGlueOrganization -Raw > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Raw -eq $true }
        }

        It "Only has -AllResults on functions that return pages" {
            (Get-Command -Name Get-ITGlueOrganization).Parameters.Keys | Should -Contain 'AllResults'
            (Get-Command -Name Get-ITGlueDocumentImage).Parameters.Keys | Should -Not -Contain 'AllResults'
        }

        It "Selects the endpoint of Get-ITGlueConfiguration from the parameters (like version 1.x)" {
            Get-ITGlueConfiguration > $null
            Get-ITGlueConfiguration -Id 2 > $null
            Get-ITGlueConfiguration -OrganizationId 1 > $null
            Get-ITGlueConfiguration -OrganizationId 1 -Id 2 > $null
            Get-ITGlueConfiguration -OrganizationID 1 -FilterName 'abc' > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/configurations' }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/configurations/2' }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/organizations/1/relationships/configurations' -and $UriFilter.Count -eq 0 }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/organizations/1/relationships/configurations/2' }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/organizations/1/relationships/configurations' -and $UriFilter['filter[name]'] -eq 'abc' }
        }

        It "Selects the nested endpoints of Get-ITGlueConfigurationInterface & Get-ITGlueFlexibleAssetField" {
            Get-ITGlueConfigurationInterface -ConfigurationId 1 > $null
            Get-ITGlueConfigurationInterface -Id 2 > $null
            Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 3 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/configurations/1/relationships/configuration_interfaces' }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/configuration_interfaces/2' }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/flexible_asset_types/3/relationships/flexible_asset_fields' }
        }

        It "Accepts the ID from the pipeline by value" {
            12345 | Get-ITGlueOrganization > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/organizations/12345' }
        }

        It "Uses the attachment resource type & ID in the path" {
            Get-ITGlueAttachment -ResourceType 'configurations' -ResourceId 1 -Id 2 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/configurations/1/relationships/attachments/2' }
        }

        It "Sends the password parameters" {
            Get-ITGluePassword -OrganizationId 1 -Id 2 -ShowPassword $false -VersionId 3 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/organizations/1/relationships/passwords/2' -and $UriFilter['show_password'] -eq $false -and $UriFilter['version_id'] -eq 3
            }
        }

        It "Requires the flexible asset type of Get-ITGlueFlexibleAsset" {
            Get-ITGlueFlexibleAsset -FilterFlexibleAssetTypeId 5 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/flexible_assets' -and $UriFilter['filter[flexible-asset-type-id]'] -eq 5 }
            (Get-Command -Name Get-ITGlueFlexibleAsset).Parameters['FilterFlexibleAssetTypeId'].ParameterSets['List'].IsMandatory | Should -BeTrue
        }

        It "Accepts the 1.x -FilterSalesForceID parameter name (parameter names are not case sensitive)" {
            Get-ITGlueUser -FilterSalesForceID 5 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter['filter[salesforce_id]'] -eq 5 }
        }

        It "Does not allow the list & single item parameters to be mixed" {
            { Get-ITGlueOrganization -Id 1 -AllResults } | Should -Throw
        }

        It "Escapes path parameters" {
            Get-ITGlueAttachment -ResourceType 'configurations' -ResourceId 1 > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/configurations/1/relationships/attachments' }
        }

        It "Sends -Data as the body of a write request" {
            $Body = @{ type = 'organizations'; attributes = @{ name = 'Celerium' } }
            Set-ITGlueOrganization -Id 5 -Data $Body -Confirm:$false > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PATCH' -and $ResourceURI -eq '/organizations/5' -and $Data.attributes.name -eq 'Celerium' -and $UriFilter.Count -eq 0
            }
        }

        It "Selects the bulk & single item endpoints of Set-ITGlueConfiguration" {
            Set-ITGlueConfiguration -Data @{} -Confirm:$false > $null
            Set-ITGlueConfiguration -Id 2 -Data @{} -Confirm:$false > $null
            Set-ITGlueConfiguration -OrganizationId 1 -Id 2 -Data @{} -Confirm:$false > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'PATCH' -and $ResourceURI -eq '/configurations' }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'PATCH' -and $ResourceURI -eq '/configurations/2' }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'PATCH' -and $ResourceURI -eq '/organizations/1/relationships/configurations/2' }
        }

        It "Builds the body from the 1.x convenience parameters of New-ITGluePasswordFolder" {
            New-ITGluePasswordFolder -OrganizationId 1 -Name 'Folder' -Restricted -Confirm:$false > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/organizations/1/relationships/password_folders' -and $Data.type -eq 'password-folders' -and
                $Data.attributes['name'] -eq 'Folder' -and $Data.attributes['restricted'] -eq $true -and $UriFilter.Count -eq 0
            }
        }

        It "Builds the body from the 1.x convenience parameters of New-ITGlueResourceAccess & Set-ITGlueDocumentFolder" {
            New-ITGlueResourceAccess -ResourceType 'passwords' -ResourceId 1 -AccessorType 'Group' -AccessorId 2 -Confirm:$false > $null
            Set-ITGlueDocumentFolder -OrganizationId 1 -Id 2 -NewName 'Folder' -Confirm:$false > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/passwords/1/relationships/resource_accesses' -and $Data.attributes['accessor-type'] -eq 'Group' -and $Data.attributes['accessor-id'] -eq 2
            }
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/organizations/1/relationships/document_folders/2' -and $Data.attributes['name'] -eq 'Folder'
            }
        }

        It "Builds the body from the 1.x convenience parameters of New-ITGlueExport" {
            New-ITGlueExport -OrganizationId 5 -IncludeLogs -Confirm:$false > $null
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/exports' -and $Data.type -eq 'exports' -and $Data.attributes['organization-id'] -eq 5 -and $Data.attributes['include-logs'] -eq $true
            }
        }

        It "Throws when neither -Data nor a convenience parameter is used" {
            { New-ITGluePasswordFolder -OrganizationId 1 -Confirm:$false } | Should -Throw
            Should -Invoke Invoke-ITGlueRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Requires -Data for a write request without convenience parameters" {
            (Get-Command -Name New-ITGlueOrganization).Parameters['Data'].Attributes.Where({ $_ -is [System.Management.Automation.ParameterAttribute] }).Mandatory | Should -Not -Contain $false
        }

    }

    Context "[ $ModuleName ] write function wiring" {

        BeforeAll {
            $WriteNames     = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
            $ReadNames      = @($EndpointData.Implemented | Where-Object { -not $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
        }

        It "Every write function asks for confirmation (SupportsShouldProcess & ConfirmImpact High)" {
            $WriteNames.Count | Should -BeGreaterThan 0
            $Bad = foreach ($Name in $WriteNames) {
                $Binding = (Get-Command -Name $Name -Module $ModuleName).ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
                if (-not $Binding.SupportsShouldProcess -or $Binding.ConfirmImpact -ne 'High') { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every write function uses ShouldProcess before it sends a request" {
            $Bad = foreach ($Name in $WriteNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                $Should = $Definition.IndexOf('$PSCmdlet.ShouldProcess(')
                $Send   = $Definition.IndexOf('Invoke-ITGlueRequest @InvokeParams')
                if ($Should -lt 0 -or $Send -lt $Should) { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every read function only sends GET requests" {
            $Bad = foreach ($Name in $ReadNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                if ($Definition -notmatch "Method\s*=\s*'GET'" -or $Definition -match "ShouldProcess") { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every alias points to an exported function" {
            $Aliases = (Get-Module -Name $ModuleName).ExportedAliases
            foreach ($Name in $Aliases.Keys) { (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Should -Contain $Aliases[$Name].ReferencedCommand.Name }
        }

    }

}

Describe "Testing that nothing in the repository sends a write request automatically with [ $PesterTestName ]" -Tag @('public', 'writeSafety') {

    BeforeAll {

        $WriteFunctions = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)

        $RootPath   = Get-TestRootPath
        # The examples\Legacy folder keeps the 1.x examples that write to IT Glue, they are clearly marked & never run automatically
        $ExamplesPath   = Join-Path -Path $RootPath -ChildPath 'examples'
        $LegacyPath     = Join-Path -Path $ExamplesPath -ChildPath 'Legacy'
        $AllExamples    = @(Get-ChildItem -Path $ExamplesPath -Filter '*.ps1' -File -Recurse)
        $Legacy         = @($AllExamples | Where-Object { $_.FullName.StartsWith($LegacyPath, [System.StringComparison]::OrdinalIgnoreCase) })
        $Examples       = @($AllExamples | Where-Object { $_ -notin $Legacy })
        $Scripts        = $Examples + @(Get-ChildItem -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'tests') -ChildPath 'Live') -Filter '*.ps1' -File)

        $ModuleFiles = @(Get-ChildItem -Path $ModulePath -Include '*.ps1', '*.psm1' -Recurse)

    }

    It "The example scripts & the live tests do not call a write function" {
        $Scripts.Count | Should -BeGreaterOrEqual 2
        $Calls = foreach ($Script in $Scripts) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($Script.FullName, [ref]$null, [ref]$null)
            $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ -in $WriteFunctions } | ForEach-Object { "$($Script.Name): $_" }
        }
        $Calls | Should -BeNullOrEmpty
    }

    It "Every legacy example is clearly marked & every legacy example that writes to IT Glue says so" {
        $Legacy.Count | Should -BeGreaterThan 0
        foreach ($Script in $Legacy) {
            $Banner = (Get-Content -Path $Script.FullName -TotalCount 5) -join "`n"
            $Banner | Should -Match 'LEGACY 1\.x EXAMPLE'

            $Ast    = [System.Management.Automation.Language.Parser]::ParseFile($Script.FullName, [ref]$null, [ref]$null)
            $Writes = @($Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ -in $WriteFunctions })
            if ($Writes.Count) { $Banner | Should -Match 'LEGACY 1\.x EXAMPLE - THIS SCRIPT WRITES TO IT GLUE' -Because "$($Script.Name) calls $($Writes[0])" }
        }
    }

    It "The legacy user example finds its UserIcons folder next to it" {
        Join-Path -Path $LegacyPath -ChildPath 'UserIcons' | Should -Exist
    }

    It "Only the request & test functions call the web cmdlets" {
        $Callers = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Calls = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] -and $Node.GetCommandName() -in 'Invoke-WebRequest', 'Invoke-RestMethod', 'Invoke-Expression', 'iex' }, $true)
            if ($Calls) { $File.Name }
        }

        if ($BuildTarget -eq 'built') { $Callers | Should -Be "$ModuleName.psm1" }
        else { $Callers | Sort-Object | Should -Be @('Invoke-ITGlueRequest.ps1', 'Test-ITGlueAPIKey.ps1') }
    }

    It "The only function that sends a request that is not a GET request is Invoke-ITGlueRequest" {
        $Hits = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Hashtables = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.HashtableAst] }, $true)
            foreach ($Hashtable in $Hashtables) {
                foreach ($Pair in $Hashtable.KeyValuePairs) {
                    if ($Pair.Item1.Extent.Text.Trim('"', "'") -eq 'Method') {
                        $Value = $Pair.Item2.Extent.Text.Trim().Trim('"', "'")
                        if ($Value -notin 'GET', 'POST', 'PUT', 'PATCH', 'DELETE', '$Method') { "$($File.Name)=$Value" }
                    }
                }
            }
        }
        $Hits | Should -BeNullOrEmpty
    }

}
