function Get-ITGlueGroup {
<#
    .SYNOPSIS
        List all groups in your account / Retrieve a group

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueGroup cmdlet invokes the GET method of the /groups endpoint (List all groups in your account)

        Returns a list of groups in your account.

        Example return value:

        {
          "data": [
            {
              "id": "42",
              "type": "groups",
              "attributes": {
                "name": "Tech",
                "description": null,
                "my-glue": false,
                "my-glue-account-id": null,
                "hide-from-my-glue": false,
                "auto-add-new-organizations": false,
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "43",
              "type": "groups",
              "attributes": {
                "name": "Senior Tech",
                "description": null,
                "my-glue": false,
                "my-glue-account-id": null,
                "hide-from-my-glue": false,
                "auto-add-new-organizations": false,
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueGroup cmdlet invokes the GET method of the /groups/{id} endpoint (Retrieve a group)

        Returns the details of an existing group.

        Example return value:

        {
          "data": {
            "id": "42",
            "type": "groups",
            "attributes": {
              "name": "Tech",
              "description": null,
              "my-glue": false,
              "my-glue-account-id": null,
              "hide-from-my-glue": false,
              "auto-add-new-organizations": false,
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'users', 'organizations', 'resource_type_restrictions', 'my_glue_account'

        Allowed values:
        'users', 'organizations', 'resource_type_restrictions', 'my_glue_account'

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
        Get-ITGlueGroup

        Returns the result of the /groups endpoint

    .EXAMPLE
        Get-ITGlueGroup -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /groups endpoint

    .EXAMPLE
        Get-ITGlueGroup -AllResults

        Returns every item from the /groups endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueGroup -Id 12345

        Returns the result of the /groups/{id} endpoint

    .NOTES
        Endpoint : GET /groups
        Endpoint : GET /groups/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Groups/Get-ITGlueGroup.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [ValidateSet('users', 'organizations', 'resource_type_restrictions', 'my_glue_account')]
        [string[]]$Include,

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
                $ResourceUri = "/groups/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/groups"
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
