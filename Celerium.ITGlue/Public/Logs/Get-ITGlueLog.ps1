function Get-ITGlueLog {
<#
    .SYNOPSIS
        Get the activity logs for most recent 30 days

    .DESCRIPTION
        The Get-ITGlueLog cmdlet invokes the GET method of the /logs endpoint (Get the activity logs for most recent 30 days)

        Get all activity logs of the account for most recent 30 days.

        **IMPORTANT NOTE:** This endpoint is limited to **5** pages of results. If more results are desired, setting a larger page [size] will increase the number of results per page. To iterate over even more results, use filter [created_at] (with created_at sort) to fetch a subset of results based on timestamp, then use the last timestamp in the last page the start date in the filter for the next request.

        Example return value:

        {
          "data":[
            {
              "id": "574989297464115201",
              "type": "logs",
              "attributes":{
                "created-at": "2021-07-24T00:55:31.000Z",
                "level": 2,
                "account-id": 1,
                "user-id": 1,
                "organization-id": 1,
                "action": "create",
                "resource-type": "User",
                "resource-name": "Super Admin",
                "ip-address": "10.21.0.10",
                "ip-city": "San Diego",
                "ip-region": "CA",
                "ip-country": "United States",
                "user-agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.164 Safari/537.36"
              }
            }
          ]
        }

    .PARAMETER FilterCreatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER PageNumber
        Notes: Must be a value between 1 and 5 (inclusive).

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at'

        Allowed values:
        'created_at', '-created_at'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueLog

        Returns the result of the /logs endpoint

    .EXAMPLE
        Get-ITGlueLog -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /logs endpoint

    .EXAMPLE
        Get-ITGlueLog -AllResults

        Returns every item from the /logs endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /logs

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Logs/Get-ITGlueLog.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 5)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false)]
        [ValidateSet('created_at', '-created_at')]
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

        $ResourceUri = "/logs"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
