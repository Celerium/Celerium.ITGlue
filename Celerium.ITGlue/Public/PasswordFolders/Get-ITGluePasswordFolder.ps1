function Get-ITGluePasswordFolder {
<#
    .SYNOPSIS
        List all password folders for a particular organization / Retrieve a password folder for a particular organization

    .DESCRIPTION
        Parameter set [ ByOrganization ] - The Get-ITGluePasswordFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/password_folders endpoint (List all password folders for a particular organization)

        Returns a list of password folders for a specified organization.

        Filtering by parent_id:

        Omit filter[parent_id]        - returns all password folders
        filter[parent_id]=null        - returns all password folders (no filter applied)
        filter[parent_id]=0           - returns only root-level folders
        filter[parent_id]=<id>        - returns direct child folders of the given parent folder

        Note: Only a single value is accepted; comma-separated values are ignored and return empty results

        Password counts:

        passwords-count        - non-archived passwords directly in the folder
        total-passwords-count  - non-archived passwords in the folder and all of its subfolders that the
                                 requesting user can see, the number shown in the web Passwords list.
                                 Only returned when with_total_passwords_count=true is passed.

        Like the web, total-passwords-count only counts the passwords the passwords endpoint lists for the requesting user: deleted passwords, restricted passwords the user has no access to and other users' personal passwords are not counted, and neither are passwords in folders the user can't see. passwords-count does not check permissions and includes deleted passwords, so for a folder without subfolders it can be higher than total-passwords-count.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "password-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/passwords/folder/1",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [],
                "name": "Parent Folder",
                "parent-id": null,
                "created-at": "2019-07-29T14:36:37.000Z",
                "updated-at": "2019-07-29T14:36:37.000Z",
                "passwords-count": 1,
                "total-passwords-count": 3
              }
            },
            {
              "id": "2",
              "type": "password-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/passwords/folder/2",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [1],
                "name": "Child Folder",
                "parent-id": 1,
                "created-at": "2019-07-30T14:36:37.000Z",
                "updated-at": "2019-07-30T14:36:37.000Z",
                "passwords-count": 2,
                "total-passwords-count": 2
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGluePasswordFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/password_folders/{id} endpoint (Retrieve a password folder for a particular organization)

        Returns the details of an existing password folder. total-passwords-count is only returned when with_total_passwords_count=true is passed.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "password-folders",
            "attributes": {
              "organization-id": 1,
              "organization-name": "Happy Frog",
              "resource-url": "https://example.com/1/passwords/folder/2",
              "restricted": false,
              "my-glue": false,
              "ancestor-ids": [1],
              "name": "Child Folder",
              "parent-id": 1,
              "created-at": "2019-07-30T14:36:37.000Z",
              "updated-at": "2019-07-30T14:36:37.000Z",
              "passwords-count": 2,
              "total-passwords-count": 2
            }
          }
        }

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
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

    .PARAMETER WithTotalPasswordsCount
        When true, adds 'total-passwords-count' to each folder: non-archived passwords the user can see

        in the folder and all subfolders the user can see.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

        Allowed values:
        'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/password_folders endpoint

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/password_folders endpoint

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/password_folders endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/password_folders/{id} endpoint

    .NOTES
        Endpoint : GET /organizations/{organization_id}/relationships/password_folders
        Endpoint : GET /organizations/{organization_id}/relationships/password_folders/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/Get-ITGluePasswordFolder.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByOrganization')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('with_total_passwords_count')]
        [bool]$WithTotalPasswordsCount,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors')]
        [string[]]$Include,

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
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'WithTotalPasswordsCount' = 'with_total_passwords_count' }
            }
            default {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]'; 'WithTotalPasswordsCount' = 'with_total_passwords_count' }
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
