function Get-ITGlueLocation {
<#
    .SYNOPSIS
        List all locations in your account / List all locations for a particular organization / Retrieve a location / Retrieve a location for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /locations endpoint (List all locations in your account)

        Returns a list of locations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "795",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "San Francisco - HQ",
                "primary": true,
                "address-1": "120 Kearny Street",
                "address-2": "Unit 508",
                "city": "San Francisco",
                "postal-code": "94108",
                "region-id": 26,
                "region-name": "California",
                "country-id": 84,
                "country-name": "United States",
                "phone": "4152132000",
                "fax": "4152132004",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(415) 213-2000",
                "formatted-fax": "(415) 213-2004"
              }
            },
            {
              "id": "796",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Detroit - Finance",
                "primary": false,
                "address-1": "2014 E Madison Street",
                "address-2": "Ste 400",
                "city": "Detroit",
                "postal-code": "98122",
                "region-id": 102,
                "region-name": "Michigan",
                "country-id": 84,
                "country-name": "United States",
                "phone": "3137182000",
                "fax": "3137182002",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(313) 718-2000",
                "formatted-fax": "(313) 718-2002"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/locations endpoint (List all locations for a particular organization)

        Returns a list of locations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "795",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "San Francisco - HQ",
                "primary": true,
                "address-1": "120 Kearny Street",
                "address-2": "Unit 508",
                "city": "San Francisco",
                "postal-code": "94108",
                "region-id": 26,
                "region-name": "California",
                "country-id": 84,
                "country-name": "United States",
                "phone": "4152132000",
                "fax": "4152132004",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(415) 213-2000",
                "formatted-fax": "(415) 213-2004"
              }
            },
            {
              "id": "796",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Detroit - Finance",
                "primary": false,
                "address-1": "2014 E Madison Street",
                "address-2": "Ste 400",
                "city": "Detroit",
                "postal-code": "98122",
                "region-id": 102,
                "region-name": "Michigan",
                "country-id": 84,
                "country-name": "United States",
                "phone": "3137182000",
                "fax": "3137182002",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(313) 718-2000",
                "formatted-fax": "(313) 718-2002"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /locations/{id} endpoint (Retrieve a location)

        Returns the details of an existing location.

        Example return value:

        {
          "data": {
            "id": "795",
            "type": "locations",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "San Francisco - HQ",
              "primary": true,
              "address-1": "120 Kearny Street",
              "address-2": "Unit 508",
              "city": "San Francisco",
              "postal-code": "94108",
              "region-id": 26,
              "region-name": "California",
              "country-id": 84,
              "country-name": "United States",
              "phone": "4152132000",
              "fax": "4152132004",
              "notes": null,
              "created-at": "2016-11-08T23:02:06.000Z",
              "updated-at": "2016-11-08T23:02:06.000Z",
              "formatted-phone": "(415) 213-2000",
              "formatted-fax": "(415) 213-2004"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/locations/{id} endpoint (Retrieve a location for a particular organization)

        Returns the details of an existing location.

        Example return value:

        {
          "data": {
            "id": "795",
            "type": "locations",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "San Francisco - HQ",
              "primary": true,
              "address-1": "120 Kearny Street",
              "address-2": "Unit 508",
              "city": "San Francisco",
              "postal-code": "94108",
              "region-id": 26,
              "region-name": "California",
              "country-id": 84,
              "country-name": "United States",
              "phone": "4152132000",
              "fax": "4152132004",
              "notes": null,
              "created-at": "2016-11-08T23:02:06.000Z",
              "updated-at": "2016-11-08T23:02:06.000Z",
              "formatted-phone": "(415) 213-2000",
              "formatted-fax": "(415) 213-2004"
            }
          }
        }

    .PARAMETER FilterCity
        Notes: Comma separated values

    .PARAMETER FilterCountryId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRegionId
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'adapters_resources', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'primary', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'primary', '-primary', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueLocation

        Returns the result of the /locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -AllResults

        Returns every item from the /locations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/locations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueLocation -Id 12345

        Returns the result of the /locations/{id} endpoint

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/locations/{id} endpoint

    .NOTES
        Endpoint : GET /locations
        Endpoint : GET /organizations/{organization_id}/relationships/locations
        Endpoint : GET /locations/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/locations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Locations/Get-ITGlueLocation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterCity,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterCountryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterRegionId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('adapters_resources', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'id', '-id', 'primary', '-primary', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
