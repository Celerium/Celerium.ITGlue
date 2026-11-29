function New-ITGlueConfigurationStatus {
<#
    .SYNOPSIS
        Create a configuration status

    .DESCRIPTION
        The New-ITGlueConfigurationStatus cmdlet invokes the POST method of the /configuration_statuses endpoint (Create a configuration status)

        Creates a new configuration status in your account. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-statuses",
            "attributes": {
              "name": "Active"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_statuses
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueConfigurationStatus -Data @{} -WhatIf

        Shows the POST request to the /configuration_statuses endpoint without sending it

    .NOTES
        Endpoint : POST /configuration_statuses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationStatuses/New-ITGlueConfigurationStatus.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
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

        $ResourceUri = "/configuration_statuses"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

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
