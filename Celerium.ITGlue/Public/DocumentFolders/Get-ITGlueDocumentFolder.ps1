function Get-ITGlueDocumentFolder {
<#
    .SYNOPSIS
        List all document folders for a particular organization / Retrieve a document folder for a particular organization

    .DESCRIPTION
        Parameter set [ ByOrganization ] - The Get-ITGlueDocumentFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/document_folders endpoint (List all document folders for a particular organization)

        Returns a list of document folders for a specified organization.

        Filtering by parent_id:

        Omit filter[parent_id]        - returns all document folders
        filter[parent_id]=null        - returns all document folders (no filter applied)
        filter[parent_id]=0           - returns only root-level folders
        filter[parent_id]=<id>        - returns direct child folders of the given parent folder

        Note: Only a single value is accepted; comma-separated values are ignored and return empty results

        Document counts:

        documents-count        - non-archived documents directly in the folder
        total-documents-count  - non-archived documents in the folder and all of its subfolders,
                                 the number shown in the web Documents list.
                                 Only returned when with_total_documents_count=true is passed.

        Both counts include documents in the Recycle Bin, as the web does. Like the web, total-documents-count only adds up the subfolders the requesting user can see, the same folders this endpoint lists: restricted subfolders the user has no access to, and the folders under them, are not counted.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "document-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/documents/folder/1",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [],
                "name": "Parent Folder",
                "parent-id": null,
                "created-at": "2019-07-29T14:36:37.000Z",
                "updated-at": "2019-07-29T14:36:37.000Z",
                "documents-count": 1,
                "total-documents-count": 3
              }
            },
            {
              "id": "2",
              "type": "document-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/documents/folder/2",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [1],
                "name": "Child Folder",
                "parent-id": 1,
                "created-at": "2019-07-30T14:36:37.000Z",
                "updated-at": "2019-07-30T14:36:37.000Z",
                "documents-count": 2,
                "total-documents-count": 2
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueDocumentFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint (Retrieve a document folder for a particular organization)

        Returns the details of an existing document folder. total-documents-count is only returned when with_total_documents_count=true is passed.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "document-folders",
            "attributes": {
              "organization-id": 1,
              "organization-name": "Happy Frog",
              "resource-url": "https://example.com/1/documents/folder/2",
              "restricted": false,
              "my-glue": false,
              "ancestor-ids": [1],
              "name": "Child Folder",
              "parent-id": 1,
              "created-at": "2019-07-30T14:36:37.000Z",
              "updated-at": "2019-07-30T14:36:37.000Z",
              "documents-count": 2,
              "total-documents-count": 2
            }
          }
        },
        "relationships": {
          "documents": {
            "data": [
              {
                "id": "2",
                "type": "documents"
              },
              {
                "id": "3",
                "type": "documents"
              }
            ]
          }
        }

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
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

    .PARAMETER WithTotalDocumentsCount
        When true, adds 'total-documents-count' to each folder: non-archived documents in the folder

        and all subfolders the user can see.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

        Allowed values:
        'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/document_folders endpoint

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/document_folders endpoint

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/document_folders endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint

    .NOTES
        Endpoint : GET /organizations/{organization_id}/relationships/document_folders
        Endpoint : GET /organizations/{organization_id}/relationships/document_folders/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Get-ITGlueDocumentFolder.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByOrganization')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterParentId,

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

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('with_total_documents_count')]
        [bool]$WithTotalDocumentsCount,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors')]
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
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'WithTotalDocumentsCount' = 'with_total_documents_count' }
            }
            default {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]'; 'WithTotalDocumentsCount' = 'with_total_documents_count' }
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
