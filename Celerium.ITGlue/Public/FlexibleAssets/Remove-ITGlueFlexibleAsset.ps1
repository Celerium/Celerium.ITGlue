function Remove-ITGlueFlexibleAsset {
<#
    .SYNOPSIS
        Delete multiple flexible assets / Delete a flexible asset

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueFlexibleAsset cmdlet invokes the DELETE method of the /flexible_assets endpoint (Delete multiple flexible assets)

        Deletes one or more specified flexible assets. Returns the deleted flexible assets and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "flexible-assets",
              "attributes": {
                  "id": 2
              }
            },
            {
              "type": "flexible-assets",
              "attributes": {
                  "id": 4
              }
            }
          ]
        }

        Parameter set [ ById ] - The Remove-ITGlueFlexibleAsset cmdlet invokes the DELETE method of the /flexible_assets/{id} endpoint (Delete a flexible asset)

        Destroys a single flexible asset with its ID. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_assets
        - attributes (object):
          - id (integer)

    .PARAMETER FilterFlexibleAssetTypeId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueFlexibleAsset -Data @{} -FilterFlexibleAssetTypeId 12345 -FilterOrganizationId 12345 -WhatIf

        Shows the DELETE request to the /flexible_assets endpoint without sending it

    .EXAMPLE
        Remove-ITGlueFlexibleAsset -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_assets/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /flexible_assets
        Endpoint : DELETE /flexible_assets/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/Remove-ITGlueFlexibleAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [object]$Data,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [int64]$FilterFlexibleAssetTypeId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [string]$FilterName,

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
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/flexible_assets"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterFlexibleAssetTypeId' = 'filter[flexible_asset_type_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
