function Remove-ITGlueContactsById {
<#
    .SYNOPSIS
        Delete a contact

    .DESCRIPTION
        The Remove-ITGlueContactsById cmdlet invokes the DELETE method of the /contacts/{id} endpoint (Delete a contact)

        Destroys a single contact by its ID. Returns a 204 status code if successful, with no body - unlike DELETE /api/contacts below, which deletes several and returns them. The contact's own emails, phones, attachments, passwords, tags, related items and verification requests go with it. Configurations keep their rows and have contact_id nulled by a background job, so a configuration that referenced the contact is not deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueContactsById -Id 12345 -WhatIf

        Shows the DELETE request to the /contacts/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueContactsById.html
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

        $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))"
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
