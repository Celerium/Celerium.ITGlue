<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: New-Command.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Generates the public functions from the ITGlue OpenAPI spec

.DESCRIPTION
    The New-Command.ps1 script reads the ITGlue OpenAPI 3 json file (docs\ITGlue-<version>.json)
    and generates a public function for every endpoint in the spec

    - GET endpoints are generated as Get- functions
    - POST endpoints are generated as New- functions
    - PUT & PATCH endpoints are generated as Set- functions
    - DELETE endpoints are generated as Remove- functions
      (a PUT & PATCH of the same path get the method added to the name)
    - The $FunctionNameMap table defines the function name (& parameter set) of an endpoint. It keeps the
      function names of the hand written 1.x versions of the module & combines the endpoints of a resource,
      such as /configurations (List), /configurations/{id} (ById),
      /organizations/{organization_id}/relationships/configurations (ByOrganization), &
      /organizations/{organization_id}/relationships/configurations/{id} (ByOrganizationById)
    - An endpoint that is not in the map is combined with its single item endpoint (/things & /things/{id})
    - JSON:API query parameters are generated as PascalCase parameters, such as filter[organization_id] =
      -FilterOrganizationId, page[size] = -PageSize, & sort = -Sort
    - A JSON:API request body is generated as a -Data parameter (the value of the data property).
      The $BodyAttributeMap table adds the convenience parameters of the 1.x versions that build the body
    - Every function gets a -Raw parameter that returns the full response (data, meta, links, & included)
      and paged endpoints (page[number]) get an -AllResults parameter

    Every function that is not a read-only GET function is a "write" function. Write functions support
    -WhatIf & -Confirm (ConfirmImpact High)

    The script never deletes a file. Files in the Public folder that are no longer generated are moved to
    the archive folder (build\Archive\<date>) so nothing is lost

    The script also keeps the following files in sync with the generated functions:
        - Celerium.ITGlue.psd1 (NestedModules, FunctionsToExport, & AliasesToExport)
        - docs\endpoints.csv (every endpoint in the spec, regardless of method)

.PARAMETER ModuleName
    The name of the module to generate functions for

    Example: Celerium.ITGlue

.PARAMETER JsonSpec
    Path to the ITGlue OpenAPI json file

    By default the file in the docs folder is the newest (highest version) ITGlue-<version>.json file

.PARAMETER GithubPageUri
    Base uri of the GitHub pages site which is used for the help .LINK values

.EXAMPLE
    .\New-Command.ps1

    Regenerates every public function, the module manifest entries, & the endpoints.csv file

.EXAMPLE
    .\New-Command.ps1 -WhatIf

    Shows what would be generated without writing any files

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 7.0

#Region     [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.ITGlue',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$JsonSpec,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$GithubPageUri = 'https://celerium.github.io/Celerium.ITGlue'
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath       = Split-Path -Path $PSScriptRoot -Parent
$ModulePath     = Join-Path -Path $RootPath -ChildPath $ModuleName
$PublicPath     = Join-Path -Path $ModulePath -ChildPath 'Public'
$PrivatePath    = Join-Path -Path $ModulePath -ChildPath 'Private'
$ManifestPath   = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
$CsvPath        = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'endpoints.csv'
$ArchivePath    = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')

if (-not $JsonSpec) {

    # The newest (highest version) ITGlue-<version>.json file in the docs folder is used
    $SpecFiles = @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'docs') -Filter 'ITGlue-*.json' -File -ErrorAction SilentlyContinue | ForEach-Object {
        $Text = $_.BaseName -replace '^ITGlue-v?', ''
        if ($Text -match '^\d+$') { $Text += '.0' }
        $Parsed = $null
        [PSCustomObject]@{ File = $_; Version = if ([System.Version]::TryParse($Text, [ref]$Parsed)) { $Parsed } else { [System.Version]'0.0' } }
    })

    if ($SpecFiles.Count) { $JsonSpec = ($SpecFiles | Sort-Object -Property Version, @{ Expression = { $_.File.LastWriteTime } } -Descending | Select-Object -First 1).File.FullName }
    else { throw "No ITGlue-<version>.json spec was found in the docs folder, run build\Get-ITGlueSpec.ps1" }

}
if (-not (Test-Path -Path $JsonSpec -PathType Leaf)) { throw "The OpenAPI spec was not found at [ $JsonSpec ]" }

$Prefix = 'ITGlue'

