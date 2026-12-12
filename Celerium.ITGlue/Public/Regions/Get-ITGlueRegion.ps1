function Get-ITGlueRegion {
<#
    .SYNOPSIS
        List all regions / List all regions for a particular country / Retrieve a region / Retrieve a region for a paricular country

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /regions endpoint (List all regions)

        Returns a list of supported regions.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "regions",
              "attributes": {
                "name": "Alberta",
                "iso": "AB",
                "country-id": 1
              }
            },
            {
              "id": "2",
              "type": "regions",
              "attributes": {
                "name": "British Columbia",
                "iso": "BC",
                "country-id": 1
              }
            },
            {
              "id": "3",
              "type": "regions",
              "attributes": {
                "name": "Manitoba",
                "iso": "MB",
                "country-id": 1
              }
            }
          ]
        }

        Parameter set [ ByCountry ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /countries/{country_id}/relationships/regions endpoint (List all regions for a particular country)

        Returns a list of supported regions.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "regions",
              "attributes": {
                "name": "Alberta",
                "iso": "AB",
                "country-id": 1
              }
            },
            {
              "id": "2",
              "type": "regions",
              "attributes": {
                "name": "British Columbia",
                "iso": "BC",
                "country-id": 1
              }
            },
            {
              "id": "3",
              "type": "regions",
              "attributes": {
                "name": "Manitoba",
                "iso": "MB",
                "country-id": 1
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /regions/{id} endpoint (Retrieve a region)

        Returns the details of one of the supported regions.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "regions",
            "attributes": {
              "name": "Alberta",
              "iso": "AB",
              "country-id": 1
            }
          }
        }

        Parameter set [ ByCountryById ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /countries/{country_id}/relationships/regions/{id} endpoint (Retrieve a region for a paricular country)

        Returns the details of one of the supported regions.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "regions",
            "attributes": {
              "name": "Alberta",
              "iso": "AB",
              "country-id": 1
            }
          }
        }

    .PARAMETER FilterCountryId
        Notes: Comma separated values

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

    .PARAMETER CountryId
        Only required for nested relationships route.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueRegion

        Returns the result of the /regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -AllResults

        Returns every item from the /regions endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345

        Returns the result of the /countries/{country_id}/relationships/regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /countries/{country_id}/relationships/regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345 -AllResults

        Returns every item from the /countries/{country_id}/relationships/regions endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueRegion -Id 12345

        Returns the result of the /regions/{id} endpoint

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345 -Id 12345

        Returns the result of the /countries/{country_id}/relationships/regions/{id} endpoint

    .NOTES
        Endpoint : GET /regions
        Endpoint : GET /countries/{country_id}/relationships/regions
        Endpoint : GET /regions/{id}
        Endpoint : GET /countries/{country_id}/relationships/regions/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Regions/Get-ITGlueRegion.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByCountry')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByCountryById')]
        [Alias('country_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$CountryId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByCountryById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [int64]$FilterCountryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [string]$FilterIso,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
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
            'ByCountry' {
                $ResourceUri = "/countries/$([System.Uri]::EscapeDataString($CountryId))/relationships/regions"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'CountryId' -NameMap @{ 'FilterCountryId' = 'filter[country_id]'; 'FilterIso' = 'filter[iso]'; 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/regions/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByCountryById' {
                $ResourceUri = "/countries/$([System.Uri]::EscapeDataString($CountryId))/relationships/regions/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'CountryId', 'Id'
            }
            default {
                $ResourceUri = "/regions"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCountryId' = 'filter[country_id]'; 'FilterIso' = 'filter[iso]'; 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
