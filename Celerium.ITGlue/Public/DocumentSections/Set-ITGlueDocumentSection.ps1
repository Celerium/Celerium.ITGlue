function Set-ITGlueDocumentSection {
<#
    .SYNOPSIS
        Update a section

    .DESCRIPTION
        The Set-ITGlueDocumentSection cmdlet invokes the PATCH method of the /documents/{document_id}/relationships/sections/{id} endpoint (Update a section)

        Updates an existing section. Only attributes specific to the section's resource_type can be updated. The resource_type itself cannot be changed.

        A PATCH request does not require all attributes - only those you want to update. Any attributes you don't specify will remain unchanged.

        IMPORTANT: The "rendered-content" attribute is READ-ONLY and automatically generated. Do not attempt to include it in your update requests - it will be ignored. When updating content, use only the "content" attribute with your HTML, and the "rendered-content" will be automatically regenerated with processed inline image URLs.

        The request body must contain a JSON object, for example:

        Update Text section content:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "content": "
        Updated text content.
        "
            }
          }
        }

        Update Heading level and content:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "content": "Updated Heading",
              "level": 2
            }
          }
        }

        Update Step attributes:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "content": "
        Updated step instructions.
        ",
              "duration": 5,
              "reset-count": true
            }
          }
        }

        Update section sort order:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "sort": 5
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER DocumentId
        Required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document-sections
        - attributes (object):
          - content (string) - HTML content for Text and Step sections
          - duration (integer) - Duration in minutes for Step sections
          - id (integer) - Required identifier for updates
          - level (integer) - Heading level (1-6)
          - reset_count (boolean) - Whether to reset count for Step sections
          - resource_type (string) - Type of section resource (Document::Text, Document::Heading, Document::Gallery, Document::Step)
          - sort (integer) - Sort order of the section

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueDocumentSection -DocumentId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /documents/{document_id}/relationships/sections/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /documents/{document_id}/relationships/sections/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentSections/Set-ITGlueDocumentSection.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('document_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DocumentId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true)]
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

        $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($DocumentId))/relationships/sections/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'DocumentId', 'Id', 'Data'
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
