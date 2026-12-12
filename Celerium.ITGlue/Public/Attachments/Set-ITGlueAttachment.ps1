function Set-ITGlueAttachment {
<#
    .SYNOPSIS
        Update an attachment for a particular resource

    .DESCRIPTION
        The Set-ITGlueAttachment cmdlet invokes the PATCH method of the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint (Update an attachment for a particular resource)

        Updates the details of an existing attachment. Only the attachment name that is displayed on the asset view screen can be changed. The original 'file_name' can't be changed.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "attachments",
            "attributes": {
              "name": "new_name.png"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Id
        Attachment ID

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - attachments
        - attributes (object):
          - id (integer)
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /{resource_type}/{resource_id}/relationships/attachments/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Attachments/Set-ITGlueAttachment.html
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

        [Parameter(Mandatory = $true, Position = 2, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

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

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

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
