function Remove-ITGlueConfigurationType {
<#
    .SYNOPSIS
        Delete the given configuration type

    .DESCRIPTION
        The Remove-ITGlueConfigurationType cmdlet invokes the DELETE method of the /configuration_types/{id} endpoint (Delete the given configuration type)

        Delete the given configuration type. Returns 204 if successful. Configuration types actively synced with an adapter cannot be deleted (423). Configuration types referenced by one or more configurations cannot be deleted (422); the error reports how many configurations still use the type.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueConfigurationType -Id 12345 -WhatIf

        Shows the DELETE request to the /configuration_types/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /configuration_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationTypes/Remove-ITGlueConfigurationType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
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

        $ResourceUri = "/configuration_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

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
