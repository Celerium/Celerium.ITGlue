function Get-ITGlueDocument {
<#
    .SYNOPSIS
        List all documents for a particular organization / Retrieve complete information of a document including its sections / Retrieve complete information of a document including its sections in the specified organization

    .DESCRIPTION
        Parameter set [ ByOrganization ] - The Get-ITGlueDocument cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/documents endpoint (List all documents for a particular organization)

        Returns a list of documents for a specified organization.

        Sub-documents (documents created inside another document) have no folder of their own: they belong to the folder of their parent. Each document has a document-id attribute: null for a top-level document, or the id of the parent document for a sub-document.

        Sub-documents in the list:

        Root list (filter[document_folder_id] omitted or 0)  - top-level documents only
        filter[document_folder_id]=<id> (or a list of ids)   - documents in the folder(s) and their sub-documents
        filter[document_folder_id]=null                      - all documents, sub-documents included

        Filtering by document_id:

        Omit filter[document_id]       - the defaults above
        filter[document_id]=null       - top-level documents only (also 0); excludes sub-documents in folders too
        filter[document_id]=<id>       - only the sub-documents of that document. filter[document_folder_id]
                                         is ignored, because sub-documents have no folder of their own.

        Filtering by document_folder_id:

        Omit filter[document_folder_id]        - returns only root-level documents
        filter[document_folder_id]=null        - returns all documents (no filter applied)
        filter[document_folder_id]=0           - returns only root-level documents
        filter[document_folder_id]=<id>        - returns documents inside the specified folder
        filter[document_folder_id]=1,2,3       - returns documents in folders 1, 2, or 3
        filter[document_folder_id]=0,1,2       - returns root-level documents plus documents in folders 1 and 2
        filter[document_folder_id]=null,1,2    - returns documents in folders 1 and 2 (null tokens are stripped in comma-separated context)

        Note: Omitting the filter and passing [filter](document_folder_id)=null have different effects (root-level only vs. all documents). This asymmetry is intentional and kept for backward compatibility with the previous API default behavior.

        Filtering by archived:

        Omit filter[archived]        - returns archived and non-archived documents
        filter[archived]=false       - returns only non-archived documents
        filter[archived]=true        - returns only archived documents

        Can be combined with [filter](document_folder_id).

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "documents",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Test Organization",
                "resource-url": "http://test-msp.itglue.localhost:8080/2/docs/1",
                "restricted": true,
                "my-glue": false,
                "name": "Forbidden Fly",
                "created-at": "2023-07-17T16:38:21.000Z",
                "updated-at": "2023-08-01T19:53:37.000Z",
                "public": false,
                "document-folder-id": null,
                "document-id": null,
                "is-uploaded": false,
                "user-id": 1,
                "published-by": 1,
                "published-at": "2023-08-01T19:53:37.000Z",
                "archived": false,
                "content": "--- serialized document content ---",
                "support-office-online": false,
                "office-online-resource-url": "http://test-msp.itglue.localhost:8080/2/docs/1"
              },
              "relationships": {}
            },
            {
              "id": "4",
              "type": "documents",
              "attributes": {
                  "organization-id": 2,
                  "organization-name": "Test Organization",
                  "resource-url": "http://test-msp.itglue.localhost:8080/2/docs/4",
                  "restricted": false,
                  "my-glue": false,
                  "name": "Asldkfml",
                  "created-at": "2023-07-27T21:36:58.000Z",
                  "updated-at": "2023-07-27T21:37:43.000Z",
                  "public": false,
                  "document-folder-id": null,
                  "document-id": null,
                  "is-uploaded": false,
                  "user-id": 1,
                  "published-by": 1,
                  "published-at": "2023-07-27T21:37:43.000Z",
                  "archived": false,
                  "content": "--- serialized document content ---",
                  "support-office-online": false,
                  "office-online-resource-url": "http://test-msp.itglue.localhost:8080/2/docs/4"
              },
              "relationships": {}
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueDocument cmdlet invokes the GET method of the /documents/{id} endpoint (Retrieve complete information of a document including its sections)

        Endpoint to retrieve complete document information including all sections and embedded content.

        The response includes a "sections" attribute containing an array of all document sections (Document::Text, Document::Heading, Document::Gallery, Document::Step) in sort order.

        For Text and Step sections, two content attributes are provided:

        - "content": Raw HTML as stored (with relative image paths like /org_id/docs/doc_id/developer/images/img_id)
        - "rendered-content": Processed HTML with S3 URLs for inline images (use for display purposes)

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Gislason LLC",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Gluten-free single-origin coffee mustache lo-fi before they sold out.",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "published-by": 1,
              "published-at": "2021-01-28T23:50:22.000Z",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8",
              "sections": [
                {
                  "id": "1",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Heading",
                    "resource-id": 10,
                    "level": 1,
                    "content": "Introduction",
                    "sort": 0,
                    "created-at": "2024-01-10T10:00:00.000Z",
                    "updated-at": "2024-01-10T10:00:00.000Z"
                  }
                },
                {
                  "id": "2",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Text",
                    "resource-id": 15,
                    "content": "
        This is text with <img src="/8/docs/8/developer/images/100">
        ",
                    "rendered-content": "
        This is text with <img src="https://s3.region.amazonaws.com/bucket/developer/images/000/000/100/original/image.png">
        ",
                    "sort": 1,
                    "created-at": "2024-01-10T10:05:00.000Z",
                    "updated-at": "2024-01-10T10:05:00.000Z"
                  }
                },
                {
                  "id": "3",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Step",
                    "resource-id": 20,
                    "content": "
        Step 1 instructions
        ",
                    "rendered-content": "
        Step 1 instructions
        ",
                    "duration": 600,
                    "reset-count": false,
                    "document-gallery-id": 5,
                    "sort": 2,
                    "created-at": "2024-01-10T10:10:00.000Z",
                    "updated-at": "2024-01-10T10:10:00.000Z",
                    "document-images": [
                      {
                        "id": "8",
                        "type": "document-images",
                        "attributes": {
                          "name": "step-image.png",
                          "size": 24576,
                          "created-at": "2024-01-10T10:05:00.000Z",
                          "updated-at": "2024-01-10T10:05:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 5,
                          "target": { "type": "gallery", "id": 5 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/8/original/step-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/8/slim/step-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/8/thumbnail/step-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                },
                {
                  "id": "4",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Gallery",
                    "resource-id": 25,
                    "document-gallery-id": 10,
                    "sort": 3,
                    "created-at": "2024-01-10T10:15:00.000Z",
                    "updated-at": "2024-01-10T10:15:00.000Z",
                    "document-images": [
                      {
                        "id": "9",
                        "type": "document-images",
                        "attributes": {
                          "name": "gallery-image.png",
                          "size": 34567,
                          "created-at": "2024-01-10T10:12:00.000Z",
                          "updated-at": "2024-01-10T10:12:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 10,
                          "target": { "type": "gallery", "id": 10 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/9/original/gallery-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/9/slim/gallery-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/9/thumbnail/gallery-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                }
              ]
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueDocument cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/documents/{id} endpoint (Retrieve complete information of a document including its sections in the specified organization)

        Endpoint to retrieve complete document information including all sections and embedded content.

        The response includes a "sections" attribute containing an array of all document sections (Document::Text, Document::Heading, Document::Gallery, Document::Step) in sort order.

        For Text and Step sections, two content attributes are provided:

        - "content": Raw HTML as stored (with relative image paths like /org_id/docs/doc_id/developer/images/img_id)
        - "rendered-content": Processed HTML with S3 URLs for inline images (use for display purposes)

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Gislason LLC",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Gluten-free single-origin coffee mustache lo-fi before they sold out.",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "published-by": 1,
              "published-at": "2021-01-28T23:50:22.000Z",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8",
              "sections": [
                {
                  "id": "1",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Heading",
                    "resource-id": 10,
                    "level": 1,
                    "content": "Introduction",
                    "sort": 0,
                    "created-at": "2024-01-10T10:00:00.000Z",
                    "updated-at": "2024-01-10T10:00:00.000Z"
                  }
                },
                {
                  "id": "2",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Text",
                    "resource-id": 15,
                    "content": "
        This is text with <img src="/8/docs/8/developer/images/100">
        ",
                    "rendered-content": "
        This is text with <img src="https://s3.region.amazonaws.com/bucket/developer/images/000/000/100/original/image.png">
        ",
                    "sort": 1,
                    "created-at": "2024-01-10T10:05:00.000Z",
                    "updated-at": "2024-01-10T10:05:00.000Z"
                  }
                },
                {
                  "id": "3",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Step",
                    "resource-id": 20,
                    "content": "
        Step 1 instructions
        ",
                    "rendered-content": "
        Step 1 instructions
        ",
                    "duration": 600,
                    "reset-count": false,
                    "document-gallery-id": 5,
                    "sort": 2,
                    "created-at": "2024-01-10T10:10:00.000Z",
                    "updated-at": "2024-01-10T10:10:00.000Z",
                    "document-images": [
                      {
                        "id": "8",
                        "type": "document-images",
                        "attributes": {
                          "name": "step-image.png",
                          "size": 24576,
                          "created-at": "2024-01-10T10:05:00.000Z",
                          "updated-at": "2024-01-10T10:05:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 5,
                          "target": { "type": "gallery", "id": 5 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/8/original/step-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/8/slim/step-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/8/thumbnail/step-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                },
                {
                  "id": "4",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Gallery",
                    "resource-id": 25,
                    "document-gallery-id": 10,
                    "sort": 3,
                    "created-at": "2024-01-10T10:15:00.000Z",
                    "updated-at": "2024-01-10T10:15:00.000Z",
                    "document-images": [
                      {
                        "id": "9",
                        "type": "document-images",
                        "attributes": {
                          "name": "gallery-image.png",
                          "size": 34567,
                          "created-at": "2024-01-10T10:12:00.000Z",
                          "updated-at": "2024-01-10T10:12:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 10,
                          "target": { "type": "gallery", "id": 10 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/9/original/gallery-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/9/slim/gallery-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/9/thumbnail/gallery-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                }
              ]
            }
          }
        }

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterDocumentFolderId
        Notes: Comma separated values

    .PARAMETER FilterDocumentId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'attachments', 'related_items'

        Allowed values:
        'attachments', 'related_items'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/documents endpoint

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/documents endpoint

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/documents endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueDocument -Id 12345

        Returns the result of the /documents/{id} endpoint

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/documents/{id} endpoint

    .NOTES
        Endpoint : GET /organizations/{organization_id}/relationships/documents
        Endpoint : GET /documents/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/documents/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Get-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByOrganization')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterDocumentFolderId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterDocumentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('attachments', 'related_items')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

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
            'ById' {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterDocumentFolderId' = 'filter[document_folder_id]'; 'FilterDocumentId' = 'filter[document_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
