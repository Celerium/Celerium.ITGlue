function Set-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        Update multiple configuration interfaces / Update a configuration interface

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configuration_interfaces endpoint (Update multiple configuration interfaces)

        Updates a list of configuration interfaces, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "id": 115,
                "primary": true,
                "name": "Ethernet",
                "ip-address": "10.10.2.254"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "id": 116,
                "name": "Public",
                "ip-address": "10.0.1.23",
                "mac-address":"D4:6A:91:13:2D:77"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configuration_interfaces/{id} endpoint (Update a configuration interface)

        Updates the details of an existing configuration interface. Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "Ethernet",
              "ip-address": "10.10.2.254",
              "mac-address":"D4:6A:91:13:2D:77"
            }
          }
        }

        Parameter set [ ByConfigurationById ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint (Update a configuration interface)

        Updates the details of an existing configuration interface. Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "Ethernet",
              "ip-address": "10.10.2.254",
              "mac-address":"D4:6A:91:13:2D:77"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_interfaces
        - attributes (object):
          - configuration_id (integer) - Not required when using nested relationship routes
          - id (integer) - Required identifier for bulk updates
          - ip_address (string) - IP4 and IP6 are supported
          - mac_address (string) - Must be a valid MAC address
          - name (string)
          - notes (string)
          - primary (boolean)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterIpAddress
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueConfigurationInterface -Data @{} -WhatIf

        Shows the PATCH request to the /configuration_interfaces endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfigurationInterface -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configuration_interfaces/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfigurationInterface -ConfigurationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /configuration_interfaces
        Endpoint : PATCH /configuration_interfaces/{id}
        Endpoint : PATCH /configurations/{configuration_id}/relationships/configuration_interfaces/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Set-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByConfigurationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfigurationById')]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByConfigurationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterIpAddress,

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
                $ResourceUri = "/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByConfigurationById' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/configuration_interfaces"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterIpAddress' = 'filter[ip_address]' }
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
