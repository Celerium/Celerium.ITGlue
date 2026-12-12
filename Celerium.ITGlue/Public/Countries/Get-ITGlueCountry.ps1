function Get-ITGlueCountry {
<#
    .SYNOPSIS
        List all countries / Retrieve a country

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueCountry cmdlet invokes the GET method of the /countries endpoint (List all countries)

        Returns a list of supported countries.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "countries",
              "attributes": {
                "name": "Canada",
                "iso": "CA"
              }
            },
            {
              "id": "2",
              "type": "countries",
              "attributes": {
                "name": "United States",
                "iso": "US"
              }
            },
            {
              "id": "3",
              "type": "countries",
              "attributes": {
                "name": "Afghanistan",
                "iso": "AF"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueCountry cmdlet invokes the GET method of the /countries/{id} endpoint (Retrieve a country)

        Returns the details of one of the supported countries.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "countries",
            "attributes": {
              "name": "Canada",
              "iso": "CA"
            }
          }
        }

    .PARAMETER FilterIso
        Notes: Comma separated values

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueCountry

        Returns the result of the /countries endpoint

    .EXAMPLE
        Get-ITGlueCountry -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /countries endpoint

    .EXAMPLE
        Get-ITGlueCountry -AllResults

        Returns every item from the /countries endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueCountry -Id 12345

        Returns the result of the /countries/{id} endpoint

    .NOTES
        Endpoint : GET /countries
        Endpoint : GET /countries/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Countries/Get-ITGlueCountry.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterIso,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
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
                $ResourceUri = "/countries/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/countries"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterIso' = 'filter[iso]'; 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
