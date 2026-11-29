function New-ITGlueLocation {
<#
    .SYNOPSIS
        Create a location / Create a location for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueLocation cmdlet invokes the POST method of the /locations endpoint (Create a location)

        Creates a new location under the specified organization. The :organization_id is specified in the URL or in the request body for '/locations' route. Returns a 201 status on success; the created object is returned the response body.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "organization_id": 1,
              "name": "Main",
              "address_1": "1550 Bryant St",
              "address_2": "7th Floor",
              "City": "San Francisco",
              "postal_code": "94103",
              "region_id": 26,
              "country_id": 84
            }
          }
        }

        Use the nested relationships route to add multiple locations to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                "name": "Main",
                "address_1": "1550 Bryant St",
                "address_2": "7th Floor",
                "City": "San Francisco",
                "postal_code": "94103",
                "region_id": 26,
                "country_id": 84
              }
            },
            {
              "type": "locations",
              "attributes": {
                "name": "IBM Nederland BV",
                "address_1": "Johan Huizingalaan 765",
                "address_2": null,
                "City": "Amsterdam",
                "postal_code": "1066 VH",
                "phone": "310205145452"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGlueLocation cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/locations endpoint (Create a location for a particular organization)

        Creates a new location under the specified organization. The :organization_id is specified in the URL or in the request body for '/locations' route. Returns a 201 status on success; the created object is returned the response body.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "organization_id": 1,
              "name": "Main",
              "address_1": "1550 Bryant St",
              "address_2": "7th Floor",
              "City": "San Francisco",
              "postal_code": "94103",
              "region_id": 26,
              "country_id": 84
            }
          }
        }

        Use the nested relationships route to add multiple locations to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                "name": "Main",
                "address_1": "1550 Bryant St",
                "address_2": "7th Floor",
                "City": "San Francisco",
                "postal_code": "94103",
                "region_id": 26,
                "country_id": 84
              }
            },
            {
              "type": "locations",
              "attributes": {
                "name": "IBM Nederland BV",
                "address_1": "Johan Huizingalaan 765",
                "address_2": null,
                "City": "Amsterdam",
                "postal_code": "1066 VH",
                "phone": "310205145452"
              }
            }
          ]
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

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueLocation -Data @{} -WhatIf

        Shows the POST request to the /locations endpoint without sending it

    .EXAMPLE
        New-ITGlueLocation -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/locations endpoint without sending it

    .NOTES
        Endpoint : POST /locations
        Endpoint : POST /organizations/{organization_id}/relationships/locations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Locations/New-ITGlueLocation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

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
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
