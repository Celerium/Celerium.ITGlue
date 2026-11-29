function Set-ITGlueDocument {
<#
    .SYNOPSIS
        Update multiple documents / Update a document / Update a document for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /documents endpoint (Update multiple documents)

        Updates a list of items, also known as bulk updating.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        Bulk updates using a nested relationships route are not supported.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {
                "id": "10",
                "name": "New Document Name 1",
                "archived": true,
                "public": false
              }
            },
            {
              "type": "documents",
              "attributes": {
                "id": "11",
                "name": "New Document Name 2",
                "archived": true,
                "public": false
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /documents/{id} endpoint (Update a document)

        Updates an existing document. Returns the updated object if successful.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "name": "Document Name",
              "archived": true,
              "restricted": false,
              "public": false
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/documents/{id} endpoint (Update a document for a particular organization)

        Updates an existing document. Returns the updated object if successful.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "name": "Document Name",
              "archived": true,
              "restricted": false,
              "public": false
            }
          }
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
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueDocument -Data @{} -OrganizationId 12345 -WhatIf

        Shows the PATCH request to the /documents endpoint without sending it

    .EXAMPLE
        Set-ITGlueDocument -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /documents/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueDocument -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/documents/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /documents
        Endpoint : PATCH /documents/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/documents/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Set-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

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
            'ById' {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'OrganizationId' = 'organization_id' }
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
