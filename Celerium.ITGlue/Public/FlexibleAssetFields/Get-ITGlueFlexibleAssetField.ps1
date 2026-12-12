function Get-ITGlueFlexibleAssetField {
<#
    .SYNOPSIS
        List all flexible asset fields for a particular flexible asset type / Retrieve a flexible asset field

    .DESCRIPTION
        Parameter set [ ByFlexibleAssetType ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint (List all flexible asset fields for a particular flexible asset type)

        Returns a list of fields for the specified flexible asset type.

        Example return value:

        {
          "data": [
            {
              "id": "401",
              "type": "flexible-asset-fields",
              "attributes": {
                  "flexible-asset-type-id": 33,
                  "order": 1,
                  "name": "Domains",
                  "kind": "Tag",
                  "hint": "Tag accepted domains for this email system",
                  "decimals": 0,
                  "default-value": "default text",
                  "tag-type": "Domains",
                  "required": true,
                  "use-for-title": false,
                  "expiration": false,
                  "show-in-list": true,
                  "name-key": "domains",
                  "created-at": "2017-10-22T00:03:48.000Z",
                  "updated-at": "2017-10-22T00:06:17.000Z"
              },
                "relationships": {
                  "flexible-asset-type": {
                    "data": {
                      "id": "33",
                      "type": "flexible-asset-types"
                    }
                  }
                }
              }
            ]
          }

        Parameter set [ ById ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_fields/{id} endpoint (Retrieve a flexible asset field)

        Returns the details of an existing field.

        Example return value:

        {
          "data": {
            "id": "401",
            "type": "flexible-asset-fields",
            "attributes": {
              "flexible-asset-type-id": 33,
              "order": 1,
              "name": "Domains",
              "kind": "Tag",
              "hint": "Tag accepted domains for this email system",
              "decimals": 0,
              "default-value": "default text",
              "tag-type": "Domains",
              "required": true,
              "use-for-title": false,
              "expiration": false,
              "show-in-list": true,
              "name-key": "domains",
              "created-at": "2017-10-22T00:03:48.000Z",
              "updated-at": "2017-10-22T00:06:17.000Z"
            },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            }
          }

        Parameter set [ ByFlexibleAssetTypeById ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Retrieve a flexible asset field)

        Returns the details of an existing field.

        Example return value:

        {
          "data": {
            "id": "401",
            "type": "flexible-asset-fields",
            "attributes": {
              "flexible-asset-type-id": 33,
              "order": 1,
              "name": "Domains",
              "kind": "Tag",
              "hint": "Tag accepted domains for this email system",
              "decimals": 0,
              "default-value": "default text",
              "tag-type": "Domains",
              "required": true,
              "use-for-title": false,
              "expiration": false,
              "show-in-list": true,
              "name-key": "domains",
              "created-at": "2017-10-22T00:03:48.000Z",
              "updated-at": "2017-10-22T00:06:17.000Z"
            },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            }
          }

    .PARAMETER FlexibleAssetTypeId
        Only required for nested relationships route

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'remote_asset_field'

        Allowed values:
        'remote_asset_field'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at', 'updated_at'

        Allowed values:
        'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345

        Returns the result of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -AllResults

        Returns every item from the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -Id 12345

        Returns the result of the /flexible_asset_fields/{id} endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345

        Returns the result of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint

    .NOTES
        Endpoint : GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields
        Endpoint : GET /flexible_asset_fields/{id}
        Endpoint : GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Get-ITGlueFlexibleAssetField.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByFlexibleAssetType')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetType')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [Alias('flexible_asset_type_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$FlexibleAssetTypeId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateSet('remote_asset_field')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateSet('created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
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
            'ById' {
                $ResourceUri = "/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByFlexibleAssetTypeById' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId', 'Id'
            }
            default {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId' -NameMap @{ 'FilterId' = 'filter[id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
