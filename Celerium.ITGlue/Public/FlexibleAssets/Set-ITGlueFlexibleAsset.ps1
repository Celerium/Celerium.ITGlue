function Set-ITGlueFlexibleAsset {
<#
    .SYNOPSIS
        Update multiple flexible assets / Update a flexible asset

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueFlexibleAsset cmdlet invokes the PATCH method of the /flexible_assets endpoint (Update multiple flexible assets)

        Updates a list of flexible assets, also known as bulk updating. Bulk updates using a nested relationships route are not supported.

        Any traits you don't specify will be deleted. Passing a null value will also delete a trait's value.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "flexible-assets",
              "attributes": {
                "id": 72,
                "traits": {
                  "name-field": "updated value"
                }
              }
            },
            {
              "type": "flexible-assets",
              "attributes": {
                "id": 73,
                "archived": true,
                "traits": {
                  "name-field": "updated value"
                }
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueFlexibleAsset cmdlet invokes the PATCH method of the /flexible_assets/{id} endpoint (Update a flexible asset)

        Updates a flexible asset in your account.

        Any traits you don't specify will be deleted. Passing a null value will also delete a trait's value.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-assets",
            "attributes": {
              "archived": true,
              "traits": {
                "domains": 569,
                "type": "Exchange 2016",
                "email-servers": [457, 676],
                "location": "On-Premises",
                "inbound-delivery": "Office 365",
                "webmail-url": "https://email.example.com"
              }
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_assets
        - attributes (object):
          - archived (boolean)
          - id (integer) - Required identifier for bulk updates
          - organization_id (integer)
          - restricted (boolean)
          - traits (object) - A hash of key value pairs for the traits of this asset. Values can be arrays. The key has to be an available field key from the specified flexible asset type.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueFlexibleAsset -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_assets endpoint without sending it

    .EXAMPLE
        Set-ITGlueFlexibleAsset -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_assets/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /flexible_assets
        Endpoint : PATCH /flexible_assets/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/Set-ITGlueFlexibleAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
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
            'ById' {
                $ResourceUri = "/flexible_assets/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/flexible_assets"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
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
