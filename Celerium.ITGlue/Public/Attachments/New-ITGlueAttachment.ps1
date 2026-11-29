function New-ITGlueAttachment {
<#
    .SYNOPSIS
        Create an attachment for a specific object ID

    .DESCRIPTION
        The New-ITGlueAttachment cmdlet invokes the POST method of the /{resource_type}/{resource_id}/relationships/attachments endpoint (Create an attachment for a specific object ID)

        Attaches a file to the asset specified in the ID parameter. Returns the created object if successful. Can also be used to add multiple attachments to an asset in bulk.

        Attachments are uploaded by including media data on the asset the attachment is associated with. Attachments can be encoded and passed in JSON format for direct upload, in which case the file has to be strict encoded. You need to convert it using something like [www.freeformatter.com/base64-encoder.html](https://www.freeformatter.com/base64-encoder.html). This produces a string of text that goes into the 'content' field. Note that the name of the attachment displayed on the asset view screen will be taken from the 'file_name' attribute.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "attachments",
            "attributes": {
              "attachment": {
                "content": "R0lGODlhABAQAIAAAAAAAP///yH7BAEAAAAALAAAAAAEAABAAAIBRAA5",
                "file_name": "test.png"
              }
            }
          }
        }

        To create multiple attachments, the JSON object will look something like:

        {
          "data": [
            {
              "type": "attachments",
              "attributes": {
                "attachment": {
                  "content": "R0lGODlhABAQAIAAAAAAAP///yH7BAEAAAAALAAAAAAEAABAAAIBRAA5",
                  "file_name": "test.png"
                }
              }
            },
            {
              "type": "attachments",
              "attributes": {...}
            }
          ]
        }

        Multipart requests can also be used to create attachment with uploaded file. Here is a sample curl request:

        curl -v \
        -H "Content-Type: multipart/form-data" \
        -H "x-api-key: ITG.**************************" \
        -X POST \
        -F "data[type]=attachments" \
        -F "data[attributes][attachment]=@test.png" \
        http://api.itglue.com/api/configurations/1/relationships/attachments'

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - attachments
        - attributes (object):
          - attachment (string) - Can be an uploaded file if multipart is used, or a JSON with Base64 encoded content as following:

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the POST request to the /{resource_type}/{resource_id}/relationships/attachments endpoint without sending it

    .NOTES
        Endpoint : POST /{resource_type}/{resource_id}/relationships/attachments

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Attachments/New-ITGlueAttachment.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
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

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments"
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
