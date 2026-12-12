function Set-ITGlueFlexibleAssetField {
<#
    .SYNOPSIS
        Update multiple flexible asset fields / Update a flexible asset field

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueFlexibleAssetField cmdlet invokes the PATCH method of the /flexible_asset_fields endpoint (Update multiple flexible asset fields)

        Updates a list of fields, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 error if trying to change the kind attribute of fields that are already in use.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "id": 402,
                "order": 2,
                "name": "Type",
                "kind": "Select",
                "hint": "Select the email platform",
                "default-value": "Office 365\nExchange 2016\nExchange 2013\nExchange 2010"
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "id": 403,
                "order": 5,
                "name": "Inbound Delivery",
                "hint": "test text field bulk updated",
                "default-value": "Office 365\nGoogle\nProofpoint",
                "use-for-title": true
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueFlexibleAssetField cmdlet invokes the PATCH method of the /flexible_asset_fields/{id} endpoint (Update a flexible asset field)

        Updates the details of an existing field. Returns 422 error if trying to change the kind attribute of fields that are already in use.

        A PATCH request does not require that the entire object resource be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-asset-fields",
            "attributes":  {
              "name": "Webmail Acccess URL",
              "required": true,
              "hint": "URL used to sign in to webmail"
            }
          }
        }

        Parameter set [ ByFlexibleAssetTypeById ] - The Set-ITGlueFlexibleAssetField cmdlet invokes the PATCH method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Update a flexible asset field)

        Updates the details of an existing field. Returns 422 error if trying to change the kind attribute of fields that are already in use.

        A PATCH request does not require that the entire object resource be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-asset-fields",
            "attributes":  {
              "name": "Webmail Acccess URL",
              "required": true,
              "hint": "URL used to sign in to webmail"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_asset_fields
        - attributes (object):
          - decimals (integer) - A non-negative required value if field type is Number or Percent
          - default_value (string) - Required if field type is Select
          - expiration (boolean)
          - flexible_asset_type_id (integer) - Not required when using nested relationship routes
          - hint (string)
          - id (integer) - Required identifier for updates
          - kind (string) - Kind cannot be changed once there are traits created for the field
          - name (string)
          - order (integer)
          - required (boolean) - Indicates if the field is required for the flexible asset; it will be set to false if the field type is Header
          - show_in_list (boolean)
          - tag_type (string)
          - use_for_title (boolean) - Indicates if the field name should be added to the flexible asset name; it will be set to false if the field type is one of: Checkbox, Header, Number, Passwo...

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER FlexibleAssetTypeId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueFlexibleAssetField -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_asset_fields endpoint without sending it

    .EXAMPLE
        Set-ITGlueFlexibleAssetField -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_asset_fields/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /flexible_asset_fields
        Endpoint : PATCH /flexible_asset_fields/{id}
        Endpoint : PATCH /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Set-ITGlueFlexibleAssetField.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [Alias('flexible_asset_type_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$FlexibleAssetTypeId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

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
                $ResourceUri = "/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByFlexibleAssetTypeById' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/flexible_asset_fields"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]' }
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
