function Get-ITGluePasswordCategory {
<#
    .SYNOPSIS
        List all password categories / Retrieve a password category

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGluePasswordCategory cmdlet invokes the GET method of the /password_categories endpoint (List all password categories)

        Returns a list of password categories in your account.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "password-categories",
              "attributes": {
                "name": "Application",
                "created-at": "2018-02-23T00:57:22.000Z",
                "updated-at": "2018-02-23T00:57:22.000Z",
                "passwords-count": 85
              }
            },
            {
              "id": "2",
              "type": "password-categories",
              "attributes": {
                "name": "Cloud",
                "created-at": "2018-02-23T00:57:22.000Z",
                "updated-at": "2018-02-23T00:57:22.000Z",
                "passwords-count": 91
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGluePasswordCategory cmdlet invokes the GET method of the /password_categories/{id} endpoint (Retrieve a password category)

        Returns the details of an existing password category.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "password-categories",
            "attributes": {
              "name": "Application",
              "created-at": "2018-02-23T00:57:22.000Z",
              "updated-at": "2018-02-23T00:57:22.000Z",
              "passwords-count": 85
            }
          }
        }

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGluePasswordCategory

        Returns the result of the /password_categories endpoint

    .EXAMPLE
        Get-ITGluePasswordCategory -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /password_categories endpoint

    .EXAMPLE
        Get-ITGluePasswordCategory -AllResults

        Returns every item from the /password_categories endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePasswordCategory -Id 12345

        Returns the result of the /password_categories/{id} endpoint

    .NOTES
        Endpoint : GET /password_categories
        Endpoint : GET /password_categories/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordCategories/Get-ITGluePasswordCategory.html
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
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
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
                $ResourceUri = "/password_categories/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/password_categories"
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
