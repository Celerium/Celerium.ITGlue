function Remove-ITGlueDocumentFolder {
<#
    .SYNOPSIS
        Delete multiple document folders for a particular organization

    .DESCRIPTION
        The Remove-ITGlueDocumentFolder cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/document_folders endpoint (Delete multiple document folders for a particular organization)

        Deletes one or more specified document folders. Returns the deleted document folders and a 200 status code if successful. Returns 422 Unprocessable Entity error if trying to delete a document folder that has dependent folders or documents.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "document-folders",
              "attributes": {
                "id": 2
              }
            },
            {
              "type": "document-folders",
              "attributes": {
                "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document_folders
        - attributes (object):
          - id (integer)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER Id
        The IDs of the document folders to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueDocumentFolder -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/document_folders endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations/{organization_id}/relationships/document_folders

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Remove-ITGlueDocumentFolder.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false)]
        [int64[]]$Id,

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

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]' }
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        elseif ($PSBoundParameters.ContainsKey('Id')) {
            $HasData = $true
            $RequestData = @(foreach ($Item in $Id) { @{ type = 'document-folders'; attributes = @{ 'id' = $Item } } })
        }
        else { throw "[ $FunctionName ] - Define -Data or -Id" }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
