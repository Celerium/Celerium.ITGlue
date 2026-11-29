function New-ITGlueRelatedItem {
<#
    .SYNOPSIS
        Create a related item

    .DESCRIPTION
        The New-ITGlueRelatedItem cmdlet invokes the POST method of the /{resource_type}/{resource_id}/relationships/related_items endpoint (Create a related item)

        Creates a related item. Returns the created object if successful. Can also be used to add multiple related items to an asset in bulk.

        The create action is directional from source item to destination item(s). The source item is the item that matches the 'resource_type' and 'resource_id' in the URL. The destination item(s) are the items that match the 'destination_type' and 'destination_id' in the JSON object.

        The request body must contain a JSON object, for example:

        {
          "data" : {
            "type": "related_items",
            "attributes": {
              "destination_id" : "1",
              "destination_type" : "SSL Certificate",
              "notes": "some notes",
              "via_copilot": true
            }
          }
        }

        To create multiple related items, the JSON object will look something like:

        {
          "data" : [
            {
              "type": "related_items",
              "attributes": {
                "destination_id" : "1",
                "destination_type" : "SSL Certificate",
                "notes": "some notes",
                "via_copilot": true
              }
            },
            {
              "type": "related_items",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - related_items
        - attributes (object):
          - destination_id (string)
          - destination_type (string)
          - notes (string)
          - via_copilot (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueRelatedItem -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the POST request to the /{resource_type}/{resource_id}/relationships/related_items endpoint without sending it

    .NOTES
        Endpoint : POST /{resource_type}/{resource_id}/relationships/related_items

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/RelatedItems/New-ITGlueRelatedItem.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true)]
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

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/related_items"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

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
