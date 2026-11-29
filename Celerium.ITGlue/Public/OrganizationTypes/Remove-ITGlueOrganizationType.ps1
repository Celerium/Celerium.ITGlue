function Remove-ITGlueOrganizationType {
<#
    .SYNOPSIS
        Delete the given organization type

    .DESCRIPTION
        The Remove-ITGlueOrganizationType cmdlet invokes the DELETE method of the /organization_types/{id} endpoint (Delete the given organization type)

        Delete the given organization type. Returns 204 if successful. Types actively synced with an adapter cannot be deleted (423). Types referenced by one or more organizations cannot be deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganizationType -Id 12345 -WhatIf

        Shows the DELETE request to the /organization_types/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /organization_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/Remove-ITGlueOrganizationType.html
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

        $ResourceUri = "/organization_types/$([System.Uri]::EscapeDataString($Id))"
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
