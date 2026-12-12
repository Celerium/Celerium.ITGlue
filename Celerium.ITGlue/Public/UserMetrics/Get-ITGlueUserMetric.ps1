function Get-ITGlueUserMetric {
<#
    .SYNOPSIS
        List all user metrics

    .DESCRIPTION
        The Get-ITGlueUserMetric cmdlet invokes the GET method of the /user_metrics endpoint (List all user metrics)

        Returns a list of the user metrics in your account.

        Example return value:

        {
          "data": [
            {
              "id": "23948",
              "type": "user-metrics",
              "attributes": {
                "user-id": 54,
                "organization-id": 226,
                "resource-type": "Active Directory",
                "created": 1,
                "viewed": 5,
                "edited": 1,
                "deleted": 0,
                "date": "2017-08-27"
              }
            },
            {
              "id": "23947",
              "type": "user-metrics",
              "attributes": {
                "user-id": 54,
                "organization-id": 226,
                "resource-type": "Configuration",
                "created": 2,
                "viewed": 24,
                "edited": 3,
                "deleted": 1,
                "date": "2017-08-27"
              }
            }
          ]
        }

    .PARAMETER FilterDate
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterResourceType
        Notes: Comma separated values

    .PARAMETER FilterUserId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'id', 'created', 'viewed', 'edited', 'deleted', 'date'

        Allowed values:
        'id', '-id', 'created', '-created', 'viewed', '-viewed', 'edited', '-edited', 'deleted', '-deleted', 'date', '-date'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueUserMetric

        Returns the result of the /user_metrics endpoint

    .EXAMPLE
        Get-ITGlueUserMetric -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /user_metrics endpoint

    .EXAMPLE
        Get-ITGlueUserMetric -AllResults

        Returns every item from the /user_metrics endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /user_metrics

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/UserMetrics/Get-ITGlueUserMetric.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$FilterDate,

        [Parameter(Mandatory = $false)]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false)]
        [string]$FilterResourceType,

        [Parameter(Mandatory = $false)]
        [int64]$FilterUserId,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false)]
        [ValidateSet('id', '-id', 'created', '-created', 'viewed', '-viewed', 'edited', '-edited', 'deleted', '-deleted', 'date', '-date')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false)]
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

        $ResourceUri = "/user_metrics"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterDate' = 'filter[date]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterResourceType' = 'filter[resource_type]'; 'FilterUserId' = 'filter[user_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }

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
