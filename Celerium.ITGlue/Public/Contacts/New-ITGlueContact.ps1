function New-ITGlueContact {
<#
    .SYNOPSIS
        Create a contact / Create a contact for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueContact cmdlet invokes the POST method of the /contacts endpoint (Create a contact)

        Creates a contact under the organization specified in the organization_id parameter. Returns the created object if successful. Use the nested relationships route to add multiple contacts to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "first-name": "Jackie",
              "last-name": "Tilds",
              "title": "Account Executive",
              "location-id": 795,
              "contact-emails": [
                {
                  "value": "jackie@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "3135552015",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work"
                },
                {
                  "value": "3134325679",
                  "extension": null,
                  "primary": false,
                  "label-name": "Home"
                }
              ]
            }
          }
        }

        To create multiple configurations, the JSON object will look something like:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "contacts",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGlueContact cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/contacts endpoint (Create a contact for a particular organization)

        Creates a contact under the organization specified in the organization_id parameter. Returns the created object if successful. Use the nested relationships route to add multiple contacts to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "first-name": "Jackie",
              "last-name": "Tilds",
              "title": "Account Executive",
              "location-id": 795,
              "contact-emails": [
                {
                  "value": "jackie@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "3135552015",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work"
                },
                {
                  "value": "3134325679",
                  "extension": null,
                  "primary": false,
                  "label-name": "Home"
                }
              ]
            }
          }
        }

        To create multiple configurations, the JSON object will look something like:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "contacts",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - contacts
        - attributes (object):
          - contact_type_id (integer)
          - first_name (string)
          - id (integer) - Required identifier for bulk updates
          - important (boolean)
          - last_name (string)
          - location_id (integer)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - restricted (boolean)
          - title (string)

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueContact -Data @{} -WhatIf

        Shows the POST request to the /contacts endpoint without sending it

    .EXAMPLE
        New-ITGlueContact -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/contacts endpoint without sending it

    .NOTES
        Endpoint : POST /contacts
        Endpoint : POST /organizations/{organization_id}/relationships/contacts

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/New-ITGlueContact.html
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
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/contacts"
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
