function Set-ITGlueModel {
<#
    .SYNOPSIS
        Update multiple models / Update a model / Update a model for a particular manufacturer

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueModel cmdlet invokes the PATCH method of the /models endpoint (Update multiple models)

        Updates a list of model names, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "models",
              "attributes": {
                "id": 1,
                "name": "MX64",
                "manufacturer-id": 494
              }
            },
            {
              "type": "models",
              "attributes": {
                "id": 2,
                "name": "MX80",
                "manufacturer-id": 494
              }
            },
            {
              "type": "models",
              "attributes": {
                "id": 3,
                "name": "MX42",
                "manufacturer-id": 494
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueModel cmdlet invokes the PATCH method of the /models/{id} endpoint (Update a model)

        Updates an existing model name. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "models",
            "attributes": {
              "name": "MX80",
              "manufacturer-id": 494
            }
          }
        }

        Parameter set [ ByManufacturerById ] - The Set-ITGlueModel cmdlet invokes the PATCH method of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint (Update a model for a particular manufacturer)

        Updates an existing model name. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "models",
            "attributes": {
              "name": "MX80",
              "manufacturer-id": 494
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - models
        - attributes (object):
          - id (integer) - Required identifier for bulk updates
          - manufacturer_id (integer) - Not required when using nested relationship routes
          - name (string)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ManufacturerId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueModel -Data @{} -WhatIf

        Shows the PATCH request to the /models endpoint without sending it

    .EXAMPLE
        Set-ITGlueModel -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /models/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueModel -ManufacturerId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /models
        Endpoint : PATCH /models/{id}
        Endpoint : PATCH /manufacturers/{manufacturer_id}/relationships/models/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Models/Set-ITGlueModel.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByManufacturerById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturerById')]
        [Alias('manufacturer_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ManufacturerId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByManufacturerById')]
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
                $ResourceUri = "/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByManufacturerById' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/models"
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
