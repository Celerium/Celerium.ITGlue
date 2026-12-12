function Get-ITGlueExport {
<#
    .SYNOPSIS
        List all exports for current account / Retrieve a export

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueExport cmdlet invokes the GET method of the /exports endpoint (List all exports for current account)

        Returns a list of exports in your account.

        Example return value:

        {
          "data": [
            {
              "id": "2",
              "type": "exports",
              "attributes": {
                "organization-id": 7,
                "organization-name": "Happy Frog",
                "include-logs": false,
                "export-all": false,
                "encrypted-status": true,
                "download-url": "https://itglue.com/export.zip",
                "created-at": "2022-02-28T21:56:58.000Z",
                "updated-at": "2022-02-28T21:57:34.000Z"
              }
            },
            {
              "id": "3",
              "type": "exports",
              "attributes": {
                "organization-id": null,
                "organization-name": null,
                "include-logs": true,
                "export-all": true,
                "encrypted-status": false,
                "download-url": null,
                "created-at": "2022-03-01T03:52:43.000Z",
                "updated-at": "2022-03-01T03:52:43.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueExport cmdlet invokes the GET method of the /exports/{id} endpoint (Retrieve a export)

        'Retrieve a particular export for current account.'

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "exports",
            "attributes": {
              "organization-id": 7,
              "organization-name": "Happy Frog",
              "include-logs": false,
              "export-all": false,
              "encrypted-status": true,
              "download-url": "https://itglue.com/export.zip",
              "created-at": "2022-02-28T21:56:58.000Z",
              "updated-at": "2022-02-28T21:57:34.000Z"
            }
          }
        }

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at', 'updated_at'

        Allowed values:
        'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueExport

        Returns the result of the /exports endpoint

    .EXAMPLE
        Get-ITGlueExport -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /exports endpoint

    .EXAMPLE
        Get-ITGlueExport -AllResults

        Returns every item from the /exports endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueExport -Id 12345

        Returns the result of the /exports/{id} endpoint

    .NOTES
        Endpoint : GET /exports
        Endpoint : GET /exports/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Exports/Get-ITGlueExport.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [string]$Include,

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
                $ResourceUri = "/exports/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/exports"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterId' = 'filter[id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
