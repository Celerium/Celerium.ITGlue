function New-ITGlueDocument {
<#
    .SYNOPSIS
        Create a document / Create a document for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueDocument cmdlet invokes the POST method of the /documents endpoint (Create a document)

        Creates a new document under the organization specified in the ID parameter. Returns the created object if successful.

        The request body must contain a JSON object. Attachments are optional and can be omitted.

        Example with attachments (line breaks in values are added for readability):

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "test_document_name",
              "public": true,
              "is_uploaded": "true",
              "document_folder_id": 45
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "type": "attachments",
                    "attributes": {
                      "attachment": {
                        "content": "SGVsbG8sIHdvcmxkIQ==",
                        "file_name": "HellowWorld.txt"
                      }
                    }
                  }
                ]
              }
            }
          }
        }

        Example without attachments:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "Simple Document",
              "public": false,
              "is_uploaded": "true",
              "document_folder_id": 45
            }
          }
        }

        To create multiple documents, the JSON object will look something like:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "documents",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGlueDocument cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/documents endpoint (Create a document for a particular organization)

        Creates a new document under the organization specified in the ID parameter. Returns the created object if successful.

        The request body must contain a JSON object. Attachments are optional and can be omitted.

        Example with attachments (line breaks in values are added for readability):

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "test_document_name",
              "public": true,
              "is_uploaded": "true",
              "document_folder_id": 45
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "type": "attachments",
                    "attributes": {
                      "attachment": {
                        "content": "SGVsbG8sIHdvcmxkIQ==",
                        "file_name": "HellowWorld.txt"
                      }
                    }
                  }
                ]
              }
            }
          }
        }

        Example without attachments:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "Simple Document",
              "public": false,
              "is_uploaded": "true",
              "document_folder_id": 45
            }
          }
        }

        To create multiple documents, the JSON object will look something like:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "documents",
              "attributes": {...}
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

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueDocument -Data @{} -WhatIf

        Shows the POST request to the /documents endpoint without sending it

    .EXAMPLE
        New-ITGlueDocument -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/documents endpoint without sending it

    .NOTES
        Endpoint : POST /documents
        Endpoint : POST /organizations/{organization_id}/relationships/documents

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/New-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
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
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