# The function name (& parameter set) of an endpoint, endpoints that use the same function name are combined into one function
# Keeps the function names of the hand written 1.x versions of the module
$FunctionNameMap = @{
    'GET /{resource_type}/{resource_id}/relationships/attachments'                                    = @{ Name = 'Get-ITGlueAttachment';                 Set = 'List' }
    'GET /{resource_type}/{resource_id}/relationships/attachments/{id}'                               = @{ Name = 'Get-ITGlueAttachment';                 Set = 'ById' }
    'GET /checklists'                                                                                 = @{ Name = 'Get-ITGlueChecklist';                  Set = 'List' }
    'GET /checklists/{id}'                                                                            = @{ Name = 'Get-ITGlueChecklist';                  Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/checklists'                                   = @{ Name = 'Get-ITGlueChecklist';                  Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/checklists/{id}'                              = @{ Name = 'Get-ITGlueChecklist';                  Set = 'ByOrganizationById' }
    'GET /configurations'                                                                             = @{ Name = 'Get-ITGlueConfiguration';              Set = 'List' }
    'GET /configurations/{id}'                                                                        = @{ Name = 'Get-ITGlueConfiguration';              Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/configurations'                               = @{ Name = 'Get-ITGlueConfiguration';              Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/configurations/{id}'                          = @{ Name = 'Get-ITGlueConfiguration';              Set = 'ByOrganizationById' }
    'GET /configuration_interfaces/{id}'                                                              = @{ Name = 'Get-ITGlueConfigurationInterface';     Set = 'ById' }
    'GET /configurations/{configuration_id}/relationships/configuration_interfaces'                   = @{ Name = 'Get-ITGlueConfigurationInterface';     Set = 'ByConfiguration' }
    'GET /configurations/{configuration_id}/relationships/configuration_interfaces/{id}'              = @{ Name = 'Get-ITGlueConfigurationInterface';     Set = 'ByConfigurationById' }
    'GET /configuration_statuses'                                                                     = @{ Name = 'Get-ITGlueConfigurationStatus';        Set = 'List' }
    'GET /configuration_statuses/{id}'                                                                = @{ Name = 'Get-ITGlueConfigurationStatus';        Set = 'ById' }
    'GET /configuration_types'                                                                        = @{ Name = 'Get-ITGlueConfigurationType';          Set = 'List' }
    'GET /configuration_types/{id}'                                                                   = @{ Name = 'Get-ITGlueConfigurationType';          Set = 'ById' }
    'GET /contacts'                                                                                   = @{ Name = 'Get-ITGlueContact';                    Set = 'List' }
    'GET /contacts/{id}'                                                                              = @{ Name = 'Get-ITGlueContact';                    Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/contacts'                                     = @{ Name = 'Get-ITGlueContact';                    Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/contacts/{id}'                                = @{ Name = 'Get-ITGlueContact';                    Set = 'ByOrganizationById' }
    'GET /contact_types'                                                                              = @{ Name = 'Get-ITGlueContactType';                Set = 'List' }
    'GET /contact_types/{id}'                                                                         = @{ Name = 'Get-ITGlueContactType';                Set = 'ById' }
    'GET /countries'                                                                                  = @{ Name = 'Get-ITGlueCountry';                    Set = 'List' }
    'GET /countries/{id}'                                                                             = @{ Name = 'Get-ITGlueCountry';                    Set = 'ById' }
    'GET /documents/{id}'                                                                             = @{ Name = 'Get-ITGlueDocument';                   Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/documents'                                    = @{ Name = 'Get-ITGlueDocument';                   Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/documents/{id}'                               = @{ Name = 'Get-ITGlueDocument';                   Set = 'ByOrganizationById' }
    'GET /organizations/{organization_id}/relationships/document_folders'                             = @{ Name = 'Get-ITGlueDocumentFolder';             Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/document_folders/{id}'                        = @{ Name = 'Get-ITGlueDocumentFolder';             Set = 'ByOrganizationById' }
    'GET /document_images/{id}'                                                                       = @{ Name = 'Get-ITGlueDocumentImage';              Set = $null }
    'GET /documents/{document_id}/relationships/sections'                                             = @{ Name = 'Get-ITGlueDocumentSection';            Set = 'ByDocument' }
    'GET /documents/{document_id}/relationships/sections/{id}'                                        = @{ Name = 'Get-ITGlueDocumentSection';            Set = 'ByDocumentById' }
    'GET /domains'                                                                                    = @{ Name = 'Get-ITGlueDomain';                     Set = 'List' }
    'GET /organizations/{organization_id}/relationships/domains'                                      = @{ Name = 'Get-ITGlueDomain';                     Set = 'ByOrganization' }
    'GET /expirations'                                                                                = @{ Name = 'Get-ITGlueExpiration';                 Set = 'List' }
    'GET /expirations/{id}'                                                                           = @{ Name = 'Get-ITGlueExpiration';                 Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/expirations'                                  = @{ Name = 'Get-ITGlueExpiration';                 Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/expirations/{id}'                             = @{ Name = 'Get-ITGlueExpiration';                 Set = 'ByOrganizationById' }
    'GET /exports'                                                                                    = @{ Name = 'Get-ITGlueExport';                     Set = 'List' }
    'GET /exports/{id}'                                                                               = @{ Name = 'Get-ITGlueExport';                     Set = 'ById' }
    'GET /flexible_assets'                                                                            = @{ Name = 'Get-ITGlueFlexibleAsset';              Set = 'List' }
    'GET /flexible_assets/{id}'                                                                       = @{ Name = 'Get-ITGlueFlexibleAsset';              Set = 'ById' }
    'GET /flexible_asset_fields/{id}'                                                                 = @{ Name = 'Get-ITGlueFlexibleAssetField';         Set = 'ById' }
    'GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields'          = @{ Name = 'Get-ITGlueFlexibleAssetField';         Set = 'ByFlexibleAssetType' }
    'GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}'     = @{ Name = 'Get-ITGlueFlexibleAssetField';         Set = 'ByFlexibleAssetTypeById' }
    'GET /flexible_asset_types'                                                                       = @{ Name = 'Get-ITGlueFlexibleAssetType';          Set = 'List' }
    'GET /flexible_asset_types/{id}'                                                                  = @{ Name = 'Get-ITGlueFlexibleAssetType';          Set = 'ById' }
    'GET /groups'                                                                                     = @{ Name = 'Get-ITGlueGroup';                      Set = 'List' }
    'GET /groups/{id}'                                                                                = @{ Name = 'Get-ITGlueGroup';                      Set = 'ById' }
    'GET /locations'                                                                                  = @{ Name = 'Get-ITGlueLocation';                   Set = 'List' }
    'GET /locations/{id}'                                                                             = @{ Name = 'Get-ITGlueLocation';                   Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/locations'                                    = @{ Name = 'Get-ITGlueLocation';                   Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/locations/{id}'                               = @{ Name = 'Get-ITGlueLocation';                   Set = 'ByOrganizationById' }
    'GET /logs'                                                                                       = @{ Name = 'Get-ITGlueLog';                        Set = $null }
    'GET /manufacturers'                                                                              = @{ Name = 'Get-ITGlueManufacturer';               Set = 'List' }
    'GET /manufacturers/{id}'                                                                         = @{ Name = 'Get-ITGlueManufacturer';               Set = 'ById' }
    'GET /manufacturers/{manufacturer_id}/relationships/models'                                       = @{ Name = 'Get-ITGlueModel';                      Set = 'ByManufacturer' }
    'GET /manufacturers/{manufacturer_id}/relationships/models/{id}'                                  = @{ Name = 'Get-ITGlueModel';                      Set = 'ByManufacturerById' }
    'GET /models'                                                                                     = @{ Name = 'Get-ITGlueModel';                      Set = 'List' }
    'GET /models/{id}'                                                                                = @{ Name = 'Get-ITGlueModel';                      Set = 'ById' }
    'GET /operating_systems'                                                                          = @{ Name = 'Get-ITGlueOperatingSystem';            Set = 'List' }
    'GET /operating_systems/{id}'                                                                     = @{ Name = 'Get-ITGlueOperatingSystem';            Set = 'ById' }
    'GET /organizations'                                                                              = @{ Name = 'Get-ITGlueOrganization';               Set = 'List' }
    'GET /organizations/{id}'                                                                         = @{ Name = 'Get-ITGlueOrganization';               Set = 'ById' }
    'GET /organization_statuses'                                                                      = @{ Name = 'Get-ITGlueOrganizationStatus';         Set = 'List' }
    'GET /organization_statuses/{id}'                                                                 = @{ Name = 'Get-ITGlueOrganizationStatus';         Set = 'ById' }
    'GET /organization_types'                                                                         = @{ Name = 'Get-ITGlueOrganizationType';           Set = 'List' }
    'GET /organization_types/{id}'                                                                    = @{ Name = 'Get-ITGlueOrganizationType';           Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/passwords'                                    = @{ Name = 'Get-ITGluePassword';                   Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/passwords/{id}'                               = @{ Name = 'Get-ITGluePassword';                   Set = 'ByOrganizationById' }
    'GET /passwords'                                                                                  = @{ Name = 'Get-ITGluePassword';                   Set = 'List' }
    'GET /passwords/{id}'                                                                             = @{ Name = 'Get-ITGluePassword';                   Set = 'ById' }
    'GET /password_categories'                                                                        = @{ Name = 'Get-ITGluePasswordCategory';           Set = 'List' }
    'GET /password_categories/{id}'                                                                   = @{ Name = 'Get-ITGluePasswordCategory';           Set = 'ById' }
    'GET /organizations/{organization_id}/relationships/password_folders'                             = @{ Name = 'Get-ITGluePasswordFolder';             Set = 'ByOrganization' }
    'GET /organizations/{organization_id}/relationships/password_folders/{id}'                        = @{ Name = 'Get-ITGluePasswordFolder';             Set = 'ByOrganizationById' }
    'GET /platforms'                                                                                  = @{ Name = 'Get-ITGluePlatform';                   Set = 'List' }
    'GET /platforms/{id}'                                                                             = @{ Name = 'Get-ITGluePlatform';                   Set = 'ById' }
    'GET /countries/{country_id}/relationships/regions'                                               = @{ Name = 'Get-ITGlueRegion';                     Set = 'ByCountry' }
    'GET /countries/{country_id}/relationships/regions/{id}'                                          = @{ Name = 'Get-ITGlueRegion';                     Set = 'ByCountryById' }
    'GET /regions'                                                                                    = @{ Name = 'Get-ITGlueRegion';                     Set = 'List' }
    'GET /regions/{id}'                                                                               = @{ Name = 'Get-ITGlueRegion';                     Set = 'ById' }
    'GET /users'                                                                                      = @{ Name = 'Get-ITGlueUser';                       Set = 'List' }
    'GET /users/{id}'                                                                                 = @{ Name = 'Get-ITGlueUser';                       Set = 'ById' }
    'GET /user_metrics'                                                                               = @{ Name = 'Get-ITGlueUserMetric';                 Set = $null }
    'POST /{resource_type}/{resource_id}/relationships/attachments'                                   = @{ Name = 'New-ITGlueAttachment';                 Set = $null }
    'POST /configurations'                                                                            = @{ Name = 'New-ITGlueConfiguration';              Set = 'Create' }
    'POST /organizations/{organization_id}/relationships/configurations'                              = @{ Name = 'New-ITGlueConfiguration';              Set = 'ByOrganization' }
    'POST /configuration_interfaces'                                                                  = @{ Name = 'New-ITGlueConfigurationInterface';     Set = 'Create' }
    'POST /configurations/{configuration_id}/relationships/configuration_interfaces'                  = @{ Name = 'New-ITGlueConfigurationInterface';     Set = 'ByConfiguration' }
    'POST /configuration_statuses'                                                                    = @{ Name = 'New-ITGlueConfigurationStatus';        Set = $null }
    'POST /configuration_types'                                                                       = @{ Name = 'New-ITGlueConfigurationType';          Set = $null }
    'POST /contacts'                                                                                  = @{ Name = 'New-ITGlueContact';                    Set = 'Create' }
    'POST /organizations/{organization_id}/relationships/contacts'                                    = @{ Name = 'New-ITGlueContact';                    Set = 'ByOrganization' }
    'POST /contact_types'                                                                             = @{ Name = 'New-ITGlueContactType';                Set = $null }
    'POST /documents'                                                                                 = @{ Name = 'New-ITGlueDocument';                   Set = 'Create' }
    'POST /organizations/{organization_id}/relationships/documents'                                   = @{ Name = 'New-ITGlueDocument';                   Set = 'ByOrganization' }
    'POST /organizations/{organization_id}/relationships/document_folders'                            = @{ Name = 'New-ITGlueDocumentFolder';             Set = $null }
    'POST /document_images'                                                                           = @{ Name = 'New-ITGlueDocumentImage';              Set = $null }
    'POST /documents/{document_id}/relationships/sections'                                            = @{ Name = 'New-ITGlueDocumentSection';            Set = $null }
    'POST /exports'                                                                                   = @{ Name = 'New-ITGlueExport';                     Set = $null }
    'POST /flexible_assets'                                                                           = @{ Name = 'New-ITGlueFlexibleAsset';              Set = 'Create' }
    'POST /organizations/{organization_id}/relationships/flexible_assets'                             = @{ Name = 'New-ITGlueFlexibleAsset';              Set = 'ByOrganization' }
    'POST /flexible_asset_fields'                                                                     = @{ Name = 'New-ITGlueFlexibleAssetField';         Set = 'Create' }
    'POST /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields'         = @{ Name = 'New-ITGlueFlexibleAssetField';         Set = 'ByFlexibleAssetType' }
    'POST /flexible_asset_types'                                                                      = @{ Name = 'New-ITGlueFlexibleAssetType';          Set = $null }
    'POST /groups'                                                                                    = @{ Name = 'New-ITGlueGroup';                      Set = $null }
    'POST /locations'                                                                                 = @{ Name = 'New-ITGlueLocation';                   Set = 'Create' }
    'POST /organizations/{organization_id}/relationships/locations'                                   = @{ Name = 'New-ITGlueLocation';                   Set = 'ByOrganization' }
    'POST /manufacturers'                                                                             = @{ Name = 'New-ITGlueManufacturer';               Set = $null }
    'POST /manufacturers/{manufacturer_id}/relationships/models'                                      = @{ Name = 'New-ITGlueModel';                      Set = 'ByManufacturer' }
    'POST /models'                                                                                    = @{ Name = 'New-ITGlueModel';                      Set = 'Create' }
    'POST /organizations'                                                                             = @{ Name = 'New-ITGlueOrganization';               Set = $null }
    'POST /organization_statuses'                                                                     = @{ Name = 'New-ITGlueOrganizationStatus';         Set = $null }
    'POST /organization_types'                                                                        = @{ Name = 'New-ITGlueOrganizationType';           Set = $null }
    'POST /organizations/{organization_id}/relationships/passwords'                                   = @{ Name = 'New-ITGluePassword';                   Set = 'ByOrganization' }
    'POST /passwords'                                                                                 = @{ Name = 'New-ITGluePassword';                   Set = 'Create' }
    'POST /password_categories'                                                                       = @{ Name = 'New-ITGluePasswordCategory';           Set = $null }
    'POST /organizations/{organization_id}/relationships/password_folders'                            = @{ Name = 'New-ITGluePasswordFolder';             Set = $null }
    'POST /{resource_type}/{resource_id}/relationships/related_items'                                 = @{ Name = 'New-ITGlueRelatedItem';                Set = $null }
    'POST /{resource_type}/{resource_id}/relationships/resource_accesses'                             = @{ Name = 'New-ITGlueResourceAccess';             Set = $null }
    'PATCH /documents/{id}/publish'                                                                   = @{ Name = 'Publish-ITGlueDocument';               Set = 'ById' }
    'PATCH /organizations/{organization_id}/relationships/documents/{id}/publish'                     = @{ Name = 'Publish-ITGlueDocument';               Set = 'ByOrganizationById' }
    'DELETE /{resource_type}/{resource_id}/relationships/attachments'                                 = @{ Name = 'Remove-ITGlueAttachment';              Set = $null }
    'DELETE /checklists'                                                                              = @{ Name = 'Remove-ITGlueChecklist';               Set = 'BulkDestroy' }
    'DELETE /organizations/{organization_id}/relationships/checklists'                                = @{ Name = 'Remove-ITGlueChecklist';               Set = 'ByOrganization' }
    'DELETE /configurations'                                                                          = @{ Name = 'Remove-ITGlueConfiguration';           Set = 'BulkDestroy' }
    'DELETE /organizations/{organization_id}/relationships/configurations'                            = @{ Name = 'Remove-ITGlueConfiguration';           Set = 'ByOrganization' }
    'DELETE /configurations/{configuration_id}/relationships/configuration_interfaces/{id}'           = @{ Name = 'Remove-ITGlueConfigurationInterface';  Set = $null }
    'DELETE /configuration_types/{id}'                                                                = @{ Name = 'Remove-ITGlueConfigurationType';       Set = $null }
    'DELETE /contacts'                                                                                = @{ Name = 'Remove-ITGlueContact';                 Set = 'BulkDestroy' }
    'DELETE /organizations/{organization_id}/relationships/contacts'                                  = @{ Name = 'Remove-ITGlueContact';                 Set = 'ByOrganization' }
    'DELETE /contact_types/{id}'                                                                      = @{ Name = 'Remove-ITGlueContactType';             Set = $null }
    'DELETE /documents'                                                                               = @{ Name = 'Remove-ITGlueDocument';                Set = 'BulkDestroy' }
    'DELETE /organizations/{organization_id}/relationships/documents'                                 = @{ Name = 'Remove-ITGlueDocument';                Set = 'ByOrganization' }
    'DELETE /organizations/{organization_id}/relationships/document_folders'                          = @{ Name = 'Remove-ITGlueDocumentFolder';          Set = $null }
    'DELETE /document_images/{id}'                                                                    = @{ Name = 'Remove-ITGlueDocumentImage';           Set = $null }
    'DELETE /documents/{document_id}/relationships/sections/{id}'                                     = @{ Name = 'Remove-ITGlueDocumentSection';         Set = $null }
    'DELETE /exports/{id}'                                                                            = @{ Name = 'Remove-ITGlueExport';                  Set = $null }
    'DELETE /flexible_assets'                                                                         = @{ Name = 'Remove-ITGlueFlexibleAsset';           Set = 'BulkDestroy' }
    'DELETE /flexible_assets/{id}'                                                                    = @{ Name = 'Remove-ITGlueFlexibleAsset';           Set = 'ById' }
    'DELETE /flexible_asset_fields/{id}'                                                              = @{ Name = 'Remove-ITGlueFlexibleAssetField';      Set = 'ById' }
    'DELETE /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}'  = @{ Name = 'Remove-ITGlueFlexibleAssetField';      Set = 'ByFlexibleAssetTypeById' }
    'DELETE /flexible_asset_types/{id}'                                                               = @{ Name = 'Remove-ITGlueFlexibleAssetType';       Set = $null }
    'DELETE /groups/{id}'                                                                             = @{ Name = 'Remove-ITGlueGroup';                   Set = $null }
    'DELETE /locations'                                                                               = @{ Name = 'Remove-ITGlueLocation';                Set = 'BulkDestroy' }
    'DELETE /organizations/{organization_id}/relationships/locations/{id}'                            = @{ Name = 'Remove-ITGlueLocation';                Set = 'ByOrganizationById' }
    'DELETE /organizations'                                                                           = @{ Name = 'Remove-ITGlueOrganization';            Set = $null }
    'DELETE /organization_statuses/{id}'                                                              = @{ Name = 'Remove-ITGlueOrganizationStatus';      Set = $null }
    'DELETE /organization_types/{id}'                                                                 = @{ Name = 'Remove-ITGlueOrganizationType';        Set = $null }
    'DELETE /organizations/{organization_id}/relationships/passwords/{id}'                            = @{ Name = 'Remove-ITGluePassword';                Set = 'ByOrganizationById' }
    'DELETE /passwords'                                                                               = @{ Name = 'Remove-ITGluePassword';                Set = 'BulkDestroy' }
    'DELETE /passwords/{id}'                                                                          = @{ Name = 'Remove-ITGluePassword';                Set = 'ById' }
    'DELETE /organizations/{organization_id}/relationships/password_folders'                          = @{ Name = 'Remove-ITGluePasswordFolder';          Set = $null }
    'DELETE /{resource_type}/{resource_id}/relationships/related_items'                               = @{ Name = 'Remove-ITGlueRelatedItem';             Set = $null }
    'DELETE /{resource_type}/{resource_id}/relationships/resource_accesses'                           = @{ Name = 'Remove-ITGlueResourceAccess';          Set = $null }
    'PATCH /{resource_type}/{resource_id}/relationships/attachments/{id}'                             = @{ Name = 'Set-ITGlueAttachment';                 Set = $null }
    'PATCH /checklists'                                                                               = @{ Name = 'Set-ITGlueChecklist';                  Set = 'BulkUpdate' }
    'PATCH /checklists/{id}'                                                                          = @{ Name = 'Set-ITGlueChecklist';                  Set = 'ById' }
    'PATCH /organizations/{organization_id}/relationships/checklists'                                 = @{ Name = 'Set-ITGlueChecklist';                  Set = 'ByOrganization' }
    'PATCH /organizations/{organization_id}/relationships/checklists/{id}'                            = @{ Name = 'Set-ITGlueChecklist';                  Set = 'ByOrganizationById' }
    'PATCH /configurations'                                                                           = @{ Name = 'Set-ITGlueConfiguration';              Set = 'BulkUpdate' }
    'PATCH /configurations/{id}'                                                                      = @{ Name = 'Set-ITGlueConfiguration';              Set = 'ById' }
    'PATCH /organizations/{organization_id}/relationships/configurations/{id}'                        = @{ Name = 'Set-ITGlueConfiguration';              Set = 'ByOrganizationById' }
    'PATCH /configuration_interfaces'                                                                 = @{ Name = 'Set-ITGlueConfigurationInterface';     Set = 'BulkUpdate' }
    'PATCH /configuration_interfaces/{id}'                                                            = @{ Name = 'Set-ITGlueConfigurationInterface';     Set = 'ById' }
    'PATCH /configurations/{configuration_id}/relationships/configuration_interfaces/{id}'            = @{ Name = 'Set-ITGlueConfigurationInterface';     Set = 'ByConfigurationById' }
    'PATCH /configuration_statuses/{id}'                                                              = @{ Name = 'Set-ITGlueConfigurationStatus';        Set = $null }
    'PATCH /configuration_types/{id}'                                                                 = @{ Name = 'Set-ITGlueConfigurationType';          Set = $null }
    'PATCH /contacts'                                                                                 = @{ Name = 'Set-ITGlueContact';                    Set = 'BulkUpdate' }
    'PATCH /contacts/{id}'                                                                            = @{ Name = 'Set-ITGlueContact';                    Set = 'ById' }
    'PATCH /organizations/{organization_id}/relationships/contacts/{id}'                              = @{ Name = 'Set-ITGlueContact';                    Set = 'ByOrganizationById' }
    'PATCH /contact_types/{id}'                                                                       = @{ Name = 'Set-ITGlueContactType';                Set = $null }
    'PATCH /documents'                                                                                = @{ Name = 'Set-ITGlueDocument';                   Set = 'BulkUpdate' }
    'PATCH /documents/{id}'                                                                           = @{ Name = 'Set-ITGlueDocument';                   Set = 'ById' }
    'PATCH /organizations/{organization_id}/relationships/documents/{id}'                             = @{ Name = 'Set-ITGlueDocument';                   Set = 'ByOrganizationById' }
    'PATCH /document_folders'                                                                         = @{ Name = 'Set-ITGlueDocumentFolder';             Set = 'BulkUpdate' }
    'PATCH /organizations/{organization_id}/relationships/document_folders/{id}'                      = @{ Name = 'Set-ITGlueDocumentFolder';             Set = 'ByOrganizationById' }
    'PATCH /documents/{document_id}/relationships/sections/{id}'                                      = @{ Name = 'Set-ITGlueDocumentSection';            Set = $null }
    'PATCH /flexible_assets'                                                                          = @{ Name = 'Set-ITGlueFlexibleAsset';              Set = 'BulkUpdate' }
    'PATCH /flexible_assets/{id}'                                                                     = @{ Name = 'Set-ITGlueFlexibleAsset';              Set = 'ById' }
    'PATCH /flexible_asset_fields'                                                                    = @{ Name = 'Set-ITGlueFlexibleAssetField';         Set = 'BulkUpdate' }
    'PATCH /flexible_asset_fields/{id}'                                                               = @{ Name = 'Set-ITGlueFlexibleAssetField';         Set = 'ById' }
    'PATCH /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}'   = @{ Name = 'Set-ITGlueFlexibleAssetField';         Set = 'ByFlexibleAssetTypeById' }
    'PATCH /flexible_asset_types/{id}'                                                                = @{ Name = 'Set-ITGlueFlexibleAssetType';          Set = $null }
    'PATCH /groups'                                                                                   = @{ Name = 'Set-ITGlueGroup';                      Set = 'BulkUpdate' }
    'PATCH /groups/{id}'                                                                              = @{ Name = 'Set-ITGlueGroup';                      Set = 'ById' }
    'PATCH /locations'                                                                                = @{ Name = 'Set-ITGlueLocation';                   Set = 'BulkUpdate' }
    'PATCH /locations/{id}'                                                                           = @{ Name = 'Set-ITGlueLocation';                   Set = 'ById' }
    'PATCH /organizations/{organization_id}/relationships/locations/{id}'                             = @{ Name = 'Set-ITGlueLocation';                   Set = 'ByOrganizationById' }
    'PATCH /manufacturers/{id}'                                                                       = @{ Name = 'Set-ITGlueManufacturer';               Set = $null }
    'PATCH /manufacturers/{manufacturer_id}/relationships/models/{id}'                                = @{ Name = 'Set-ITGlueModel';                      Set = 'ByManufacturerById' }
    'PATCH /models'                                                                                   = @{ Name = 'Set-ITGlueModel';                      Set = 'BulkUpdate' }
    'PATCH /models/{id}'                                                                              = @{ Name = 'Set-ITGlueModel';                      Set = 'ById' }
    'PATCH /organizations'                                                                            = @{ Name = 'Set-ITGlueOrganization';               Set = 'BulkUpdate' }
    'PATCH /organizations/{id}'                                                                       = @{ Name = 'Set-ITGlueOrganization';               Set = 'ById' }
    'PATCH /organization_statuses/{id}'                                                               = @{ Name = 'Set-ITGlueOrganizationStatus';         Set = $null }
    'PATCH /organization_types/{id}'                                                                  = @{ Name = 'Set-ITGlueOrganizationType';           Set = $null }
    'PATCH /organizations/{organization_id}/relationships/passwords/{id}'                             = @{ Name = 'Set-ITGluePassword';                   Set = 'ByOrganizationById' }
    'PATCH /passwords'                                                                                = @{ Name = 'Set-ITGluePassword';                   Set = 'BulkUpdate' }
    'PATCH /passwords/{id}'                                                                           = @{ Name = 'Set-ITGluePassword';                   Set = 'ById' }
    'PATCH /password_categories/{id}'                                                                 = @{ Name = 'Set-ITGluePasswordCategory';           Set = $null }
    'PATCH /organizations/{organization_id}/relationships/password_folders/{id}'                      = @{ Name = 'Set-ITGluePasswordFolder';             Set = 'ByOrganizationById' }
    'PATCH /password_folders'                                                                         = @{ Name = 'Set-ITGluePasswordFolder';             Set = 'BulkUpdate' }
    'PATCH /{resource_type}/{resource_id}/relationships/related_items/{id}'                           = @{ Name = 'Set-ITGlueRelatedItem';                Set = $null }
    'PATCH /{resource_type}/{resource_id}/relationships/resource_accesses'                            = @{ Name = 'Set-ITGlueResourceAccess';             Set = $null }
    'PATCH /users'                                                                                    = @{ Name = 'Set-ITGlueUser';                       Set = 'BulkUpdate' }
    'PATCH /users/{id}'                                                                               = @{ Name = 'Set-ITGlueUser';                       Set = 'ById' }
}

# Function aliases that keep the names of older functions working (every 1.x function name is still generated)
$FunctionAliasMap = @{}

# Parameter aliases that keep the parameter names of older functions working, key = function|parameter
$ParameterAliasMap = @{
}

# Convenience parameters of the 1.x versions that build the JSON:API -Data body, key = function
#   Sets        = the parameter sets that use the parameters (-Data is optional in these sets)
#   Type        = the JSON:API type of the body
#   Attributes  = PowerShell parameter name, type, & attribute (api) name
$BodyAttributeMap = @{
    'New-ITGlueExport' = @{
        Sets        = @($null)
        Type        = 'exports'
        Attributes  = @(
            @{ Name = 'OrganizationId';         PsType = '[int64]';     ApiName = 'organization-id';    Alias = @();                   Help = 'The ID of the organization to export, when not defined the entire account is exported' }
            @{ Name = 'IncludeLogs';            PsType = '[switch]';    ApiName = 'include-logs';       Alias = @();                    Help = 'Includes the logs in the export' }
            @{ Name = 'ZipPassword';            PsType = '[string]';    ApiName = 'zip-password';       Alias = @();                    Help = 'The password of the exported zip file' }
        )
    }
    'New-ITGluePasswordFolder' = @{
        Sets        = @($null)
        Type        = 'password-folders'
        Attributes  = @(
            @{ Name = 'Name';                   PsType = '[string]';    ApiName = 'name';               Alias = @();                    Help = 'The name of the password folder' }
            @{ Name = 'Restricted';             PsType = '[switch]';    ApiName = 'restricted';         Alias = @();                    Help = 'Restricts the access to the password folder' }
        )
    }
    'Set-ITGlueDocumentFolder' = @{
        Sets        = @('ByOrganizationById')
        Type        = 'document-folders'
        Attributes  = @(
            @{ Name = 'NewName';                PsType = '[string]';    ApiName = 'name';               Alias = @();                    Help = 'The new name of the document folder' }
        )
    }
    # PerItem = the bulk body is an array with one item per value of the parameter, such as -Id 1, 2
    'Remove-ITGlueChecklist' = @{
        Sets        = @('BulkDestroy', 'ByOrganization')
        Type        = 'checklists'
        PerItem     = $true
        Attributes  = @(
            @{ Name = 'Id';                     PsType = '[int64[]]';   ApiName = 'id';                 Alias = @();                    Help = 'The IDs of the checklists to delete' }
        )
    }
    'Remove-ITGlueConfiguration' = @{
        Sets        = @('BulkDestroy', 'ByOrganization')
        Type        = 'configurations'
        PerItem     = $true
        Attributes  = @(
            @{ Name = 'Id';                     PsType = '[int64[]]';   ApiName = 'id';                 Alias = @();                    Help = 'The IDs of the configurations to delete' }
        )
    }
    'Remove-ITGlueDocument' = @{
        Sets        = @('BulkDestroy', 'ByOrganization')
        Type        = 'documents'
        PerItem     = $true
        Attributes  = @(
            @{ Name = 'Id';                     PsType = '[int64[]]';   ApiName = 'id';                 Alias = @();                    Help = 'The IDs of the documents to delete' }
        )
    }
    'Remove-ITGlueDocumentFolder' = @{
        Sets        = @($null)
        Type        = 'document-folders'
        PerItem     = $true
        Attributes  = @(
            @{ Name = 'Id';                     PsType = '[int64[]]';   ApiName = 'id';                 Alias = @();                    Help = 'The IDs of the document folders to delete' }
        )
    }
    'New-ITGlueResourceAccess' = @{
        Sets        = @($null)
        Type        = 'resource-accesses'
        Attributes  = @(
            @{ Name = 'AccessorType';           PsType = '[string]';    ApiName = 'accessor-type';      Alias = @();    Enum = @('User', 'Group');  Help = 'The type of the accessor that is given access' }
            @{ Name = 'AccessorId';             PsType = '[int64]';     ApiName = 'accessor-id';        Alias = @();                    Help = 'The ID of the user or group that is given access' }
        )
    }
    'Set-ITGlueResourceAccess' = @{
        Sets        = @($null)
        Type        = 'resource-accesses'
        Attributes  = @(
            @{ Name = 'AccessorType';           PsType = '[string]';    ApiName = 'accessor-type';      Alias = @();    Enum = @('User', 'Group');  Help = 'The type of the accessor whose access is changed' }
            @{ Name = 'AccessorId';             PsType = '[int64]';     ApiName = 'accessor-id';        Alias = @();                    Help = 'The ID of the user or group whose access is changed' }
        )
    }
    'Remove-ITGlueResourceAccess' = @{
        Sets        = @($null)
        Type        = 'resource-accesses'
        Attributes  = @(
            @{ Name = 'AccessorType';           PsType = '[string]';    ApiName = 'accessor-type';      Alias = @();    Enum = @('User', 'Group');  Help = 'The type of the accessor whose access is removed' }
            @{ Name = 'AccessorId';             PsType = '[int64]';     ApiName = 'accessor-id';        Alias = @();                    Help = 'The ID of the user or group whose access is removed' }
        )
    }
}

# Descriptions for parameters that the spec does not describe, key = api name
$ParameterHelpMap = @{
    'page[number]'      = 'Defines the page number to return'
    'page[size]'        = "Defines the number of items to return with each page`n`nThe maximum page size is 1000"
    'show_password'     = 'Defines if the password is returned, by default the password is returned when the API key has password access'
    'version_id'        = 'Defines the ID of a previous version of the password to return'
    'organization_id'   = 'Defines the ID of the organization'
    'id'                = 'Defines the ID of the item'
}

# Public functions that are used by the example scripts
$ExampleMap = @{
    'Get-ITGlueOrganization'    = 'Invoke-OrganizationInventoryExample'
    'Get-ITGlueConfiguration'   = 'Invoke-OrganizationInventoryExample'
    'Get-ITGlueContact'         = 'Invoke-OrganizationInventoryExample'
    'Get-ITGlueLocation'        = 'Invoke-OrganizationInventoryExample'
    'Get-ITGluePasswordFolder'  = 'Invoke-OrganizationInventoryExample'
}

# The page size that is used by -AllResults when -PageSize is not defined, 1000 is the maximum page size of the API
$AllResultsPageSize = 1000

$CommonParameters = 'Verbose','Debug','ErrorAction','WarningAction','InformationAction','ErrorVariable','WarningVariable','InformationVariable','OutVariable','OutBuffer','PipelineVariable','ProgressAction','WhatIf','Confirm','AllResults','Raw','OutFile'
$AutomaticVariables = 'Input','Args','This','Error','Host','Home','Pid','Pwd','Event','Sender','Matches','Profile','ForEach','Switch','PSItem','Null','True','False','Headers','Data'

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function ConvertTo-PascalCase {
    param ([string]$Text)
    $Parts = $Text -split '[^A-Za-z0-9]+' | Where-Object { $_ }
    -join ($Parts | ForEach-Object { $_.Substring(0,1).ToUpper() + $_.Substring(1) })
}

function ConvertTo-HelpText {
    param ([string]$Text)

    if (-not $Text) { return '' }

    $Text = $Text -replace '(?i)<br\s*/?>', "`n"
    $Text = $Text -replace '(?i)</?(p|li|ul|ol|div|h\d|pre|table|tr|thead|tbody)(\s[^>]*)?/?>', "`n"
    $Text = $Text -replace '(?i)</?(b|i|u|a|span|code|strong|em|td|th)(\s[^>]*)?/?>', ''
    $Text = $Text -replace '&nbsp;', ' ' -replace '&lt;', '<' -replace '&gt;', '>' -replace '&quot;', '"' -replace '&#39;', "'" -replace '&amp;', '&'
    $Text = $Text -replace "[\u2018\u2019]", "'" -replace '[\u201C\u201D]', '"' -replace '[\u2013\u2014]', '-' -replace '\u2026', '...'
    $Text = $Text -replace '[^\x00-\x7F]', '?'
    $Text = $Text -replace '#>', '# >' -replace '<#', '< #'
    $Text = $Text -replace "`r", ''

    # Fenced code blocks (such as example responses) are kept without the fences & with their indentation
    $InFence = $false
    $Lines = foreach ($Line in ($Text -split "`n")) {
        if ($Line.Trim() -match '^```') { $InFence = -not $InFence; continue }
        $Line = $Line -replace '`', "'"
        if ($InFence) { $Line = $Line.TrimEnd() -replace '\t', '    ' }
        else { $Line = $Line.Trim() -replace '\s{2,}', ' ' }
        # A leading .WORD would be read as a help keyword
        $Line -replace '^(\s*)\.(?=[A-Za-z])', '$1Note: .'
    }

    $Result = New-Object System.Collections.Generic.List[string]
    foreach ($Line in $Lines) {
        if ($Line -eq '' -and ($Result.Count -eq 0 -or $Result[$Result.Count - 1] -eq '')) { continue }
        $Result.Add($Line)
    }
    while ($Result.Count -gt 0 -and $Result[$Result.Count - 1] -eq '') { $Result.RemoveAt($Result.Count - 1) }

    return ($Result -join "`n")
}

function Format-HelpBlock {
    param ([string]$Text, [int]$Indent = 8)
    $Pad = ' ' * $Indent
    (($Text -split "`n") | ForEach-Object { if ($_ -eq '') { '' } else { $Pad + $_ } }) -join "`n"
}

function ConvertTo-CategoryName {
    param ([string]$Tag)

    # The tags of the spec are the folder names of the 1.x versions, such as Configuration Interfaces = ConfigurationInterfaces
    return (ConvertTo-PascalCase -Text $Tag)
}

function ConvertTo-FunctionNoun {
    param (
        [string]$Path,
        [bool]$InlineParameters
    )

    $Segments = $Path.Trim('/') -split '/'

    $Parts  = [System.Collections.Generic.List[string]]::new()

    $Last   = $Segments.Count - 1
    $Index  = 0
    $Previous = ''

    foreach ($Segment in $Segments) {

        if ($Segment -match '^\{(.+)\}$') {

            $ParamName = $Matches[1]
            if ($Index -eq $Last -or $InlineParameters) {
                if ($ParamName -match '(?i)^(.*[_-])?(id|fk)$' -and $Index -eq $Last) { $Parts.Add('ById') }
                else { $Parts.Add('By' + (ConvertTo-PascalCase -Text $ParamName)) }
            }

        }
        elseif ($Segment -match '^v\d+$' -and $Index -eq 0) { }
        else {

            $Pascal = ConvertTo-PascalCase -Text ($Segment -creplace '^get(?=[A-Z])', '')
            if ($Pascal -and $Pascal -ne $Previous) { $Parts.Add($Pascal) }
            $Previous = $Pascal

        }

        $Index++

    }

    return ($Parts -join '')
}

function Get-SampleValue {
    param ($Parameter)

    if ($Parameter.Enum) { return "'$($Parameter.Enum[0])'" }

    switch -Regex ($Parameter.PsType) {
        '^\[bool'       { return '$true' }
        '^\[(System\.Nullable\[)?int64'      { return '12345' }
        '^\[double'     { return '1' }
        '^\[datetime'   { return "'2026-01-01T00:00:00Z'" }
        '^\[hashtable'  { return '@{}' }
        '^\[object'     { return '@{}' }
    }

    if ($Parameter.ApiName -match '(?i)id(s)?$') { return "'12345'" }

    return "'Example'"
}

function Get-OrdinalSortedItem {
    # Culture independent sorting so that Windows, Linux, & macOS generate identical files
    param (
        [object[]]$Items,
        [scriptblock]$Key = { $_ }
    )

    if ($Items.Count -le 1) { return $Items }

    $Keys   = [string[]]@($Items | ForEach-Object { "$(& $Key)" })
    $Order  = [int[]]@(0..($Items.Count - 1))
    [System.Array]::Sort($Keys, $Order, [System.StringComparer]::Ordinal)

    return @($Order | ForEach-Object { $Items[$_] })
}

function Resolve-SchemaRef {
    # Follows a $ref (such as #/components/schemas/Device) to the object it points to
    param ($Schema)

    $Depth = 0
    while ($Schema -and $Schema -is [System.Collections.IDictionary] -and $Schema.Contains('$ref') -and $Depth -lt 10) {

        $Target = $Spec
        foreach ($Part in ($Schema['$ref'] -replace '^#/', '' -split '/')) {
            if ($Target -is [System.Collections.IDictionary] -and $Target.Contains($Part)) { $Target = $Target[$Part] } else { return $null }
        }

        $Schema = $Target
        $Depth++

    }

    return $Schema
}

function Get-RequestBody {
    # Returns the json schema of the request body of an operation
    param ($Operation)

    $Body = Resolve-SchemaRef -Schema $Operation.requestBody
    if (-not $Body) { return $null }

    $Content = $Body.content
    $Media   = if ($Content -and $Content.Contains('application/json')) { $Content['application/json'] } elseif ($Content -and $Content.Count) { $Content[@($Content.Keys)[0]] }

    return [PSCustomObject]@{
        Required    = [bool]$Body.required
        Description = $Body.description
        Schema      = Resolve-SchemaRef -Schema $Media.schema
    }
}

function Get-BodyHelp {
    # Lists the attributes of a JSON:API request body so that the -Data parameter is documented
    param ($Body)

    $Schema = $Body.Schema
    $Lines  = [System.Collections.Generic.List[string]]::new()
    $Indent = ''

    # JSON:API body = { data: { type, attributes: { ... } } } or { data: [ { type, attributes: { ... } } ] }
    if ($Schema -and $Schema.properties -and $Schema.properties.Contains('data')) {
        $DataSchema = Resolve-SchemaRef -Schema $Schema.properties['data']
        if ($DataSchema.type -eq 'array') { $DataSchema = Resolve-SchemaRef -Schema $DataSchema.items }
        $Attributes = if ($DataSchema.properties -and $DataSchema.properties.Contains('attributes')) { Resolve-SchemaRef -Schema $DataSchema.properties['attributes'] } else { $null }
        $TypeSchema = if ($DataSchema.properties -and $DataSchema.properties.Contains('type')) { Resolve-SchemaRef -Schema $DataSchema.properties['type'] } else { $null }
        $TypeName   = @($TypeSchema.enum) | Select-Object -First 1
        if ($TypeName) { $Lines.Add("- type (string) - $TypeName") }
        $Schema = $Attributes
        if ($Lines.Count -and $Schema -and $Schema.properties) { $Lines.Add('- attributes (object):'); $Indent = '  ' }
    }

    if ($Schema -and $Schema.properties) {

        foreach ($Name in (Get-OrdinalSortedItem -Items @($Schema.properties.Keys) | Select-Object -First 30)) {

            $Property   = Resolve-SchemaRef -Schema $Schema.properties[$Name]
            $Type       = if ($Property.type) { $Property.type } elseif ($Property.properties) { 'object' } else { 'any' }
            $Text       = (ConvertTo-HelpText -Text $Property.description) -split "`n" | Select-Object -First 1
            if ($Text.Length -gt 160) { $Text = $Text.Substring(0, 157) + '...' }

            $Lines.Add("$Indent- $Name ($Type)$(if ($Text) { ' - ' + $Text })")

        }

    }

    return ($Lines -join "`n")
}

function Get-WriteVerb {
    # GET = Get, POST = New, PUT\PATCH = Set, DELETE = Remove
    param (
        [string]$Method
    )

    switch ($Method) {
        'POST'      { return 'New' }
        'DELETE'    { return 'Remove' }
        default     { return 'Set' }
    }
}

function ConvertTo-PsType {
    # Converts an OpenAPI schema type to a PowerShell type
    param ($Schema)

    $Type   = $Schema.type
    $Format = $Schema.format
    $Items  = Resolve-SchemaRef -Schema $Schema.items

    switch ($Type) {
        'integer'   { return '[int64]' }
        'number'    { return '[double]' }
        'boolean'   { return '[bool]' }
        'object'    { return '[hashtable]' }
        'array'     {
            switch ($Items.type) {
                'integer'   { return '[int64[]]' }
                'number'    { return '[double[]]' }
                'boolean'   { return '[bool[]]' }
                default     { return '[string[]]' }
            }
        }
        default     { if ($Format -eq 'date-time') { return '[datetime]' } else { return '[string]' } }
    }
}

function Get-SchemaEnum {
    param ($Schema)

    $Items  = Resolve-SchemaRef -Schema $Schema.items
    $Enum   = if ($Schema.type -eq 'array') { $Items.enum } else { $Schema.enum }
    $Enum   = @($Enum | Where-Object { $null -ne $_ } | ForEach-Object { "$_" } | Select-Object -Unique)
    if ($Enum.Count -gt 0 -and ($Enum | Where-Object { $_ -match "[\r\n]" })) { $Enum = @() }

    return ,$Enum
}

function Test-FlatBody {
    # A request body is generated as parameters when it is an object with only simple properties
    param ($Body)

    $Schema = $Body.Schema
    if (-not $Schema -or -not $Schema.properties -or $Schema.properties.Count -eq 0) { return $false }

    foreach ($Name in $Schema.properties.Keys) {
        $Property = Resolve-SchemaRef -Schema $Schema.properties[$Name]
        if ($Property.type -notin 'string', 'integer', 'number', 'boolean', 'array') { return $false }
        if ($Property.type -eq 'array' -and (Resolve-SchemaRef -Schema $Property.items).type -notin 'string', 'integer', 'number', 'boolean') { return $false }
    }

    return $true
}

function Get-ParameterModel {
    param (
        $Operation,
        [string]$Path
    )

    $Parameters = [System.Collections.Generic.List[object]]::new()

    foreach ($Parameter in @($Operation.parameters)) {

        $Parameter = Resolve-SchemaRef -Schema $Parameter
        if ($null -eq $Parameter) { continue }

        $ApiName    = $Parameter.name
        $In         = $Parameter.in
        $Schema     = Resolve-SchemaRef -Schema $Parameter.schema

        # The spec documents some request body attributes as query parameters, such as data[attributes][id]
        if ($In -eq 'query' -and $ApiName -match '^data\[') { continue }

        $Name = ConvertTo-PascalCase -Text $ApiName

        if ($In -eq 'query' -and ($CommonParameters -contains $Name -or $AutomaticVariables -contains $Name)) { $Name = $Name + 'Value' }

        # The spec uses both filter[organization_id] & filter[organization-id], only the first one is used
        if ($Parameters | Where-Object { $_.Name -ieq $Name }) { continue }

        # Values that are documented as "Allowed values: `a`, `b`" (such as sort & include) get tab completion
        $Completer = @()
        if ("$($Parameter.description)" -match 'Allowed values:\s*(?<Values>(`[^`]+`[,\s]*)+)') {
            $Completer = @([regex]::Matches($Matches['Values'], '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value })
            if ($ApiName -eq 'sort') { $Completer = @($Completer) + @($Completer | ForEach-Object { "-$_" }) }
            $Completer = @($Completer | Where-Object { $_ -match '^[A-Za-z0-9_.\-]+$' } | Select-Object -Unique)
        }

        $PsType = ConvertTo-PsType -Schema $Schema
        # ITGlue IDs are integers, some path IDs are documented as strings
        if ($In -eq 'path' -and $ApiName -match '(^|_)id$' -and $PsType -eq '[string]' -and -not $Schema.enum) { $PsType = '[int64]' }
        $Enum   = Get-SchemaEnum -Schema $Schema

        $Min = $Schema.minimum
        $Max = $Schema.maximum
        $UseRange = ($PsType -in '[int64]','[int64[]]') -and ($null -ne $Min) -and ($null -ne $Max) -and ("$Min" -match '^-?\d+$') -and ("$Max" -match '^-?\d+$')

        $Description = ConvertTo-HelpText -Text $Parameter.description
        if (-not $Description -and $ParameterHelpMap.ContainsKey($ApiName)) { $Description = $ParameterHelpMap[$ApiName] }
        if (-not $Description) {
            $Description = if ($ApiName -match '^filter\[(?<Field>.+)\]$') { "Filter by $($Matches['Field'] -replace '\]\[', ' ' -replace '[_-]', ' ')" }
                           else { "Defines the $ApiName value" }
        }
        if ($null -ne $Schema.default -and "$($Schema.default)" -ne '') { $Description += "`n`nDefault value: $($Schema.default)" }

        $Parameters.Add([PSCustomObject]@{
            Name        = $Name
            ApiName     = $ApiName
            In          = $In
            PsType      = $PsType
            Mandatory   = ($In -eq 'path') -or ($Parameter.required -eq $true)
            Enum        = $Enum
            Completer   = $Completer
            Range       = if ($UseRange) { @($Min, $Max) } else { $null }
            Description = $Description
        })

    }

    $RequestBody = Get-RequestBody -Operation $Operation
    if ($RequestBody -and (Test-FlatBody -Body $RequestBody)) {

        # Every property of a flat request body is a parameter
        $Required = @($RequestBody.Schema.required)

        foreach ($ApiName in (Get-OrdinalSortedItem -Items @($RequestBody.Schema.properties.Keys))) {

            $Property       = Resolve-SchemaRef -Schema $RequestBody.Schema.properties[$ApiName]
            $Description    = ConvertTo-HelpText -Text $Property.description
            if (-not $Description -and $ParameterHelpMap.ContainsKey($ApiName)) { $Description = $ParameterHelpMap[$ApiName] }
            if (-not $Description) { $Description = "Defines the $ApiName property of the request body" }

            # A nullable number can be sent as null, such as a bandwidth limit that is removed
            $PsType = ConvertTo-PsType -Schema $Property
            if ($Property.nullable -eq $true -and $PsType -in '[int64]', '[double]') { $PsType = "[System.Nullable[$($PsType.Trim('[]'))]]" }

            $Parameters.Add([PSCustomObject]@{
                Name        = ConvertTo-PascalCase -Text $ApiName
                ApiName     = $ApiName
                In          = 'body'
                PsType      = $PsType
                Mandatory   = $Required -contains $ApiName
                Enum        = Get-SchemaEnum -Schema $Property
                Range       = $null
                Description = $Description
            })

        }

    }
    elseif ($RequestBody) {

        $Description = "Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string`n`n" +
                       "The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. " +
                       "An object with a single data property & a JSON string are sent as is"
        $BodyDescription = ConvertTo-HelpText -Text $RequestBody.Description
        if ($BodyDescription) { $Description += "`n`n$BodyDescription" }
        $BodyHelp = Get-BodyHelp -Body $RequestBody
        if ($BodyHelp) { $Description += "`n`nBody properties:`n$BodyHelp" }

        $Parameters.Add([PSCustomObject]@{
            Name        = 'Data'
            ApiName     = $null
            In          = 'data'
            PsType      = '[object]'
            # A write request without a body changes nothing
            Mandatory   = $true
            Enum        = @()
            Range       = $null
            Description = $Description
        })

    }

    # A path parameter that the spec does not declare
    foreach ($PathName in ([regex]::Matches($Path, '\{([^}]+)\}') | ForEach-Object { $_.Groups[1].Value })) {
        if (-not ($Parameters | Where-Object { $_.In -eq 'path' -and $_.ApiName -eq $PathName })) {
            $Parameters.Add([PSCustomObject]@{
                Name        = ConvertTo-PascalCase -Text $PathName
                ApiName     = $PathName
                In          = 'path'
                PsType      = $(if ($PathName -match '(^|_)id$') { '[int64]' } else { '[string]' })
                Mandatory   = $true
                Enum        = @()
                Range       = $null
                Description = "Defines the $PathName value"
            })
        }
    }

    # Path parameters are ordered (& positioned) as they appear in the path, such as {organization_id} before {id}
    $PathParameters = @(Get-OrdinalSortedItem -Items @($Parameters | Where-Object In -eq 'path') -Key { '{0:D4}' -f $Path.IndexOf("{$($_.ApiName)}") })

    # A query or body parameter that shares its name with a path parameter is renamed
    foreach ($Parameter in ($Parameters | Where-Object { $_.In -ne 'path' })) {
        if ($PathParameters | Where-Object { $_.Name -ieq $Parameter.Name }) { $Parameter.Name = $Parameter.Name + 'Filter' }
    }

    $Header     = @($Parameters | Where-Object In -eq 'header')
    $Body       = @($Parameters | Where-Object { $_.In -in 'body', 'data' })
    $Query      = @(Get-OrdinalSortedItem -Items @($Parameters | Where-Object In -eq 'query') -Key { $_.Name.ToLowerInvariant() })

    # Binary responses (such as screenshots) can be saved to a file
    $Success    = $Operation.responses['200']
    $IsBinary   = [bool]($Success -and $Success.content -and ($Success.content.Keys | Where-Object { $_ -match '^image/|octet-stream' }))

    return [PSCustomObject]@{
        PathParameters      = $PathParameters
        HeaderParameters    = $Header
        BodyParameters      = $Body
        QueryParameters     = $Query
        HasPaging           = [bool]($Query | Where-Object { $_.ApiName -eq 'page[number]' })
        HasPerPage          = [bool]($Query | Where-Object { $_.ApiName -eq 'page[size]' })
        IsBinary            = $IsBinary
        RenamedParameters   = @($Query | Where-Object { ($_.Name.Substring(0,1).ToLowerInvariant() + $_.Name.Substring(1)) -cne $_.ApiName })
        OrderedParameters   = @(
                                $PathParameters
                                $Header | Where-Object Mandatory
                                $Body | Where-Object Mandatory
                                $Query | Where-Object Mandatory
                                $Body | Where-Object { -not $_.Mandatory }
                                $Query | Where-Object { -not $_.Mandatory }
                                $Header | Where-Object { -not $_.Mandatory }
                            ) | Where-Object { $_ }
    }
}

function Get-MemberCode {
    # Creates the code that builds the request for one endpoint of a function
    param (
        $Member,
        [string]$Pad,
        $BodyAttributes
    )

    $Model      = $Member.Model
    $Endpoint   = $Member.Endpoint
    $Lines      = [System.Collections.Generic.List[string]]::new()

    $UriTemplate = $Endpoint.Path
    foreach ($PathParameter in $Model.PathParameters) {
        $UriTemplate = $UriTemplate.Replace("{$($PathParameter.ApiName)}", "`$([System.Uri]::EscapeDataString(`$$($PathParameter.Name)))")
    }
    $Lines.Add("$Pad`$ResourceUri = `"$UriTemplate`"")

    $UseAttributes = $BodyAttributes -and ($BodyAttributes.Sets -contains $Member.SetName) -and ($Model.BodyParameters | Where-Object In -eq 'data')

    $ExcludeNames = @(
        $Model.PathParameters + $Model.HeaderParameters + $Model.BodyParameters | ForEach-Object { "'$($_.Name)'" }
        if ($UseAttributes) { $BodyAttributes.Attributes | ForEach-Object { "'$($_.Name)'" } }
    )
    $UriCall = "$Pad`$UriParameters = Get-$($Prefix)UriParameter -BoundParameter `$PSBoundParameters"
    if ($ExcludeNames.Count) { $UriCall += " -Exclude $($ExcludeNames -join ', ')" }
    if ($Model.RenamedParameters.Count) {
        $UriCall += " -NameMap @{ $(($Model.RenamedParameters | ForEach-Object { "'$($_.Name)' = '$($_.ApiName)'" }) -join '; ') }"
    }
    $Lines.Add($UriCall)

    if ($Model.HasPaging -and $Model.HasPerPage) {
        $Lines.Add("${Pad}if (`$AllResults -and -not `$PSBoundParameters.ContainsKey('PageSize')) { `$UriParameters['page[size]'] = $AllResultsPageSize }")
    }

    foreach ($HeaderParameter in $Model.HeaderParameters) {
        $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('$($HeaderParameter.Name)')) { `$RequestHeaders['$($HeaderParameter.ApiName)'] = `$$($HeaderParameter.Name) }")
    }

    foreach ($BodyParameter in $Model.BodyParameters) {
        if ($BodyParameter.In -eq 'data' -and $UseAttributes) {
            # The convenience parameters of the 1.x versions build the body when -Data is not used
            $Names = @($BodyAttributes.Attributes | ForEach-Object { $_.Name })
            $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('Data')) { `$HasData = `$true; `$RequestData = `$Data }")
            if ($BodyAttributes.PerItem) {
                $Attribute = @($BodyAttributes.Attributes)[0]
                $Lines.Add("${Pad}elseif (`$PSBoundParameters.ContainsKey('$($Attribute.Name)')) {")
                $Lines.Add("${Pad}    `$HasData = `$true")
                $Lines.Add("${Pad}    `$RequestData = @(foreach (`$Item in `$$($Attribute.Name)) { @{ type = '$($BodyAttributes.Type)'; attributes = @{ '$($Attribute.ApiName)' = `$Item } } })")
                $Lines.Add("${Pad}}")
                $Lines.Add("${Pad}else { throw `"[ `$FunctionName ] - Define -Data or -$($Attribute.Name)`" }")
                continue
            }
            $Lines.Add("${Pad}else {")
            $Lines.Add("${Pad}    `$Attributes = @{}")
            foreach ($Attribute in $BodyAttributes.Attributes) {
                $Value = if ($Attribute.PsType -eq '[switch]') { "`$$($Attribute.Name).IsPresent" } else { "`$$($Attribute.Name)" }
                $Lines.Add("${Pad}    if (`$PSBoundParameters.ContainsKey('$($Attribute.Name)')) { `$Attributes['$($Attribute.ApiName)'] = $Value }")
            }
            $Lines.Add("${Pad}    if (`$Attributes.Count -eq 0) { throw `"[ `$FunctionName ] - Define -Data or at least one of -$($Names -join ', -')`" }")
            $Lines.Add("${Pad}    `$HasData = `$true")
            $Lines.Add("${Pad}    `$RequestData = @{ type = '$($BodyAttributes.Type)'; attributes = `$Attributes }")
            $Lines.Add("${Pad}}")
        }
        elseif ($BodyParameter.In -eq 'data') {
            $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('Data')) { `$HasData = `$true; `$RequestData = `$Data }")
        }
        else {
            $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('$($BodyParameter.Name)')) { `$HasData = `$true; `$RequestData['$($BodyParameter.ApiName)'] = `$$($BodyParameter.Name) }")
        }
    }

    return $Lines
}

#EndRegion  [ Helper Functions ]

#Region     [ Read Spec ]

Write-Verbose " - (1/5) - $(Get-Date -Format MM-dd-HH:mm) - Reading OpenAPI spec"

$Spec = Get-Content -Path $JsonSpec -Raw | ConvertFrom-Json -AsHashtable -Depth 100

# Private functions, they can not be reused as public function names
$PrivateFiles       = @(Get-OrdinalSortedItem -Items @(Get-ChildItem -Path $PrivatePath -Filter '*.ps1' -Recurse) -Key { $_.FullName -replace '\\', '/' })
$PrivateFunctions   = foreach ($File in $PrivateFiles) {
    $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
    $Defined = $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }
    foreach ($Function in $Defined) { [PSCustomObject]@{ Name = $Function.Name; File = $File } }
}

$Endpoints      = [System.Collections.Generic.List[object]]::new()
$HeadEndpoints  = [System.Collections.Generic.List[object]]::new()

foreach ($Path in (Get-OrdinalSortedItem -Items @($Spec.paths.Keys))) {
    foreach ($Method in 'get','post','put','patch','delete','head') {

        $Operation = $Spec.paths[$Path][$Method]
        if (-not $Operation) { continue }

        $Tag        = if ($Operation.tags) { @($Operation.tags)[0] } else { 'Other' }
        $Summary    = ((ConvertTo-HelpText -Text $Operation.summary) -split "`n")[0]

        if ($Method -eq 'head') {
            $HeadEndpoints.Add([PSCustomObject]@{ Path = $Path; Method = 'HEAD'; Category = ConvertTo-CategoryName -Tag $Tag; Summary = $Summary })
            continue
        }

        $IsWrite = $Method -ne 'get'
        $Verb    = if ($IsWrite) { Get-WriteVerb -Method $Method.ToUpper() } else { 'Get' }

        $Endpoints.Add([PSCustomObject]@{
            Path        = $Path
            Method      = $Method.ToUpper()
            Operation   = $Operation
            Tag         = $Tag
            Category    = ConvertTo-CategoryName -Tag $Tag
            Summary     = $Summary
            IsWrite     = $IsWrite
            Verb        = $Verb
            Function    = $null
            SetName     = $null
            Mapped      = $false
        })

    }
}

foreach ($Endpoint in $Endpoints) {
    $Endpoint | Add-Member -NotePropertyName Model -NotePropertyValue (Get-ParameterModel -Operation $Endpoint.Operation -Path $Endpoint.Path)
}

#EndRegion  [ Read Spec ]

#Region     [ Function Names ]

Write-Verbose " - (2/5) - $(Get-Date -Format MM-dd-HH:mm) - Creating unique function names"

$Reserved = @($PrivateFunctions.Name)

# Only the endpoints that are not in the name map get a generated function name
$NamedEndpoints = @($Endpoints | Where-Object { -not $FunctionNameMap.ContainsKey("$($_.Method) $($_.Path)") })

foreach ($Endpoint in $NamedEndpoints) { $Endpoint.Function = "$($Endpoint.Verb)-$Prefix" + (ConvertTo-FunctionNoun -Path $Endpoint.Path -InlineParameters $false) }

# Paths that only differ by a path parameter need the parameter in the name
$Duplicates = $NamedEndpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    foreach ($Endpoint in $Group.Group) { $Endpoint.Function = "$($Endpoint.Verb)-$Prefix" + (ConvertTo-FunctionNoun -Path $Endpoint.Path -InlineParameters $true) }
}

# Different methods with the same verb (such as PUT & PATCH) need the method in the name
$Duplicates = $NamedEndpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    if (($Group.Group.Method | Select-Object -Unique).Count -gt 1) {
        foreach ($Endpoint in $Group.Group) { $Endpoint.Function = $Endpoint.Function + (ConvertTo-PascalCase -Text $Endpoint.Method.ToLowerInvariant()) }
    }
}

$Duplicates = $NamedEndpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    foreach ($Endpoint in $Group.Group) { $Endpoint.Function = $Endpoint.Function + (ConvertTo-PascalCase -Text $Endpoint.Tag) }
}

$Duplicates = $NamedEndpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
if ($Duplicates) { throw "Unable to create unique function names for [ $($Duplicates.Name -join ', ') ]" }

#EndRegion  [ Function Names ]

#Region     [ Combine Endpoints ]

Write-Verbose " - (3/5) - $(Get-Date -Format MM-dd-HH:mm) - Combining list & single item endpoints"

# Endpoints in the name map use the defined function name & parameter set
foreach ($Endpoint in $Endpoints) {
    $Key = "$($Endpoint.Method) $($Endpoint.Path)"
    if ($FunctionNameMap.ContainsKey($Key)) {
        $Endpoint.Function  = $FunctionNameMap[$Key].Name
        $Endpoint.SetName   = $FunctionNameMap[$Key].Set
        $Endpoint.Mapped    = $true
    }
}

# Any other endpoint is combined with its single item endpoint, such as /things & /things/{id}
foreach ($Endpoint in ($Endpoints | Where-Object { -not $_.Mapped -and $_.Path -notmatch '\}$' })) {

    $Child = $Endpoints | Where-Object {
        -not $_.Mapped -and -not $_.SetName -and $_.Path -match '^(?<parent>.+)/\{[^/{}]+\}$' -and $Matches['parent'] -eq $Endpoint.Path -and
        $_.Method -eq $Endpoint.Method -and $_.Category -eq $Endpoint.Category -and -not $_.IsWrite
    } | Select-Object -First 1

    if ($Child) {
        $Child.Function     = $Endpoint.Function
        $Child.SetName      = 'ById'
        $Endpoint.SetName   = 'List'
    }

}

$Units = [System.Collections.Generic.List[object]]::new()

foreach ($Group in ($Endpoints | Group-Object -Property Function)) {

    # The default parameter set is the first member: List, Create, BulkUpdate, & BulkDestroy, then By<Parent>, ById, & By<Parent>ById
    $Members = @(Get-OrdinalSortedItem -Items @($Group.Group) -Key {
        $Rank = if ($_.SetName -in 'List', 'Create', 'BulkUpdate', 'BulkDestroy') { 0 } elseif ($_.SetName -notmatch 'Id$') { 1 } elseif ($_.SetName -eq 'ById') { 2 } else { 3 }
        "$Rank|$($_.SetName)"
    })

    if ($Members.Count -gt 1) {
        if ($Members | Where-Object { -not $_.SetName }) { throw "Every endpoint of [ $($Group.Name) ] needs a parameter set name" }
        if (($Members.SetName | Select-Object -Unique).Count -ne $Members.Count) { throw "The parameter set names of [ $($Group.Name) ] are not unique" }
        if (($Members.Method | Select-Object -Unique).Count -gt 1) { throw "The endpoints of [ $($Group.Name) ] use different methods" }
    }
    else { $Members[0].SetName = $null }

    if ($Group.Name -in $Reserved) { throw "The function name [ $($Group.Name) ] is already used by a private function" }

    $Units.Add([PSCustomObject]@{
        Function    = $Group.Name
        Method      = $Members[0].Method
        Category    = $Members[0].Category
        IsWrite     = $Members[0].IsWrite
        Members     = @($Members | ForEach-Object { [PSCustomObject]@{ Endpoint = $_; Model = $_.Model; SetName = $_.SetName } })
        DefaultSet  = $Members[0].SetName
        Aliases     = @($FunctionAliasMap[$Group.Name] | Where-Object { $_ })
    })

}

$Units = @(Get-OrdinalSortedItem -Items @($Units) -Key { "$($_.Category)|$($_.Function)" })

#EndRegion  [ Combine Endpoints ]

#Region     [ Generate Functions ]

Write-Verbose " - (4/5) - $(Get-Date -Format MM-dd-HH:mm) - Generating [ $($Units.Count) ] functions"

if ($PSCmdlet.ShouldProcess($PublicPath, 'Prepare the public function folder')) {
    if (-not (Test-Path -Path $PublicPath)) { New-Item -Path $PublicPath -ItemType Directory > $null }
}

$GeneratedFiles = [System.Collections.Generic.List[string]]::new()

foreach ($Unit in $Units) {

    $FunctionName   = $Unit.Function
    $Merged         = $Unit.Members.Count -gt 1
    $Members        = $Unit.Members
    $AllModels      = @($Members.Model)

    $PagedMembers   = @($Members | Where-Object { $_.Model.HasPaging })
    $AnyPaging      = $PagedMembers.Count -gt 0
    $AnyHeader      = [bool]($AllModels | Where-Object { $_.HeaderParameters.Count })
    $AnyBody        = [bool]($AllModels | Where-Object { $_.BodyParameters.Count })
    $AnyBinary      = [bool]($AllModels | Where-Object IsBinary)

    #Region     [ Help ]

    $Help = [System.Collections.Generic.List[string]]::new()
    $Help.Add('<#')
    $Help.Add('    .SYNOPSIS')
    $Help.Add((Format-HelpBlock -Text (($Members | ForEach-Object { if ($_.Endpoint.Summary) { $_.Endpoint.Summary.TrimEnd('.') } else { "Calls the $($_.Endpoint.Method) method of the $($_.Endpoint.Path) endpoint" } } | Select-Object -Unique) -join ' / ')))
    $Help.Add('')
    $Help.Add('    .DESCRIPTION')

    foreach ($Member in $Members) {

        $Endpoint       = $Member.Endpoint
        $Summary        = if ($Endpoint.Summary) { $Endpoint.Summary } else { "Calls the $($Endpoint.Path) endpoint" }
        $Description    = ConvertTo-HelpText -Text $Endpoint.Operation.description

        $SetPrefix = if ($Merged) { "Parameter set [ $($Member.SetName) ] - " } else { '' }
        $Help.Add((Format-HelpBlock -Text "${SetPrefix}The $FunctionName cmdlet invokes the $($Endpoint.Method) method of the $($Endpoint.Path) endpoint ($($Summary.TrimEnd('.')))"))
        $Help.Add('')
        if ($Description) {
            $Help.Add((Format-HelpBlock -Text $Description))
            $Help.Add('')
        }

        if ($Endpoint.Operation.deprecated -eq $true -or $Endpoint.Operation.summary -match 'DEPRECATED') {
            $Help.Add('        This endpoint is deprecated by ITGlue and may be removed in a future API version')
            $Help.Add('')
        }

    }

    if ($Unit.IsWrite) {
        $Help.Add('        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it')
    }
    else { $Help.RemoveAt($Help.Count - 1) }

    $Documented = @{}
    foreach ($Member in $Members) {
        foreach ($Parameter in $Member.Model.OrderedParameters) {

            if ($Documented.ContainsKey($Parameter.Name)) { continue }
            $Documented[$Parameter.Name] = $true

            $Help.Add('')
            $Help.Add("    .PARAMETER $($Parameter.Name)")
            $Help.Add((Format-HelpBlock -Text $Parameter.Description))

            if ($Parameter.Enum.Count -gt 0 -and $Parameter.Enum.Count -le 25) {
                $Help.Add('')
                $Help.Add('        Allowed values:')
                $Help.Add("        $(($Parameter.Enum | ForEach-Object { "'$_'" }) -join ', ')")
            }
            elseif ($Parameter.Enum.Count -gt 25) {
                $Help.Add('')
                $Help.Add("        Allowed values: $($Parameter.Enum.Count) values are accepted, use tab completion to view them")
            }

            if ($Parameter.PsType -like '*[[]]' -and $Parameter.In -ne 'body') {
                $Help.Add('')
                $Help.Add('        Accepts multiple values which are sent to the API as a comma separated list')
            }

        }
    }

    $BodyAttributes = $BodyAttributeMap[$FunctionName]
    foreach ($Attribute in @($BodyAttributes.Attributes | Where-Object { $_ })) {
        $Help.Add('')
        $Help.Add("    .PARAMETER $($Attribute.Name)")
        $Help.Add("        $($Attribute.Help)")
        $Help.Add('')
        $Help.Add("        Sets the $($Attribute.ApiName) attribute of the request body when -Data is not used")
        if ($Attribute.Enum) {
            $Help.Add('')
            $Help.Add('        Allowed values:')
            $Help.Add("        $(($Attribute.Enum | ForEach-Object { "'$_'" }) -join ', ')")
        }
    }

    if ($AnyPaging) {
        $Help.Add('')
        $Help.Add('    .PARAMETER AllResults')
        $Help.Add('        Returns all items from the endpoint by requesting every page of the results')
        if ($PagedMembers | Where-Object { $_.Model.HasPerPage }) {
            $Help.Add('')
            $Help.Add("        When PageSize is not defined $AllResultsPageSize items are requested with each page")
        }
    }

    if ($AnyBinary) {
        $Help.Add('')
        $Help.Add('    .PARAMETER OutFile')
        $Help.Add('        Saves the image to the defined file & returns the file object')
        $Help.Add('')
        $Help.Add('        When not defined the image is returned as a byte array')
    }

    $Help.Add('')
    $Help.Add('    .PARAMETER Raw')
    $Help.Add('        Returns the full API response (data, meta, links, & included) instead of only the data')

    foreach ($Member in $Members) {

        $Endpoint   = $Member.Endpoint
        $Model      = $Member.Model

        $MandatorySplat = ($Model.OrderedParameters | Where-Object Mandatory | ForEach-Object {
            if ($_.In -eq 'data') { '-Data @{}' }
            elseif ($_.PsType -like '*[[]]' -and -not $_.Enum) { "-$($_.Name) $(Get-SampleValue -Parameter $_), $(Get-SampleValue -Parameter $_)" }
            else { "-$($_.Name) $(Get-SampleValue -Parameter $_)" }
        }) -join ' '

        $BaseCommand = (@($FunctionName, $MandatorySplat) | Where-Object { $_ }) -join ' '

        $Help.Add('')
        $Help.Add('    .EXAMPLE')
        $Help.Add("        $BaseCommand$(if ($Endpoint.IsWrite) { ' -WhatIf' })")
        $Help.Add('')

        if ($Endpoint.IsWrite)      { $Help.Add("        Shows the $($Endpoint.Method) request to the $($Endpoint.Path) endpoint without sending it") }
        elseif ($Model.IsBinary)    { $Help.Add("        Returns the image of the $($Endpoint.Path) endpoint as a byte array") }
        else                        { $Help.Add("        Returns the result of the $($Endpoint.Path) endpoint") }

        if ($Model.IsBinary) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            # The API returns JPEG images, even for the endpoints that the spec documents as PNG
            $Help.Add("        $BaseCommand -OutFile '.\screenshot.jpg'")
            $Help.Add('')
            $Help.Add("        Saves the image of the $($Endpoint.Path) endpoint to a file")
        }

        if ($Model.HasPaging -and $Model.HasPerPage) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            $Help.Add("        $BaseCommand -PageNumber 2 -PageSize 10")
            $Help.Add('')
            $Help.Add("        Returns the second page of 10 items from the $($Endpoint.Path) endpoint")
        }

        if ($Model.HasPaging) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            $Help.Add("        $BaseCommand -AllResults")
            $Help.Add('')
            $Help.Add("        Returns every item from the $($Endpoint.Path) endpoint by requesting every page of the results")
        }

    }

    $Help.Add('')
    $Help.Add('    .NOTES')

    foreach ($Member in $Members) {
        $Help.Add("        Endpoint : $($Member.Endpoint.Method) $($Member.Endpoint.Path)")
    }

    $Help.Add('')
    $Help.Add('    .LINK')
    $Help.Add("        $GithubPageUri/site/$($Unit.Category)/$FunctionName.html")
    $Help.Add('#>')

    #EndRegion  [ Help ]

    #Region     [ Code ]

    $Binding = @()
    if ($Merged) { $Binding += "DefaultParameterSetName = '$($Unit.DefaultSet)'" }
    if ($Unit.IsWrite) { $Binding += 'SupportsShouldProcess = $true'; $Binding += "ConfirmImpact = 'High'" }

    $Code = [System.Collections.Generic.List[string]]::new()
    $Code.Add("function $FunctionName {")
    foreach ($Line in $Help) { $Code.Add($Line) }
    $Code.Add('')
    $Code.Add("    [CmdletBinding($($Binding -join ', '))]")
    if ($Unit.Aliases.Count) { $Code.Add("    [Alias($(($Unit.Aliases | ForEach-Object { "'$_'" }) -join ', '))]") }
    $Code.Add('    param (')

    $ParamLines = [System.Collections.Generic.List[string]]::new()

    # A parameter that is in more than one parameter set is only declared once
    $Declared = [ordered]@{}
    foreach ($Member in $Members) {
        $Position = 0
        foreach ($Parameter in $Member.Model.OrderedParameters) {
            $Key = $Parameter.Name.ToLowerInvariant()
            if (-not $Declared.Contains($Key)) { $Declared[$Key] = [System.Collections.Generic.List[object]]::new() }
            $Declared[$Key].Add([PSCustomObject]@{ Member = $Member; Parameter = $Parameter; Position = $(if ($Parameter.In -eq 'path') { $Position++; $Position - 1 }) })
        }
    }

    # Path parameters are listed first
    foreach ($Entries in ($Declared.Values | Sort-Object -Stable -Property { if ($_ | Where-Object { $_.Parameter.In -eq 'path' }) { 0 } else { 1 } })) {

        $First  = $Entries[0].Parameter
        $Lines  = [System.Collections.Generic.List[string]]::new()

        # The spec does not always declare the same type for a parameter (such as an id that is a string in one endpoint & an integer in another)
        $Types = @($Entries.Parameter.PsType | Select-Object -Unique)
        if ($Types.Count -eq 2 -and $Types -contains '[string]' -and $Types -contains '[int64]') {
            foreach ($Entry in $Entries) { $Entry.Parameter.PsType = '[int64]' }
        }

        if (($Entries.Parameter.PsType | Select-Object -Unique).Count -gt 1) {
            throw "The parameter [ $($First.Name) ] of [ $FunctionName ] uses different types in its parameter sets"
        }

        foreach ($Entry in $Entries) {

            $SetText = if ($Entry.Member.SetName) { ", ParameterSetName = '$($Entry.Member.SetName)'" } else { '' }

            if ($Entry.Parameter.In -eq 'path') {
                # An ID can be piped in as a number or as an object with an id property, such as the output of a Get- function
                # Every ITGlue object has an id property, so -Id is only bound from the pipeline by value (such as 12345 | Get-ITGlueOrganization)
                # because a piped object of another resource type must not be used as the ID
                $Pipeline = if ($Entry.Parameter.Name -eq 'Id') { 'ValueFromPipeline = $true' } else { 'ValueFromPipelineByPropertyName = $true' }
                $Lines.Add("        [Parameter(Mandatory = `$true, Position = $($Entry.Position), $Pipeline$SetText)]")
            }
            else {
                # -Data is optional in the parameter sets that have convenience parameters that build the body
                $Mandatory = $Entry.Parameter.Mandatory
                if ($Entry.Parameter.In -eq 'data' -and $BodyAttributes -and ($BodyAttributes.Sets -contains $Entry.Member.SetName)) { $Mandatory = $false }
                $Lines.Add("        [Parameter(Mandatory = `$$($Mandatory.ToString().ToLower())$SetText)]")
            }

        }

        $ParameterAliases = [System.Collections.Generic.List[string]]::new()

        $PathEntry = $Entries | Where-Object { $_.Parameter.In -eq 'path' } | Select-Object -First 1

        # The api name (such as organization_id) is an alias, names with brackets (such as filter[name]) can not be used as an alias
        if ($First.ApiName -and $First.Name -ine $First.ApiName -and $First.ApiName -match '^[A-Za-z][A-Za-z0-9_]*$') { $ParameterAliases.Add("'$($First.ApiName)'") }
        foreach ($Alias in @($ParameterAliasMap["$FunctionName|$($First.Name)"] | Where-Object { $_ })) { $ParameterAliases.Add("'$Alias'") }
        if ($ParameterAliases.Count) { $Lines.Add("        [Alias($($ParameterAliases -join ', '))]") }

        if ($PathEntry) { $Lines.Add('        [ValidateNotNullOrEmpty()]') }
        elseif ($Entries | Where-Object { $_.Parameter.Mandatory -and $_.Parameter.PsType -in '[string]', '[string[]]' }) { $Lines.Add('        [ValidateNotNullOrEmpty()]') }

        if ($First.Enum.Count -gt 0) { $Lines.Add("        [ValidateSet($(($First.Enum | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }) -join ', '))]") }
        if ($First.Range) { $Lines.Add("        [ValidateRange($($First.Range[0]), $($First.Range[1]))]") }
        if ($First.ApiName -eq 'page[number]') { $Lines.Add('        [ValidateRange(1, [int64]::MaxValue)]') }
        if ($First.ApiName -eq 'page[size]') { $Lines.Add('        [ValidateRange(1, 1000)]') }
        if ($First.Completer.Count -gt 0 -and $First.Enum.Count -eq 0) {
            $Lines.Add("        [ArgumentCompleter({ @($(($First.Completer | ForEach-Object { "'$_'" }) -join ', ')) | Where-Object { `$_ -like `"`$(`$args[2])*`" } })]")
        }

        $Lines.Add("        $($First.PsType)`$$($First.Name)")
        $ParamLines.Add(($Lines -join "`n"))

    }

    foreach ($Attribute in @($BodyAttributes.Attributes | Where-Object { $_ })) {
        $Lines = [System.Collections.Generic.List[string]]::new()
        foreach ($SetName in $BodyAttributes.Sets) {
            $SetText = if ($SetName) { ", ParameterSetName = '$SetName'" } else { '' }
            $Lines.Add("        [Parameter(Mandatory = `$false$SetText)]")
        }
        if ($Attribute.Alias) { $Lines.Add("        [Alias($(($Attribute.Alias | ForEach-Object { "'$_'" }) -join ', '))]") }
        if ($Attribute.PsType -eq '[string]') { $Lines.Add('        [ValidateNotNullOrEmpty()]') }
        if ($Attribute.Enum) { $Lines.Add("        [ValidateSet($(($Attribute.Enum | ForEach-Object { "'$_'" }) -join ', '))]") }
        $Lines.Add("        $($Attribute.PsType)`$$($Attribute.Name)")
        $ParamLines.Add(($Lines -join "`n"))
    }

    if ($AnyBinary) {
        $BinarySets = @($Members | Where-Object { $_.Model.IsBinary })
        $Lines = foreach ($BinaryMember in $BinarySets) {
            $SetText = if ($BinaryMember.SetName) { ", ParameterSetName = '$($BinaryMember.SetName)'" } else { '' }
            "        [Parameter(Mandatory = `$false$SetText)]"
        }
        $ParamLines.Add((@($Lines) + '        [ValidateNotNullOrEmpty()]' + '        [string]$OutFile') -join "`n")
    }

    if ($AnyPaging) {
        $Lines = foreach ($PagedMember in $PagedMembers) {
            $SetText = if ($PagedMember.SetName) { ", ParameterSetName = '$($PagedMember.SetName)'" } else { '' }
            "        [Parameter(Mandatory = `$false$SetText)]"
        }
        $ParamLines.Add((@($Lines) + '        [switch]$AllResults') -join "`n")
    }

    $ParamLines.Add("        [Parameter(Mandatory = `$false)]`n        [switch]`$Raw")

    $Code.Add(($ParamLines -join ",`n`n"))
    $Code.Add('    )')
    $Code.Add('')
    $Code.Add('    begin {')
    $Code.Add('')
    $Code.Add('        $FunctionName   = $MyInvocation.MyCommand.Name')
    $Code.Add('        $ParameterName  = $FunctionName + ''_Parameters'' -replace ''-'',''_''')
    $Code.Add('')
    $Code.Add('    }')
    $Code.Add('')
    $Code.Add('    process {')
    $Code.Add('')
    $Code.Add('        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"')
    $Code.Add('')

    if ($AnyHeader) { $Code.Add('        $RequestHeaders = @{}') }
    if ($AnyBody)   { $Code.Add('        $HasData = $false'); $Code.Add('        $RequestData = @{}') }
    if ($AnyHeader -or $AnyBody) { $Code.Add('') }

    if ($Merged) {

        $Code.Add('        switch ($PSCmdlet.ParameterSetName) {')
        foreach ($Member in ($Members | Sort-Object -Stable -Property { $_.SetName -eq $Unit.DefaultSet })) {
            $Label = if ($Member.SetName -eq $Unit.DefaultSet) { 'default' } else { "'$($Member.SetName)'" }
            $Code.Add("            $Label {")
            foreach ($Line in (Get-MemberCode -Member $Member -Pad '                ' -BodyAttributes $BodyAttributes)) { $Code.Add($Line) }
            $Code.Add('            }')
        }
        $Code.Add('        }')

    }
    else {
        foreach ($Line in (Get-MemberCode -Member $Members[0] -Pad '        ' -BodyAttributes $BodyAttributes)) { $Code.Add($Line) }
    }

    $Code.Add('')
    $Code.Add('        $InvokeParams = @{')
    $Code.Add("            Method      = '$($Unit.Method)'")
    $Code.Add('            ResourceURI = $ResourceUri')
    $Code.Add('            UriFilter   = $UriParameters')
    if ($AnyPaging) { $Code.Add('            AllResults  = $AllResults') }
    $Code.Add('            Raw         = $Raw')
    $Code.Add('        }')
    if ($AnyHeader) { $Code.Add('        if ($RequestHeaders.Count) { $InvokeParams.Headers = $RequestHeaders }') }
    if ($AnyBody)   { $Code.Add('        if ($HasData) { $InvokeParams.Data = $RequestData }') }
    if ($AnyBinary) { $Code.Add('        if ($OutFile) { $InvokeParams.OutFile = $OutFile }') }

    $Code.Add('')
    $Code.Add('        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false')
    $Code.Add('')

    if ($Unit.IsWrite) {
        $Code.Add("        if (`$PSCmdlet.ShouldProcess(`$ResourceUri, `"`$FunctionName ($($Unit.Method))`")) {")
        $Code.Add("            return Invoke-$($Prefix)Request @InvokeParams")
        $Code.Add('        }')
    }
    else {
        $Code.Add("        return Invoke-$($Prefix)Request @InvokeParams")
    }

    $Code.Add('')
    $Code.Add('    }')
    $Code.Add('')
    $Code.Add('    end {}')
    $Code.Add('')
    $Code.Add('}')

    #EndRegion  [ Code ]

    $FolderPath = Join-Path -Path $PublicPath -ChildPath $Unit.Category
    $FilePath   = Join-Path -Path $FolderPath -ChildPath "$FunctionName.ps1"

    if ($PSCmdlet.ShouldProcess($FilePath, 'Create public function')) {
        if (-not (Test-Path -Path $FolderPath)) { New-Item -Path $FolderPath -ItemType Directory > $null }
        [System.IO.File]::WriteAllText($FilePath, (($Code -join "`n") + "`n"), $Utf8NoBom)
    }

    $GeneratedFiles.Add($FilePath)

}

# Nothing is deleted. Files that are no longer generated (such as functions of an older spec) are moved to the archive folder
# because ModuleBuilder would add every file in the Public folder to the built module
$GeneratedSet = [System.Collections.Generic.HashSet[string]]::new([string[]]@($GeneratedFiles), [System.StringComparer]::OrdinalIgnoreCase)
$StaleFiles   = @(Get-ChildItem -Path $PublicPath -Recurse -File -ErrorAction SilentlyContinue | Where-Object { -not $GeneratedSet.Contains($_.FullName) })

foreach ($StaleFile in $StaleFiles) {

    $ArchiveFile = Join-Path -Path $ArchivePath -ChildPath $StaleFile.FullName.Substring($ModulePath.Length + 1)

    if ($PSCmdlet.ShouldProcess($StaleFile.FullName, "Move to [ $ArchiveFile ]")) {
        New-Item -Path (Split-Path -Path $ArchiveFile -Parent) -ItemType Directory -Force > $null
        Move-Item -Path $StaleFile.FullName -Destination $ArchiveFile -Force
    }

}

if ($StaleFiles.Count) { Write-Verbose " -       - Moved [ $($StaleFiles.Count) ] files that are no longer generated to [ $ArchivePath ]" }

#EndRegion  [ Generate Functions ]

#Region     [ Manifest & CSV ]

Write-Verbose " - (5/5) - $(Get-Date -Format MM-dd-HH:mm) - Updating module manifest & endpoints.csv"

$ModuleFileEntries = @(
    foreach ($File in $PrivateFiles) { 'Private/' + (($File.FullName.Substring($ModulePath.Length + 1)) -replace '^Private[\\/]', '' -replace '\\', '/') }
    foreach ($File in (Get-OrdinalSortedItem -Items @($GeneratedFiles) -Key { $_ -replace '\\', '/' })) { 'Public/' + (($File.Substring($PublicPath.Length + 1)) -replace '\\', '/') }
)

$NestedModules      = ($ModuleFileEntries | ForEach-Object { "                    '$_'" }) -join ",`n"
$ExportedFunctions  = (@(Get-OrdinalSortedItem -Items @((@($PrivateFunctions.Name) + @($Units.Function) | Select-Object -Unique))) | ForEach-Object { "        '$_'" }) -join ",`n"

$PrivateAliases = foreach ($File in $PrivateFiles) {
    $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
    $Defined = $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }
    foreach ($Function in $Defined) {
        foreach ($Attribute in $Function.Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' }) {
            foreach ($Argument in $Attribute.PositionalArguments) { $Argument.Value }
        }
    }
}

