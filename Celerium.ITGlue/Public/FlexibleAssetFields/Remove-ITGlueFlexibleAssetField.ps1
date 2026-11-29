function Remove-ITGlueFlexibleAssetField {
<#
    .SYNOPSIS
        Delete a flexible asset field

    .DESCRIPTION
        Parameter set [ ById ] - The Remove-ITGlueFlexibleAssetField cmdlet invokes the DELETE method of the /flexible_asset_fields/{id} endpoint (Delete a flexible asset field)

        Destroys a single flexible asset field with its ID. Returns a 204 status code if successful. Note that this action will cause data loss if the field is already in use.

        Parameter set [ ByFlexibleAssetTypeById ] - The Remove-ITGlueFlexibleAssetField cmdlet invokes the DELETE method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Delete a flexible asset field)

        Destroys a single flexible asset field with its ID. Returns a 204 status code if successful. Note that this action will cause data loss if the field is already in use.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER FlexibleAssetTypeId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueFlexibleAssetField -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_asset_fields/{id} endpoint without sending it

    .EXAMPLE
        Remove-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /flexible_asset_fields/{id}
        Endpoint : DELETE /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Remove-ITGlueFlexibleAssetField.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [Alias('flexible_asset_type_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$FlexibleAssetTypeId,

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
            'ByFlexibleAssetTypeById' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId', 'Id'
            }
            default {
                $ResourceUri = "/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
        }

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
