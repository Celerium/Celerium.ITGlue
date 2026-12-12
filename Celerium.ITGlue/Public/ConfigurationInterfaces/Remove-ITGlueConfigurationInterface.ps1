function Remove-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        Delete a configuration interface

    .DESCRIPTION
        The Remove-ITGlueConfigurationInterface cmdlet invokes the DELETE method of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint (Delete a configuration interface)

        Delete a configuration interface. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueConfigurationInterface -ConfigurationId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /configurations/{configuration_id}/relationships/configuration_interfaces/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Remove-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
