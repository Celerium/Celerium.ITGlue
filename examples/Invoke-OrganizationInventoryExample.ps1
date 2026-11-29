<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-OrganizationInventoryExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Creates an inventory of ITGlue organizations & how much documentation each one has

.DESCRIPTION
    The Invoke-OrganizationInventoryExample script creates an inventory of ITGlue organizations
    with the number of configurations, contacts, locations, & password folders of each organization

    Every request is a read-only GET request. The counts use the total-count of the JSON:API meta data
    (-Raw -PageSize 1), so each organization only needs one small request per resource

    The base URI & API key can be defined with the parameters, the Add-ITGlueBaseURI &
    Add-ITGlueAPIKey cmdlets, a saved configuration (Export-ITGlueModuleSettings), or the
    ITGLUE_BASE_URI & ITGLUE_API_KEY environment variables

.PARAMETER BaseUri
    The base URI of the ITGlue API

    By default the base URI that is already defined is used, otherwise https://api.itglue.com

.PARAMETER ApiKey
    The ITGlue API key as a SecureString

.PARAMETER OrganizationId
    Only creates an inventory of the defined organization

.PARAMETER First
    The number of organizations to include, sorted by name

    Default value: 25

.PARAMETER Path
    Saves the inventory to the defined CSV file

.EXAMPLE
    .\Invoke-OrganizationInventoryExample.ps1

    Returns an inventory of the first 25 organizations using the base URI & API key that are already defined

.EXAMPLE
    .\Invoke-OrganizationInventoryExample.ps1 -ApiKey (Read-Host -AsSecureString) -First 100 -Path .\OrganizationInventory.csv -Verbose

    Returns an inventory of the first 100 organizations & saves it to a CSV file

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://github.com/Celerium/Celerium.ITGlue

#>

#Requires -Version 5.1
<# #Requires -Modules @{ ModuleName='Celerium.ITGlue'; ModuleVersion='2.0.0' } #>

#Region     [ Parameters ]

    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$BaseUri,

        [Parameter()]
        [securestring]$ApiKey,

        [Parameter()]
        [int64]$OrganizationId,

        [Parameter()]
        [ValidateRange(1, 1000)]
        [int]$First = 25,

        [Parameter()]
        [string]$Path
    )

#EndRegion  [ Parameters ]

    Write-Verbose ''
    Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''
    Write-Verbose " - (0/3) - $(Get-Date -Format MM-dd-HH:mm) - Setting up prerequisites"

#Region     [ Prerequisites ]

    Import-Module Celerium.ITGlue -MinimumVersion 2.0.0 -Verbose:$false

    try {

        if ($BaseUri) { Add-ITGlueBaseURI -BaseURI $BaseUri }
        elseif (-not (Get-ITGlueBaseURI -WarningAction SilentlyContinue)) { Add-ITGlueBaseURI }

        if ($ApiKey) { Add-ITGlueAPIKey -ApiKeySecureString $ApiKey }

        if ((Test-ITGlueAPIKey -ErrorAction Stop).StatusCode -ne 200) {
            throw "The ITGlue base uri or API key is not correct. Run Add-ITGlueBaseURI & Add-ITGlueAPIKey to set them"
        }

    }
    catch {
        Write-Error $_
        exit 1
    }

    function Get-TotalCount {
        # Returns the total number of items of a list endpoint with a single small request
        param ([scriptblock]$Request)
        $Response = & $Request
        if ($Response.meta) { [int64]$Response.meta.'total-count' } else { @($Response.data).Count }
    }

#EndRegion  [ Prerequisites ]

    Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Getting organizations"

#Region     [ Organizations ]

    $Organizations = if ($OrganizationId) { @(Get-ITGlueOrganization -Id $OrganizationId) }
                     else { @(Get-ITGlueOrganization -Sort 'name' -PageSize $First) }

#EndRegion  [ Organizations ]

    Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Building the inventory of [ $($Organizations.Count) ] organizations"

#Region     [ Inventory ]

    $Inventory = foreach ($Organization in $Organizations) {

        $Id = $Organization.id

        [PSCustomObject]@{
            Id                  = $Id
            Name                = $Organization.attributes.name
            Type                = $Organization.attributes.'organization-type-name'
            Status              = $Organization.attributes.'organization-status-name'
            Configurations      = Get-TotalCount -Request { Get-ITGlueConfiguration -OrganizationId $Id -PageSize 1 -Raw }
            Contacts            = Get-TotalCount -Request { Get-ITGlueContact -OrganizationId $Id -PageSize 1 -Raw }
            Locations           = Get-TotalCount -Request { Get-ITGlueLocation -OrganizationId $Id -PageSize 1 -Raw }
            PasswordFolders     = Get-TotalCount -Request { Get-ITGluePasswordFolder -OrganizationId $Id -PageSize 1 -Raw }
            Updated             = $Organization.attributes.'updated-at'
        }

    }

#EndRegion  [ Inventory ]

    Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Done, found [ $(@($Inventory).Count) ] organizations"

#Region     [ Output ]

    if ($Path) { $Inventory | Export-Csv -Path $Path -NoTypeInformation }

    $Inventory

#EndRegion  [ Output ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
