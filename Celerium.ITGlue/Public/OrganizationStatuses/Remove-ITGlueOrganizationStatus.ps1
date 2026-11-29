function Remove-ITGlueOrganizationStatus {
<#
    .SYNOPSIS
        Delete the given organization status

    .DESCRIPTION
        The Remove-ITGlueOrganizationStatus cmdlet invokes the DELETE method of the /organization_statuses/{id} endpoint (Delete the given organization status)

        Delete the given organization status. Returns 204 if successful. Statuses actively synced with an adapter cannot be deleted (423). Statuses like ('Active', 'Inactive') cannot be deleted. Statuses referenced by one or more organizations cannot be deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganizationStatus -Id 12345 -WhatIf

        Shows the DELETE request to the /organization_statuses/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /organization_statuses/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationStatuses/Remove-ITGlueOrganizationStatus.html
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

        $ResourceUri = "/organization_statuses/$([System.Uri]::EscapeDataString($Id))"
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
