function New-ITGlueModel {
<#
    .SYNOPSIS
        Create a model / Create a model for a particular manufacturer

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueModel cmdlet invokes the POST method of the /models endpoint (Create a model)

        Creates a model name under the manufacturer specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple models to a manufacturer in bulk.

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

        Parameter set [ ByManufacturer ] - The New-ITGlueModel cmdlet invokes the POST method of the /manufacturers/{manufacturer_id}/relationships/models endpoint (Create a model for a particular manufacturer)

        Creates a model name under the manufacturer specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple models to a manufacturer in bulk.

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

    .PARAMETER ManufacturerId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueModel -Data @{} -WhatIf

        Shows the POST request to the /models endpoint without sending it

    .EXAMPLE
        New-ITGlueModel -ManufacturerId 12345 -Data @{} -WhatIf

        Shows the POST request to the /manufacturers/{manufacturer_id}/relationships/models endpoint without sending it

    .NOTES
        Endpoint : POST /models
        Endpoint : POST /manufacturers/{manufacturer_id}/relationships/models

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Models/New-ITGlueModel.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturer')]
        [Alias('manufacturer_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ManufacturerId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByManufacturer')]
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
            'ByManufacturer' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/models"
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