$AllAliases         = @(@($PrivateAliases) + @($Units.Aliases) | Where-Object { $_ } | Select-Object -Unique)
$ExportedAliases    = (@(Get-OrdinalSortedItem -Items $AllAliases) | ForEach-Object { "        '$_'" }) -join ",`n"

if ($PSCmdlet.ShouldProcess($ManifestPath, 'Update NestedModules, FunctionsToExport, & AliasesToExport')) {

    $Manifest = [System.IO.File]::ReadAllText($ManifestPath)

    $Manifest = [regex]::Replace($Manifest, '(?s)    NestedModules = .*?(?=\r?\n\r?\n    # Functions to export)', "    NestedModules = @(`n$NestedModules`n    )")
    $Manifest = [regex]::Replace($Manifest, '(?s)    FunctionsToExport = .*?(?=\r?\n\r?\n    # Cmdlets to export)', "    FunctionsToExport = @(`n$ExportedFunctions`n    )")
    $Manifest = [regex]::Replace($Manifest, '(?s)    AliasesToExport = .*?(?=\r?\n\r?\n    # List of all modules)', "    AliasesToExport = @(`n$ExportedAliases`n    )")

    [System.IO.File]::WriteAllText($ManifestPath, $Manifest, $Utf8NoBom)

}

# endpoints.csv
$CsvRows = [System.Collections.Generic.List[object]]::new()

