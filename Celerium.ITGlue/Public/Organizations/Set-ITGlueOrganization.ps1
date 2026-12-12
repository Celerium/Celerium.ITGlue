function Set-ITGlueOrganization {
<#
    .SYNOPSIS
        Update multiple organizations / Update an organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueOrganization cmdlet invokes the PATCH method of the /organizations endpoint (Update multiple organizations)

        Updates a list of organizations, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record on attributes other than: alert, description, quick_notes, my_glue_account_id

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "organizations",
              "attributes": {
                "id": 28,
                "organization-status-id": 70
              }
            },
            {
              "type": "organizations",
              "attributes": {
                "id": 29,
                "organization-status-id": 70
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueOrganization cmdlet invokes the PATCH method of the /organizations/{id} endpoint (Update an organization)

        Updates the details of an existing organization. Returns 422 Bad Request error if trying to update an externally synced record on attributes other than: alert, description, quick_notes, my_glue_account_id

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "organizations",
            "attributes": {
              "organization-type-id": 86,
              "organization-status-id": 68,
              "quick-notes": "Onboarding completed week of September 12",
              "short-name": "accfit"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organizations
        - attributes (object):
          - alert (string)
          - description (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - organization_status_id (integer)
          - organization_type_id (integer)
          - parent_id (integer)
          - quick_notes (string)
          - short_name (string)

    .PARAMETER FilterCreatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER FilterExcludeId
        Notes: Comma separated values

    .PARAMETER FilterExcludeName
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterGroupId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMyGlueAccountId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterPrimary
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterUpdatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueOrganization -Data @{} -WhatIf

        Shows the PATCH request to the /organizations endpoint without sending it

    .EXAMPLE
        Set-ITGlueOrganization -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /organizations
        Endpoint : PATCH /organizations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Organizations/Set-ITGlueOrganization.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterExcludeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterExcludeName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterExcludeOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterExcludeOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterGroupId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterMyGlueAccountId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPrimary,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterUpdatedAt,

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
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/organizations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'FilterExcludeId' = 'filter[exclude][id]'; 'FilterExcludeName' = 'filter[exclude][name]'; 'FilterExcludeOrganizationStatusId' = 'filter[exclude][organization_status_id]'; 'FilterExcludeOrganizationTypeId' = 'filter[exclude][organization_type_id]'; 'FilterGroupId' = 'filter[group_id]'; 'FilterId' = 'filter[id]'; 'FilterMyGlueAccountId' = 'filter[my_glue_account_id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationStatusId' = 'filter[organization_status_id]'; 'FilterOrganizationTypeId' = 'filter[organization_type_id]'; 'FilterPrimary' = 'filter[primary]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterUpdatedAt' = 'filter[updated_at]' }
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
