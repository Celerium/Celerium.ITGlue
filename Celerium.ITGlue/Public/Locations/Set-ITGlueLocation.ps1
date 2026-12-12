function Set-ITGlueLocation {
<#
    .SYNOPSIS
        Update multiple locations / Update a location / Update a location for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueLocation cmdlet invokes the PATCH method of the /locations endpoint (Update multiple locations)

        Updates a list of locations, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                "id": 795,
                "name": "San Francisco - Main"
              }
            },
            {
              "type": "locations",
              "attributes": {
                "id": 796,
                "name": "North Detroit - Finance"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueLocation cmdlet invokes the PATCH method of the /locations/{id} endpoint (Update a location)

        Updates the details of an existing location. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "name": "Downtown San Francisco"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueLocation cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/locations/{id} endpoint (Update a location for a particular organization)

        Updates the details of an existing location. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "name": "Downtown San Francisco"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - locations
        - attributes (object):
          - address_1 (string)
          - address_2 (string)
          - city (string)
          - country_id (integer)
          - fax (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - phone (string)
          - postal_code (string)
          - primary (boolean)
          - region_id (integer)
          - restricted (boolean)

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

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueLocation -Data @{} -WhatIf

        Shows the PATCH request to the /locations endpoint without sending it

    .EXAMPLE
        Set-ITGlueLocation -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /locations/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueLocation -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/locations/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /locations
        Endpoint : PATCH /locations/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/locations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Locations/Set-ITGlueLocation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterCity,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterCountryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterRegionId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
