function Remove-ITGlueRelatedItem {
<#
    .SYNOPSIS
        Delete multiple related items

    .DESCRIPTION
        The Remove-ITGlueRelatedItem cmdlet invokes the DELETE method of the /{resource_type}/{resource_id}/relationships/related_items endpoint (Delete multiple related items)

        Deletes one or more specified related items. Returns the deleted related items and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "related_items",
              "attributes": {
                "id": 2
              }
            },
            {
              "type": "related_items",
              "attributes": {
                "id": 4
              }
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
          - id (integer)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueRelatedItem -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /{resource_type}/{resource_id}/relationships/related_items endpoint without sending it

    .NOTES
        Endpoint : DELETE /{resource_type}/{resource_id}/relationships/related_items

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/RelatedItems/Remove-ITGlueRelatedItem.html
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
