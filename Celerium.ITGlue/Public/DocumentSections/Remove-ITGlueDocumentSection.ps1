function Remove-ITGlueDocumentSection {
<#
    .SYNOPSIS
        Delete a section

    .DESCRIPTION
        The Remove-ITGlueDocumentSection cmdlet invokes the DELETE method of the /documents/{document_id}/relationships/sections/{id} endpoint (Delete a section)

        Deletes the specified section and its associated polymorphic resource.

        Note: Deleting a Gallery or Step section will also delete all associated images.

        Returns 204 No Content on successful deletion.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER DocumentId
        Required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueDocumentSection -DocumentId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /documents/{document_id}/relationships/sections/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /documents/{document_id}/relationships/sections/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentSections/Remove-ITGlueDocumentSection.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('document_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DocumentId,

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

        $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($DocumentId))/relationships/sections/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'DocumentId', 'Id'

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
