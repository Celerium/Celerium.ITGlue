function New-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        Create a configuration interface / Create a configuration interface for a particular configuration

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueConfigurationInterface cmdlet invokes the POST method of the /configuration_interfaces endpoint (Create a configuration interface)

        Creates a new configuration interface under the configuration specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple configuration interfaces to a configuration in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "LAN",
              "ip-address": "10.10.2.209"
            }
          }
        }

        To create multiple configuration interfaces, the JSON object will look something like:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": true,
                "name": "LAN",
                "ip-address": "10.10.2.209"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "ip-address": "10.0.1.23"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "mac-address":"D4:6A:91:13:2D:77"
              }
            }
          ]
        }

        Parameter set [ ByConfiguration ] - The New-ITGlueConfigurationInterface cmdlet invokes the POST method of the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint (Create a configuration interface for a particular configuration)

        Creates a new configuration interface under the configuration specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple configuration interfaces to a configuration in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "LAN",
              "ip-address": "10.10.2.209"
            }
          }
        }

        To create multiple configuration interfaces, the JSON object will look something like:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": true,
                "name": "LAN",
                "ip-address": "10.10.2.209"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "ip-address": "10.0.1.23"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "mac-address":"D4:6A:91:13:2D:77"
              }
            }
          ]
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

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueConfigurationInterface -Data @{} -WhatIf

        Shows the POST request to the /configuration_interfaces endpoint without sending it

    .EXAMPLE
        New-ITGlueConfigurationInterface -ConfigurationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint without sending it

    .NOTES
        Endpoint : POST /configuration_interfaces
        Endpoint : POST /configurations/{configuration_id}/relationships/configuration_interfaces

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/New-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfiguration')]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByConfiguration')]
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
            'ByConfiguration' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/configuration_interfaces"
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