foreach ($Function in (Get-OrdinalSortedItem -Items @($PrivateFunctions) -Key { $_.File.FullName -replace '\\', '/' })) {

    $Method = switch -Regex ($Function.Name) {
        '^(Get|Test|Invoke|ConvertTo|Import)-'          { 'GET' }
        '^Remove-'                                      { 'DELETE' }
        default                                         { 'PUT' }
    }

    $CsvRows.Add([PSCustomObject]@{ Category = 'Internal'; EndpointUri = ''; Method = $Method; Function = $Function.Name; Example = 'N/A'; Complete = 'Yes'; Notes = '' })

}

foreach ($Endpoint in (Get-OrdinalSortedItem -Items @($Endpoints) -Key { "$($_.Path)|$(@('GET','POST','PUT','PATCH','DELETE').IndexOf($_.Method))" })) {

    $Notes = [System.Collections.Generic.List[string]]::new()

    if ($Endpoint.SetName) { $Notes.Add("Parameter set $($Endpoint.SetName)") }
    if ($Endpoint.Model.IsBinary) { $Notes.Add('Binary response') }
    if ($Endpoint.IsWrite) { $Notes.Add('Write') }

    $Example = if ($ExampleMap.ContainsKey($Endpoint.Function)) { $ExampleMap[$Endpoint.Function] } else { '' }

    $CsvRows.Add([PSCustomObject]@{ Category = $Endpoint.Category; EndpointUri = $Endpoint.Path; Method = $Endpoint.Method; Function = $Endpoint.Function; Example = $Example; Complete = 'Yes'; Notes = ($Notes -join '; ') })

}

