function Get-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        List all configuration interfaces for a particular configuration / Retrieve a configuration interface

    .DESCRIPTION
        Parameter set [ ByConfiguration ] - The Get-ITGlueConfigurationInterface cmdlet invokes the GET method of the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint (List all configuration interfaces for a particular configuration)

        Returns the configuration interfaces for a specified configuration.

        Example return value:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": true,
                "name": "Ethernet Card",
                "ip-address": "10.10.1.111",
                "mac-address":"C4:7A:92:14:3D:78",
                "notes": null,
                "id": 63,
                "created-at": "2017-05-14T18:15:28.000Z",
                "updated-at": "2017-05-29T20:55:16.000Z"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": false,
                "name": "WLAN Card",
                "ip-address": "10.0.1.23",
                "mac-address":"D4:6A:91:13:2D:77",
                "notes": "Fujitsu 802.11b Wireless LAN Adapter(A)",
                "id": 64,
                "created-at": "2017-05-14T18:15:28.000Z",
                "updated-at": "2017-05-29T20:55:16.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueConfigurationInterface cmdlet invokes the GET method of the /configuration_interfaces/{id} endpoint (Retrieve a configuration interface)

        Returns the details of an existing configuration interface.

        Example return value:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": null,
              "ip-address": "10.10.2.231",
              "mac-address":"D4:6A:91:13:2D:77",
              "notes": null,
              "id": 68,
              "created-at": "2017-05-14T18:15:28.000Z",
              "updated-at": "2017-05-29T20:55:16.000Z"
            }
          }
        }

        Parameter set [ ByConfigurationById ] - The Get-ITGlueConfigurationInterface cmdlet invokes the GET method of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint (Retrieve a configuration interface)

        Returns the details of an existing configuration interface.

        Example return value:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": null,
              "ip-address": "10.10.2.231",
              "mac-address":"D4:6A:91:13:2D:77",
              "notes": null,
              "id": 68,
              "created-at": "2017-05-14T18:15:28.000Z",
              "updated-at": "2017-05-29T20:55:16.000Z"
            }
          }
        }

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterIpAddress
        Notes: Comma separated values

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
        Get-ITGlueConfigurationInterface -ConfigurationId 12345

        Returns the result of the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint

    .EXAMPLE
        Get-ITGlueConfigurationInterface -ConfigurationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint

    .EXAMPLE
        Get-ITGlueConfigurationInterface -ConfigurationId 12345 -AllResults

        Returns every item from the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueConfigurationInterface -Id 12345

        Returns the result of the /configuration_interfaces/{id} endpoint

    .EXAMPLE
        Get-ITGlueConfigurationInterface -ConfigurationId 12345 -Id 12345

        Returns the result of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint

    .NOTES
        Endpoint : GET /configurations/{configuration_id}/relationships/configuration_interfaces
        Endpoint : GET /configuration_interfaces/{id}
        Endpoint : GET /configurations/{configuration_id}/relationships/configuration_interfaces/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Get-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByConfiguration')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfiguration')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfigurationById')]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByConfigurationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [string]$FilterIpAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [ValidateSet('created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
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
                $ResourceUri = "/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByConfigurationById' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Id'
            }
            default {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterIpAddress' = 'filter[ip_address]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
