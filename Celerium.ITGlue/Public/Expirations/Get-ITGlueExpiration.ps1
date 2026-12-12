function Get-ITGlueExpiration {
<#
    .SYNOPSIS
        List all expirations in your account / List all expirations for a particular organization / Retrieve an expiration / Retrieve an expiration for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /expirations endpoint (List all expirations in your account)

        Returns a list of expirations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
              {
                  "id": "1",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:27.000Z",
                      "updated-at": "2019-01-10T12:24:27.000Z",
                      "resource-id": 1,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              },
              {
                  "id": "2",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:43.000Z",
                      "updated-at": "2019-01-10T12:24:43.000Z",
                      "resource-id": 2,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/expirations endpoint (List all expirations for a particular organization)

        Returns a list of expirations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
              {
                  "id": "1",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:27.000Z",
                      "updated-at": "2019-01-10T12:24:27.000Z",
                      "resource-id": 1,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              },
              {
                  "id": "2",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:43.000Z",
                      "updated-at": "2019-01-10T12:24:43.000Z",
                      "resource-id": 2,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /expirations/{id} endpoint (Retrieve an expiration)

        Returns a single expiration with the given ID or a single expiration for a specified organization.

        Example return value:

        {
          "data": {
                "id": "1",
                "type": "expirations",
                "attributes": {
                    "organization-id": 1,
                    "organization-name": "Happy Frog",
                    "resource-url": "https://example.com/1/expirations/1",
                    "description": "Domain expiration",
                    "expiration-date": "2019-02-07T00:00:00.000Z",
                    "created-at": "2019-01-10T12:24:27.000Z",
                    "updated-at": "2019-01-10T12:24:27.000Z",
                    "resource-id": 1,
                    "resource-type": "Domain",
                    "resource-type-name": "Domain",
                    "resource-name": "example.com"
                },
                "relationships": {}
            }
          }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/expirations/{id} endpoint (Retrieve an expiration for a particular organization)

        Returns a single expiration with the given ID or a single expiration for a specified organization.

        Example return value:

        {
          "data": {
                "id": "1",
                "type": "expirations",
                "attributes": {
                    "organization-id": 1,
                    "organization-name": "Happy Frog",
                    "resource-url": "https://example.com/1/expirations/1",
                    "description": "Domain expiration",
                    "expiration-date": "2019-02-07T00:00:00.000Z",
                    "created-at": "2019-01-10T12:24:27.000Z",
                    "updated-at": "2019-01-10T12:24:27.000Z",
                    "resource-id": 1,
                    "resource-type": "Domain",
                    "resource-type-name": "Domain",
                    "resource-name": "example.com"
                },
                "relationships": {}
            }
          }

    .PARAMETER FilterDescription
        Notes: Comma separated values

    .PARAMETER FilterExpirationDate
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterRangeExpirationDate
        Notes: Comma separated values

        To filter on a specific range, supply two comma-separated values (e.g. "2, 10" is filtering for all that are greater than or equal to 2 and less than or equal to 10). Or, an asterisk ( * ) can filter on values either greater than or equal to (e.g. "2, *"), or less than or equal to ("*, 10")

    .PARAMETER FilterResourceId
        Notes: Comma separated values

    .PARAMETER FilterResourceName
        Notes: Comma separated values

    .PARAMETER FilterResourceTypeName
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'id', 'organization_id', 'expiration_date', 'created_at', 'updated_at'

        Allowed values:
        'id', '-id', 'organization_id', '-organization_id', 'expiration_date', '-expiration_date', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueExpiration

        Returns the result of the /expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -AllResults

        Returns every item from the /expirations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/expirations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueExpiration -Id 12345

        Returns the result of the /expirations/{id} endpoint

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/expirations/{id} endpoint

    .NOTES
        Endpoint : GET /expirations
        Endpoint : GET /organizations/{organization_id}/relationships/expirations
        Endpoint : GET /expirations/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/expirations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Expirations/Get-ITGlueExpiration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterDescription,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterExpirationDate,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterRangeExpirationDate,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterResourceId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterResourceName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterResourceTypeName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('id', '-id', 'organization_id', '-organization_id', 'expiration_date', '-expiration_date', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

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
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/expirations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterDescription' = 'filter[description]'; 'FilterExpirationDate' = 'filter[expiration_date]'; 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterRangeExpirationDate' = 'filter[range][expiration_date]'; 'FilterResourceId' = 'filter[resource_id]'; 'FilterResourceName' = 'filter[resource_name]'; 'FilterResourceTypeName' = 'filter[resource_type_name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/expirations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/expirations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/expirations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterDescription' = 'filter[description]'; 'FilterExpirationDate' = 'filter[expiration_date]'; 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterRangeExpirationDate' = 'filter[range][expiration_date]'; 'FilterResourceId' = 'filter[resource_id]'; 'FilterResourceName' = 'filter[resource_name]'; 'FilterResourceTypeName' = 'filter[resource_type_name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
