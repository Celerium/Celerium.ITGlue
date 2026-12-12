function Get-ITGlueOrganization {
<#
    .SYNOPSIS
        List all organizations in your account / Retrieve an organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueOrganization cmdlet invokes the GET method of the /organizations endpoint (List all organizations in your account)

        Returns a list of organizations in your account.

        Any quick notes on an organization will be truncated to the first 250 characters. The full quick notes are available via the Show request.

        Example return value:

        {
          "data": [
            {
              "id": "2",
              "type": "organizations",
              "attributes": {
                "name": "Happy Frog",
                "alert": null,
                "description": null,
                "organization-type-id": 86,
                "organization-type-name": "Customer",
                "organization-status-id": 68,
                "organization-status-name": "Active",
                "primary": false,
                "logo": "",
                "quick-notes": null,
                "short-name": "happy",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z",
                "parent-id": "1",
                "ancestor-ids": "[1,6]"
              }
            },
            {
              "id": "6",
              "type": "organizations",
              "attributes": {
                "name": "Kraken Techs",
                "alert": null,
                "description": null,
                "organization-type-id": 15,
                "organization-type-name": "Owner",
                "organization-status-id": 68,
                "organization-status-name": "Active",
                "primary": true,
                "logo": "",
                "quick-notes": null,
                "short-name": "kraken",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z",
                "parent-id": "1",
                "ancestor-ids": "[1,6]"
              }
            },
            {
              "id": "9",
              "type": "organizations",
              "attributes": {
                "name": "Dell Support",
                "alert": null,
                "description": null,
                "organization-type-id": 87,
                "organization-type-name": "Vendor",
                "organization-status-id": 68,
                "organization-status-name": "Active",
                "primary": false,
                "logo": "",
                "quick-notes": null,
                "short-name": "dell",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z",
                "parent-id": "1",
                "ancestor-ids": "[1,6]"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueOrganization cmdlet invokes the GET method of the /organizations/{id} endpoint (Retrieve an organization)

        Returns the details of an existing organization.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "organizations",
            "attributes": {
              "name": "Happy Frog",
              "alert": null,
              "description": null,
              "organization-type-id": 86,
              "organization-type-name": "Customer",
              "organization-status-id": 68,
              "organization-status-name": "Active",
              "primary": false,
              "logo": "",
              "quick-notes": null,
              "short-name": "happy",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z",
              "parent-id": "1",
              "ancestor-ids": "[1,6]"
            }
          }
        }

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

    .PARAMETER FilterRangeMyGlueAccountId
        Notes: Comma separated values

        To filter on a specific range, supply two comma-separated values (e.g. "2, 10" is filtering for all that are greater than or equal to 2 and less than or equal to 10). Or, an asterisk ( * ) can filter on values either greater than or equal to (e.g. "2, *"), or less than or equal to ("*, 10")

    .PARAMETER FilterUpdatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'attachments', 'rmm_companies'

        Allowed values:
        'adapters_resources', 'attachments', 'rmm_companies'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'updated_at', 'organization_status_name', 'organization_type_name', 'created_at', 'short_name', 'my_glue_account_id'

        Allowed values:
        'name', '-name', 'id', '-id', 'updated_at', '-updated_at', 'organization_status_name', '-organization_status_name', 'organization_type_name', '-organization_type_name', 'created_at', '-created_at', 'short_name', '-short_name', 'my_glue_account_id', '-my_glue_account_id'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueOrganization

        Returns the result of the /organizations endpoint

    .EXAMPLE
        Get-ITGlueOrganization -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations endpoint

    .EXAMPLE
        Get-ITGlueOrganization -AllResults

        Returns every item from the /organizations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueOrganization -Id 12345

        Returns the result of the /organizations/{id} endpoint

    .NOTES
        Endpoint : GET /organizations
        Endpoint : GET /organizations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Organizations/Get-ITGlueOrganization.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterExcludeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterExcludeName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterExcludeOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterExcludeOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterGroupId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterMyGlueAccountId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterPrimary,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterRangeMyGlueAccountId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterUpdatedAt,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [ValidateSet('adapters_resources', 'attachments', 'rmm_companies')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'updated_at', '-updated_at', 'organization_status_name', '-organization_status_name', 'organization_type_name', '-organization_type_name', 'created_at', '-created_at', 'short_name', '-short_name', 'my_glue_account_id', '-my_glue_account_id')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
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
            'ById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/organizations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'FilterExcludeId' = 'filter[exclude][id]'; 'FilterExcludeName' = 'filter[exclude][name]'; 'FilterExcludeOrganizationStatusId' = 'filter[exclude][organization_status_id]'; 'FilterExcludeOrganizationTypeId' = 'filter[exclude][organization_type_id]'; 'FilterGroupId' = 'filter[group_id]'; 'FilterId' = 'filter[id]'; 'FilterMyGlueAccountId' = 'filter[my_glue_account_id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationStatusId' = 'filter[organization_status_id]'; 'FilterOrganizationTypeId' = 'filter[organization_type_id]'; 'FilterPrimary' = 'filter[primary]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRangeMyGlueAccountId' = 'filter[range][my_glue_account_id]'; 'FilterUpdatedAt' = 'filter[updated_at]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
