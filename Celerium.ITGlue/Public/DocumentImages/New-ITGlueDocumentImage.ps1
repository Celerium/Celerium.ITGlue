function New-ITGlueDocumentImage {
<#
    .SYNOPSIS
        Create a new document image

    .DESCRIPTION
        The New-ITGlueDocumentImage cmdlet invokes the POST method of the /document_images endpoint (Create a new document image)

        Creates a new document image. Images are placed using the 'target' attribute which specifies whether the image is for a gallery or inline in a document.

        The image must be uploaded as Base64-encoded content with a file name.

        Required attributes:

        - target: { type: 'gallery'|'document', id: integer }
        - image.content: Base64-encoded image data
        - image.file-name: Original filename with extension

        Example request (Gallery image):

        {
          "data": {
            "type": "document-images",
            "attributes": {
              "target": {
                "type": "gallery",
                "id": 12
              },
              "image": {
                "content": "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==",
                "file-name": "test-image.png"
              }
            }
          }
        }

        Example request (Inline image):

        {
          "data": {
            "type": "document-images",
            "attributes": {
              "target": {
                "type": "document",
                "id": 42
              },
              "image": {
                "content": "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==",
                "file-name": "inline-diagram.png"
              }
            }
          }
        }

        The response includes URLs for all generated image variants and the target attribute:

        {
          "data": {
            "id": "17",
            "type": "document-images",
            "attributes": {
              "name": "test-image.png",
              "size": 12345,
              "document-id": 42,
              "document-gallery-id": 12,
              "target": {
                "type": "gallery",
                "id": 12
              },
              "original-src": "https://storage.example.com/developer/images/17/original/test-image.png",
              "slim-src": "https://storage.example.com/developer/images/17/slim/test-image.png",
              "thumbnail-src": "https://storage.example.com/developer/images/17/thumbnail/test-image.png",
              "inline-resource-url": null,
              "created-at": "2024-01-10T16:00:00.000Z",
              "updated-at": "2024-01-10T16:00:00.000Z"
            }
          }
        }

        Example response (Inline image for use in section content):

        {
          "data": {
            "id": "18",
            "type": "document-images",
            "attributes": {
              "name": "inline-test.png",
              "size": 54321,
              "document-id": 42,
              "document-gallery-id": null,
              "target": {
                "type": "document",
                "id": 42
              },
              "original-src": "https://storage.example.com/developer/images/18/original/inline-test.png",
              "slim-src": "https://storage.example.com/developer/images/18/slim/inline-test.png",
              "thumbnail-src": "https://storage.example.com/developer/images/18/thumbnail/inline-test.png",
              "inline-resource-url": "/1065811/docs/2288222/developer/images/18",
              "created-at": "2024-01-10T17:00:00.000Z",
              "updated-at": "2024-01-10T17:00:00.000Z"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document-images
        - attributes (object):
          - id (integer) - Required identifier for updates
          - image (object) - Image data with content and file_name
          - target (object) - Polymorphic target specifying image placement - { type: 'gallery'|'document', id: integer }

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueDocumentImage -Data @{} -WhatIf

        Shows the POST request to the /document_images endpoint without sending it

    .NOTES
        Endpoint : POST /document_images

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentImages/New-ITGlueDocumentImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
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

        $ResourceUri = "/document_images"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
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
