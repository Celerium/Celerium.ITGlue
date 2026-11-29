function Remove-ITGlueFlexibleAssetType {
<#
    .SYNOPSIS
        Delete a flexible asset type

    .DESCRIPTION
        The Remove-ITGlueFlexibleAssetType cmdlet invokes the DELETE method of the /flexible_asset_types/{id} endpoint (Delete a flexible asset type)

        Destroys a single flexible asset type with its ID. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueFlexibleAssetType -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_asset_types/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /flexible_asset_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Remove-ITGlueFlexibleAssetType.html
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

        $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($Id))"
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
