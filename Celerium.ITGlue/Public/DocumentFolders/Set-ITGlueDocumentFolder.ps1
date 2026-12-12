function Set-ITGlueDocumentFolder {
<#
    .SYNOPSIS
        Update multiple document folders / Update a document folder for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueDocumentFolder cmdlet invokes the PATCH method of the /document_folders endpoint (Update multiple document folders)

        Updates a list of document folders, also known as bulk updating. Bulk updates using a nested relationships route are not supported.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "document-folders",
              "attributes": {
                "id": 1,
                "name": "Parent Folder"
              }
            },
            {
              "type": "document-folders",
              "attributes": {
                "id": 2,
                "name": "Child Folder"
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueDocumentFolder cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint (Update a document folder for a particular organization)

        Updates the details of an existing document folder.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "document-folders",
            "attributes": {
              "name": "Folder Name"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document_folders
        - attributes (object):
          - id (integer) - Required identifier for bulk updates
          - my_glue (boolean)
          - name (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - parent_id (integer)
          - restricted (boolean)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER NewName
        The new name of the document folder

        Sets the name attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueDocumentFolder -Data @{} -WhatIf

        Shows the PATCH request to the /document_folders endpoint without sending it

    .EXAMPLE
        Set-ITGlueDocumentFolder -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/document_folders/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /document_folders
        Endpoint : PATCH /organizations/{organization_id}/relationships/document_folders/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Set-ITGlueDocumentFolder.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [string]$NewName,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data', 'NewName'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                else {
                    $Attributes = @{}
                    if ($PSBoundParameters.ContainsKey('NewName')) { $Attributes['name'] = $NewName }
                    if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -NewName" }
                    $HasData = $true
                    $RequestData = @{ type = 'document-folders'; attributes = $Attributes }
                }
            }
            default {
                $ResourceUri = "/document_folders"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