# HEAD endpoints only check if an item exists & are tracked without a function
foreach ($Endpoint in (Get-OrdinalSortedItem -Items @($HeadEndpoints) -Key { $_.Path })) {
    $CsvRows.Add([PSCustomObject]@{ Category = $Endpoint.Category; EndpointUri = $Endpoint.Path; Method = $Endpoint.Method; Function = ''; Example = ''; Complete = 'No'; Notes = 'Not generated' })
}

if ($PSCmdlet.ShouldProcess($CsvPath, 'Update endpoints.csv')) {
    # Written with LF line endings on every platform so that the generated file is identical on Windows, Linux, & macOS
    $CsvText = (@($CsvRows | ConvertTo-Csv -NoTypeInformation -UseQuotes AsNeeded) -join "`n") + "`n"
    [System.IO.File]::WriteAllText($CsvPath, $CsvText, $Utf8NoBom)
}

#EndRegion  [ Manifest & CSV ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

$MergedCount    = @($Units | Where-Object { $_.Members.Count -gt 1 }).Count
$WriteCount     = @($Units | Where-Object IsWrite).Count

Write-Output "Generated [ $($Units.Count) ] functions ([ $WriteCount ] write, [ $MergedCount ] combined) across [ $(($Units.Category | Select-Object -Unique).Count) ] categories, tracked [ $($Endpoints.Count) ] endpoints"
