function Get-ITGlueDocumentImage {
<#
    .SYNOPSIS
        Retrieve a specific document image

    .DESCRIPTION
        The Get-ITGlueDocumentImage cmdlet invokes the GET method of the /document_images/{id} endpoint (Retrieve a specific document image)

        Returns details of a specific document image including URLs for all size variants.

        Example return value (Gallery image):

        {
          "data": {
            "id": "15",
            "type": "document-images",
            "attributes": {
              "name": "screenshot.png",
              "size": 245678,
              "document-id": 42,
              "document-gallery-id": 12,
              "target": {
                "type": "gallery",
                "id": 12
              },
              "original-src": "https://storage.example.com/developer/images/15/original/screenshot.png",
              "slim-src": "https://storage.example.com/developer/images/15/slim/screenshot.png",
              "thumbnail-src": "https://storage.example.com/developer/images/15/thumbnail/screenshot.png",
              "inline-resource-url": null,
              "created-at": "2024-01-10T14:00:00.000Z",
              "updated-at": "2024-01-10T14:00:00.000Z"
            }
          }
        }

        Example return value (Inline image):

        {
          "data": {
            "id": "16",
            "type": "document-images",
            "attributes": {
              "name": "diagram.png",
              "size": 189234,
              "document-id": 42,
              "document-gallery-id": null,
              "target": {
                "type": "document",
                "id": 42
              },
              "original-src": "https://storage.example.com/developer/images/16/original/diagram.png",
              "slim-src": "https://storage.example.com/developer/images/16/slim/diagram.png",
              "thumbnail-src": "https://storage.example.com/developer/images/16/thumbnail/diagram.png",
              "inline-resource-url": "/1065811/docs/2288222/developer/images/16",
              "created-at": "2024-01-10T15:00:00.000Z",
              "updated-at": "2024-01-10T15:00:00.000Z"
            }
          }
        }

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDocumentImage -Id 12345

        Returns the result of the /document_images/{id} endpoint

    .NOTES
        Endpoint : GET /document_images/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentImages/Get-ITGlueDocumentImage.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/document_images/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
