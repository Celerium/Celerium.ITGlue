function Get-ITGlueOrganizationType {
<#
    .SYNOPSIS
        List all organization types / Retrieve an organization type

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueOrganizationType cmdlet invokes the GET method of the /organization_types endpoint (List all organization types)

        Returns a list of organization types in your account.

        Example return value:

        {
          "data": [
            {
              "id": "86",
              "type": "organization-types",
              "attributes": {
                "name": "Customer",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "87",
              "type": "organization-types",
              "attributes": {
                "name": "Vendor",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "88",
              "type": "organization-types",
              "attributes": {
                "name": "Testing Only",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueOrganizationType cmdlet invokes the GET method of the /organization_types/{id} endpoint (Retrieve an organization type)

        Returns the details of an existing organization type.

        Example return value:

        {
          "data": {
            "id": "86",
            "type": "organization-types",
            "attributes": {
              "name": "Customer",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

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
        Get-ITGlueOrganizationType

        Returns the result of the /organization_types endpoint

    .EXAMPLE
        Get-ITGlueOrganizationType -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organization_types endpoint

    .EXAMPLE
        Get-ITGlueOrganizationType -AllResults

        Returns every item from the /organization_types endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueOrganizationType -Id 12345

        Returns the result of the /organization_types/{id} endpoint

    .NOTES
        Endpoint : GET /organization_types
        Endpoint : GET /organization_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/Get-ITGlueOrganizationType.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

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
                $ResourceUri = "/organization_types/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/organization_types"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
