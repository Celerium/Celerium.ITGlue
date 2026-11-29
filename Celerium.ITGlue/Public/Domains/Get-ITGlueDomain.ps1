function Get-ITGlueDomain {
<#
    .SYNOPSIS
        List all domains in your account / List all domains for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueDomain cmdlet invokes the GET method of the /domains endpoint (List all domains in your account)

        Returns a list of domains for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "domains",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/domains/1",
                "name": "happyfrog.itglue.com",
                "screenshot": "/system/domains/screenshots/000/000/003/thumb/httphappyfrogcom.png?1488587288",
                "registrar-name": "MarkMonitor, Inc.",
                "notes": null,
                "expires-on": "2020-09-14T04:00:00.000Z",
                "updated-at": "2017-03-04T00:28:09.000Z"
              }
            },
            {
              "id": "2",
              "type": "domains",
              "attributes": {
                "organization-id": 3,
                "organization-name": "Kraken Techs",
                "resource-url": "https://example.com/2/domains/2",
                "name": "krakentechs.com",
                "screenshot": "/system/domains/screenshots/000/000/003/thumb/httpkrakentechscom.png?1488587288",
                "registrar-name": "MarkMonitor Inc.",
                "notes": null,
                "expires-on": "2020-09-14T00:00:00.000Z",
                "updated-at": "2017-07-26T22:05:01.000Z"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueDomain cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/domains endpoint (List all domains for a particular organization)

        Returns a list of domains for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "domains",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/domains/1",
                "name": "happyfrog.itglue.com",
                "screenshot": "/system/domains/screenshots/000/000/003/thumb/httphappyfrogcom.png?1488587288",
                "registrar-name": "MarkMonitor, Inc.",
                "notes": null,
                "expires-on": "2020-09-14T04:00:00.000Z",
                "updated-at": "2017-03-04T00:28:09.000Z"
              }
            },
            {
              "id": "2",
              "type": "domains",
              "attributes": {
                "organization-id": 3,
                "organization-name": "Kraken Techs",
                "resource-url": "https://example.com/2/domains/2",
                "name": "krakentechs.com",
                "screenshot": "/system/domains/screenshots/000/000/003/thumb/httpkrakentechscom.png?1488587288",
                "registrar-name": "MarkMonitor Inc.",
                "notes": null,
                "expires-on": "2020-09-14T00:00:00.000Z",
                "updated-at": "2017-07-26T22:05:01.000Z"
              }
            }
          ]
        }

    .PARAMETER FilterId
        Filter by id

    .PARAMETER FilterOrganizationId
        Filter by organization id

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'passwords', 'attachments', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at', 'updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDomain

        Returns the result of the /domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -AllResults

        Returns every item from the /domains endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueDomain -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/domains endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /domains
        Endpoint : GET /organizations/{organization_id}/relationships/domains

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Domains/Get-ITGlueDomain.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ArgumentCompleter({ @('passwords', 'attachments', 'user_resource_accesses', 'group_resource_accesses') | Where-Object { $_ -like "$($args[2])*" } })]
        [string]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ArgumentCompleter({ @('created_at', 'updated_at', '-created_at', '-updated_at') | Where-Object { $_ -like "$($args[2])*" } })]
        [string]$Sort,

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
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/domains"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            default {
                $ResourceUri = "/domains"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
