function Get-ITGlueModel {
<#
    .SYNOPSIS
        List all models in your account / List all models for a particular manufacturer / Retrieve a model / Retrieve a model for a particular manufacturer

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueModel cmdlet invokes the GET method of the /models endpoint (List all models in your account)

        Returns a list of model names for all manufacturers or for a specified manufacturer.

        Example return value:

         {
           "data": [
            {
               "id": "1",
               "type": "models",
               "attributes": {
                 "name": "MX64",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "2",
               "type": "models",
               "attributes": {
                 "name": "MX80",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "3",
               "type": "models",
               "attributes": {
                 "name": "MX42",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ByManufacturer ] - The Get-ITGlueModel cmdlet invokes the GET method of the /manufacturers/{manufacturer_id}/relationships/models endpoint (List all models for a particular manufacturer)

        Returns a list of model names for all manufacturers or for a specified manufacturer.

        Example return value:

         {
           "data": [
            {
               "id": "1",
               "type": "models",
               "attributes": {
                 "name": "MX64",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "2",
               "type": "models",
               "attributes": {
                 "name": "MX80",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "3",
               "type": "models",
               "attributes": {
                 "name": "MX42",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueModel cmdlet invokes the GET method of the /models/{id} endpoint (Retrieve a model)

        Returns the details of an existing model name.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "models",
            "attributes": {
              "name": "MX80",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

        Parameter set [ ByManufacturerById ] - The Get-ITGlueModel cmdlet invokes the GET method of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint (Retrieve a model for a particular manufacturer)

        Returns the details of an existing model name.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "models",
            "attributes": {
              "name": "MX80",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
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

        Allowed values: 'id', 'name', 'manufacturer_id', 'created_at', 'updated_at'

        Allowed values:
        'id', '-id', 'name', '-name', 'manufacturer_id', '-manufacturer_id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER ManufacturerId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueModel

        Returns the result of the /models endpoint

    .EXAMPLE
        Get-ITGlueModel -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /models endpoint

    .EXAMPLE
        Get-ITGlueModel -AllResults

        Returns every item from the /models endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345

        Returns the result of the /manufacturers/{manufacturer_id}/relationships/models endpoint

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /manufacturers/{manufacturer_id}/relationships/models endpoint

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345 -AllResults

        Returns every item from the /manufacturers/{manufacturer_id}/relationships/models endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueModel -Id 12345

        Returns the result of the /models/{id} endpoint

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345 -Id 12345

        Returns the result of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint

    .NOTES
        Endpoint : GET /models
        Endpoint : GET /manufacturers/{manufacturer_id}/relationships/models
        Endpoint : GET /models/{id}
        Endpoint : GET /manufacturers/{manufacturer_id}/relationships/models/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Models/Get-ITGlueModel.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturer')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturerById')]
        [Alias('manufacturer_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ManufacturerId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByManufacturerById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [ValidateSet('id', '-id', 'name', '-name', 'manufacturer_id', '-manufacturer_id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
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
            'ByManufacturer' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId' -NameMap @{ 'FilterId' = 'filter[id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByManufacturerById' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId', 'Id'
            }
            default {
                $ResourceUri = "/models"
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
