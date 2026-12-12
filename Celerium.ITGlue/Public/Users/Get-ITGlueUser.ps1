function Get-ITGlueUser {
<#
    .SYNOPSIS
        List all users / Retrieve a user

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueUser cmdlet invokes the GET method of the /users endpoint (List all users)

        Returns a list of the users in your account.

        Example return value:

        {
          "data": [
            {
              "id": "35",
              "type": "users",
              "attributes": {
                "first-name": "Carl",
                "last-name": "Beck",
                "role-name": "Editor",
                "email": "carl.beck@krakentechs.com",
                "avatar": "",
                "invitation-sent-at": "2016-10-12T21:15:00.000Z",
                "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-ip": 127.0.0.1,
                "last-sign-in-at": "2016-10-12T21:15:00.000Z",
                "last-sign-in-ip": 127.0.0.1,
                "reputation": 6543,
                "my-glue": false,
                "my-glue-account-id": null
              }
            },
            {
              "id": "36",
              "type": "users",
              "attributes": {
                "first-name": "Larry",
                "last-name": null,
                "role-name": "Creator",
                "email": "larry.watson@krakentechs.com",
                "avatar": "",
                "invitation-sent-at": "2016-10-12T21:15:00.000Z",
                "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-ip": 127.0.0.1,
                "last-sign-in-at": "2016-10-12T21:15:00.000Z",
                "last-sign-in-ip": 127.0.0.1,
                "reputation": 4927,
                "my-glue": false,
                "my-glue-account-id": null
              }
            },
            {
              "id": "37",
              "type": "users",
              "attributes": {
                "first-name": "Jackie",
                "last-name": "Tilds",
                "role-name": "Lite",
                "email": "jackie@happyfrog.itglue.com",
                "avatar": "",
                "invitation-sent-at": "2016-10-12T21:15:00.000Z",
                "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-ip": 127.0.0.1,
                "last-sign-in-at": "2016-10-12T21:15:00.000Z",
                "last-sign-in-ip": 127.0.0.1,
                "reputation": 4749,
                "my-glue": true,
                "my-glue-account-id": 2
              }
          }
        ]

        }

        Parameter set [ ById ] - The Get-ITGlueUser cmdlet invokes the GET method of the /users/{id} endpoint (Retrieve a user)

        Returns information about one user. When the 'check_authorization' parameter is provided, the response includes a 'resource-authorizations' attribute containing authorization status for the requested resource types. Example return value:

        {
          "data": {
            "id": "35",
            "type": "users",
            "attributes": {
              "first-name": "Carl",
              "last-name": "Beck",
              "role-name": "Editor",
              "email": "carl.beck@krakentechs.com",
              "avatar": "",
              "invitation-sent-at": "2016-10-12T21:15:00.000Z",
              "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
              "current-sign-in-at": "2016-10-12T21:15:00.000Z",
              "current-sign-in-ip": 127.0.0.1,
              "last-sign-in-at": "2016-10-12T21:15:00.000Z",
              "last-sign-in-ip": 127.0.0.1,
              "reputation": 6543,
              "my-glue": true,
              "my-glue-account-id": 2,
              "resource-authorizations": {
                "document": true,
                "password": false
              },
            }
          }
        }

    .PARAMETER FilterEmail
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER FilterRoleName
        Notes: Comma separated values

    .PARAMETER FilterSalesforceId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'email', 'reputation', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'email', '-email', 'reputation', '-reputation', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER CheckAuthorization
        Comma-separated list of resource types to check authorization for

        (e.g., 'Document,Password,Configuration'). When provided, adds 'resource-authorizations'
        to the response with authorization status for each requested type.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueUser

        Returns the result of the /users endpoint

    .EXAMPLE
        Get-ITGlueUser -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /users endpoint

    .EXAMPLE
        Get-ITGlueUser -AllResults

        Returns every item from the /users endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueUser -Id 12345

        Returns the result of the /users/{id} endpoint

    .NOTES
        Endpoint : GET /users
        Endpoint : GET /users/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Users/Get-ITGlueUser.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterRoleName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterSalesforceId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'email', '-email', 'reputation', '-reputation', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Alias('check_authorization')]
        [string]$CheckAuthorization,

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
                $ResourceUri = "/users/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id' -NameMap @{ 'CheckAuthorization' = 'check_authorization' }
            }
            default {
                $ResourceUri = "/users"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterEmail' = 'filter[email]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterRoleName' = 'filter[role_name]'; 'FilterSalesforceId' = 'filter[salesforce_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
