function Publish-ITGlueDocument {
<#
    .SYNOPSIS
        Publish a document / Publish a document in the specified organization

    .DESCRIPTION
        Parameter set [ ById ] - The Publish-ITGlueDocument cmdlet invokes the PATCH method of the /documents/{id}/publish endpoint (Publish a document)

        Publishes a document by setting the published_at timestamp, the publisher information, and serializing the document's content.

        When published by a user, sets:

        - published_at: current timestamp
        - published_by: user ID
        - updated_by: user ID

        When published via API key, sets:

        - published_at: current timestamp
        - api_key_published_by: API key ID
        - api_key_updated_by: API key ID

        Returns the published document if successful.

        This endpoint does not require a request body.

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Example Organization",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Example Document",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "published-by": 1,
              "published-at": "2026-01-23T12:00:00.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "content": "---\n- id: 109\n  document_id: 8\n  ancestry: \n  resource_id: 39\n  resource_type: Document::Heading\n  sort: 0",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Publish-ITGlueDocument cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/documents/{id}/publish endpoint (Publish a document in the specified organization)

        Publishes a document by setting the published_at timestamp, the publisher information, and serializing the document's content.

        When published by a user, sets:

        - published_at: current timestamp
        - published_by: user ID
        - updated_by: user ID

        When published via API key, sets:

        - published_at: current timestamp
        - api_key_published_by: API key ID
        - api_key_updated_by: API key ID

        Returns the published document if successful.

        This endpoint does not require a request body.

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Example Organization",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Example Document",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "published-by": 1,
              "published-at": "2026-01-23T12:00:00.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "content": "---\n- id: 109\n  document_id: 8\n  ancestry: \n  resource_id: 39\n  resource_type: Document::Heading\n  sort: 0",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Publish-ITGlueDocument -Id 12345 -WhatIf

        Shows the PATCH request to the /documents/{id}/publish endpoint without sending it

    .EXAMPLE
        Publish-ITGlueDocument -OrganizationId 12345 -Id 12345 -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/documents/{id}/publish endpoint without sending it

    .NOTES
        Endpoint : PATCH /documents/{id}/publish
        Endpoint : PATCH /organizations/{organization_id}/relationships/documents/{id}/publish

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Publish-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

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
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents/$([System.Uri]::EscapeDataString($Id))/publish"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($Id))/publish"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
