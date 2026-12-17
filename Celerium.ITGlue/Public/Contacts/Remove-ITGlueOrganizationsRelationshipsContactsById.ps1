function Remove-ITGlueOrganizationsRelationshipsContactsById {
<#
    .SYNOPSIS
        Delete a contact for a particular organization

    .DESCRIPTION
        The Remove-ITGlueOrganizationsRelationshipsContactsById cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Delete a contact for a particular organization)

        Destroys a single contact by its ID. Returns a 204 status code if successful, with no body - unlike DELETE /api/contacts below, which deletes several and returns them. The contact's own emails, phones, attachments, passwords, tags, related items and verification requests go with it. Configurations keep their rows and have contact_id nulled by a background job, so a configuration that referenced the contact is not deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganizationsRelationshipsContactsById -OrganizationId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/contacts/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations/{organization_id}/relationships/contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueOrganizationsRelationshipsContactsById.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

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

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'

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
