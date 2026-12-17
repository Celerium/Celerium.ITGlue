function New-ITGlueContactsCopy {
<#
    .SYNOPSIS
        Copy a contact

    .DESCRIPTION
        The New-ITGlueContactsCopy cmdlet invokes the POST method of the /contacts/{id}/copy endpoint (Copy a contact)

        Copies an existing contact, with its emails and phones, into one or more organizations. Works only with JWT authentication. Returns the created contacts if successful. A copy into another organization has no location. A restricted contact stays restricted, to the users and groups who can access the destination organization.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "organization-id": 12
            }
          }
        }

        or, to copy into several organizations:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "organization-ids": [12, 13]
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueContactsCopy -Id 12345 -WhatIf

        Shows the POST request to the /contacts/{id}/copy endpoint without sending it

    .NOTES
        Endpoint : POST /contacts/{id}/copy

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/New-ITGlueContactsCopy.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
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

        $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))/copy"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
