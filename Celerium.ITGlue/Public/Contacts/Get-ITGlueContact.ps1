function Get-ITGlueContact {
<#
    .SYNOPSIS
        List all contacts in your account / List all contacts for a particular organization / Retrieve a contact / Retrieve a contact for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueContact cmdlet invokes the GET method of the /contacts endpoint (List all contacts in your account)

        Returns a list of contacts for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "72",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Robert Storts",
                "first-name": "Robert",
                "last-name": "Storts",
                "title": "Director of IT",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": null,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "robert@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155552156",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-2156"
                  },
                  {
                    "value": "8134890123",
                    "extension": null,
                    "primary": false,
                    "label-name": "Cell",
                    "label-type": "phone",
                    "formatted-value": "(813) 489-0123"
                  }
                ]
              }
            },
            {
              "id": "73",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "John Morgan",
                "first-name": "John",
                "last-name": "Morgan",
                "title": "VP Operations",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": true,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "john.morgan@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  },
                  {
                    "value": "john@home.com",
                    "primary": false,
                    "label-name": "Home"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155557673",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-7673"
                  }
                ]
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueContact cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/contacts endpoint (List all contacts for a particular organization)

        Returns a list of contacts for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "72",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Robert Storts",
                "first-name": "Robert",
                "last-name": "Storts",
                "title": "Director of IT",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": null,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "robert@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155552156",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-2156"
                  },
                  {
                    "value": "8134890123",
                    "extension": null,
                    "primary": false,
                    "label-name": "Cell",
                    "label-type": "phone",
                    "formatted-value": "(813) 489-0123"
                  }
                ]
              }
            },
            {
              "id": "73",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "John Morgan",
                "first-name": "John",
                "last-name": "Morgan",
                "title": "VP Operations",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": true,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "john.morgan@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  },
                  {
                    "value": "john@home.com",
                    "primary": false,
                    "label-name": "Home"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155557673",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-7673"
                  }
                ]
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueContact cmdlet invokes the GET method of the /contacts/{id} endpoint (Retrieve a contact)

        Returns the details of an existing contact.

        Example return value:

        {
          "data": {
            "id": "72",
            "type": "contacts",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "Robert Storts",
              "first-name": "Robert",
              "last-name": "Storts",
              "title": "Director of IT",
              "contact-type-id": 24,
              "contact-type-name": "Approver",
              "location-id": null,
              "location-name": null,
              "important": null,
              "notes": null,
              "created-at": "2016-09-12T19:10:26.000Z",
              "updated-at": "2016-09-12T19:10:26.000Z",
              "contact-emails": [
                {
                  "value": "robert@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "4155552156",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work",
                  "label-type": "phone",
                  "formatted-value": "(415) 555-2156"
                },
                {
                  "value": "8134890123",
                  "extension": null,
                  "primary": false,
                  "label-name": "Cell",
                  "label-type": "phone",
                  "formatted-value": "(813) 489-0123"
                }
              ]
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "id": "1",
                    "type": "attachments"
                  }
                ]
              }
            },
            "included": [
              {
                "id": "1",
                "type": "attachments",
                "attributes": {
                  "name": "xxx.txt",
                  "attachment-file-name": "xxx.txt",
                  "attachment-content-type": "text/x-ruby-script",
                  "attachment-file-size": 314368,
                  "ext": "txt",
                  "viewable": true,
                  "download-url": "/download/url",
                  "created-at": "2018-03-01T23:14:18.000Z",
                  "updated-at": "2018-03-01T23:14:18.000Z"
                }
              }
            ]
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueContact cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Retrieve a contact for a particular organization)

        Returns the details of an existing contact.

        Example return value:

        {
          "data": {
            "id": "72",
            "type": "contacts",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "Robert Storts",
              "first-name": "Robert",
              "last-name": "Storts",
              "title": "Director of IT",
              "contact-type-id": 24,
              "contact-type-name": "Approver",
              "location-id": null,
              "location-name": null,
              "important": null,
              "notes": null,
              "created-at": "2016-09-12T19:10:26.000Z",
              "updated-at": "2016-09-12T19:10:26.000Z",
              "contact-emails": [
                {
                  "value": "robert@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "4155552156",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work",
                  "label-type": "phone",
                  "formatted-value": "(415) 555-2156"
                },
                {
                  "value": "8134890123",
                  "extension": null,
                  "primary": false,
                  "label-name": "Cell",
                  "label-type": "phone",
                  "formatted-value": "(813) 489-0123"
                }
              ]
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "id": "1",
                    "type": "attachments"
                  }
                ]
              }
            },
            "included": [
              {
                "id": "1",
                "type": "attachments",
                "attributes": {
                  "name": "xxx.txt",
                  "attachment-file-name": "xxx.txt",
                  "attachment-content-type": "text/x-ruby-script",
                  "attachment-file-size": 314368,
                  "ext": "txt",
                  "viewable": true,
                  "download-url": "/download/url",
                  "created-at": "2018-03-01T23:14:18.000Z",
                  "updated-at": "2018-03-01T23:14:18.000Z"
                }
              }
            ]
          }
        }

    .PARAMETER FilterContactTypeId
        Notes: Comma separated values

    .PARAMETER FilterFirstName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterImportant
        Notes: Comma separated values

    .PARAMETER FilterLastName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPrimaryEmail
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterTitle
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'adapters_resources', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'first_name', 'last_name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'first_name', '-first_name', 'last_name', '-last_name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueContact

        Returns the result of the /contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -AllResults

        Returns every item from the /contacts endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/contacts endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueContact -Id 12345

        Returns the result of the /contacts/{id} endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/contacts/{id} endpoint

    .NOTES
        Endpoint : GET /contacts
        Endpoint : GET /organizations/{organization_id}/relationships/contacts
        Endpoint : GET /contacts/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Get-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterFirstName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterImportant,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterLastName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPrimaryEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterTitle,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('adapters_resources', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('first_name', '-first_name', 'last_name', '-last_name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
