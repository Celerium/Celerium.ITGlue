function Set-ITGlueContact {
<#
    .SYNOPSIS
        Update multiple contacts / Update a contact / Update a contact for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueContact cmdlet invokes the PATCH method of the /contacts endpoint (Update multiple contacts)

        Updates a list of contacts, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {
                "id": 72,
                "location-id": 795,
                "location-name": "San Francisco - HQ"
              }
            },
            {
              "type": "contacts",
              "attributes": {
                "id": 73,
                "location-id": 795,
                "location-name": "San Francisco - HQ"
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueContact cmdlet invokes the PATCH method of the /contacts/{id} endpoint (Update a contact)

        Updates the details of an existing contact. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "location-id": 795,
              "location-name": "San Francisco - HQ"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueContact cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Update a contact for a particular organization)

        Updates the details of an existing contact. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "location-id": 795,
              "location-name": "San Francisco - HQ"
            }
          }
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

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueContact -Data @{} -WhatIf

        Shows the PATCH request to the /contacts endpoint without sending it

    .EXAMPLE
        Set-ITGlueContact -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /contacts/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueContact -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/contacts/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /contacts
        Endpoint : PATCH /contacts/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Set-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterContactTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterFirstName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [bool]$FilterImportant,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterLastName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPrimaryEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterTitle,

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
            'ById' {
                $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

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
