function Remove-ITGlueDocument {
<#
    .SYNOPSIS
        Delete multiple documents / Delete multiple documents for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueDocument cmdlet invokes the DELETE method of the /documents endpoint (Delete multiple documents)

        Deletes one or more specified documents. Returns the deleted documents and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "documents",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Remove-ITGlueDocument cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/documents endpoint (Delete multiple documents for a particular organization)

        Deletes one or more specified documents. Returns the deleted documents and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "documents",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - documents
        - attributes (object):
          - archived (boolean)
          - document_folder_id (integer) - Not permitted in PUT/PATCH, optional in POST
          - id (integer) - Required identifier for bulk updates
          - is_uploaded (boolean) - Not permitted in PUT/PATCH, optional in POST
          - my_glue (boolean)
          - name (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - public (boolean)
          - restricted (boolean)

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        The IDs of the documents to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueDocument -Data @{} -WhatIf

        Shows the DELETE request to the /documents endpoint without sending it

    .EXAMPLE
        Remove-ITGlueDocument -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/documents endpoint without sending it

    .NOTES
        Endpoint : DELETE /documents
        Endpoint : DELETE /organizations/{organization_id}/relationships/documents

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Remove-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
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

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'documents'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
            default {
                $ResourceUri = "/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'documents'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
        }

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
