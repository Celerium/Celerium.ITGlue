function Get-ITGluePassword {
<#
    .SYNOPSIS
        List all passwords in your account / List all passwords for a particular organization / Retrieve a password / Retrieve a password for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGluePassword cmdlet invokes the GET method of the /passwords endpoint (List all passwords in your account)

        Returns a list of passwords for all organizations or for a specified organization.

        Use 'filter[password_folder_id]' to scope passwords by folder. Passing 'null' or an empty value returns all passwords, '0' returns root folder passwords, and a positive folder id returns passwords in that folder.

        Example return value:

        {
          "data": [
            {
              "id": "54",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/541",
                "restricted": false,
                "my-glue": false,
                "name": "Office 365 Admin",
                "autofill-selectors": null,
                "username": "tech@happyfrog.itglue.com",
                "url": "https://login.itglue.com/",
                "notes": "Admin account for all Office 365 users at Happy Frog.",
                "password-updated-at": "2017-08-24T00:34:40.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2014-07-02T21:36:45.000Z",
                "updated-at": "2018-01-30T22:32:34.000Z"
              }
            },
            {
              "id": "69",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/6970",
                "restricted": true,
                "my-glue": false,
                "name": "Pre-Shared Key",
                "autofill-selectors": null,
                "username": null,
                "url": null,
                "notes": null,
                "password-updated-at": "2016-07-25T21:06:00.000Z",
                "updated-by": null,
                "resource-id": 28631,
                "resource-type": "flexible-asset-trait",
                "cached-resource-type-name": "Wireless",
                "cached-resource-name": "Detroit Office Wireless",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2014-12-15T18:09:34.000Z",
                "updated-at": "2018-01-30T22:34:16.000Z"
              }
            },
            {
              "id": "177",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/17702",
                "restricted": false,
                "my-glue": false,
                "name": "GoDaddy SSL Account",
                "autofill-selectors": null,
                "username": "admin",
                "url": "https://example.com",
                "notes": null,
                "password-updated-at": "2017-08-01T19:08:24.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2015-03-05T16:25:40.000Z",
                "updated-at": "2018-01-30T22:32:40.000Z"
              }
            },
            {
              "id": "222",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/222232",
                "restricted": false,
                "my-glue": false,
                "name": "UPS Web Interface",
                "autofill-selectors": null,
                "username": "administrator",
                "password": "p4ssw0rd",
                "url": "http://10.10.10.5:5020",
                "notes": null,
                "password-updated-at": "2015-12-16T00:56:49.000Z",
                "updated-by": 44234,
                "resource-id": 2282563,
                "resource-type": "Configuration",
                "cached-resource-type-name": "Configuration",
                "cached-resource-name": "HF-SF-UPS01",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2015-12-16T00:56:49.000Z",
                "updated-at": "2017-12-22T12:31:40.000Z"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGluePassword cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/passwords endpoint (List all passwords for a particular organization)

        Returns a list of passwords for all organizations or for a specified organization.

        Use 'filter[password_folder_id]' to scope passwords by folder. Passing 'null' or an empty value returns all passwords, '0' returns root folder passwords, and a positive folder id returns passwords in that folder.

        Example return value:

        {
          "data": [
            {
              "id": "54",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/541",
                "restricted": false,
                "my-glue": false,
                "name": "Office 365 Admin",
                "autofill-selectors": null,
                "username": "tech@happyfrog.itglue.com",
                "url": "https://login.itglue.com/",
                "notes": "Admin account for all Office 365 users at Happy Frog.",
                "password-updated-at": "2017-08-24T00:34:40.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2014-07-02T21:36:45.000Z",
                "updated-at": "2018-01-30T22:32:34.000Z"
              }
            },
            {
              "id": "69",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/6970",
                "restricted": true,
                "my-glue": false,
                "name": "Pre-Shared Key",
                "autofill-selectors": null,
                "username": null,
                "url": null,
                "notes": null,
                "password-updated-at": "2016-07-25T21:06:00.000Z",
                "updated-by": null,
                "resource-id": 28631,
                "resource-type": "flexible-asset-trait",
                "cached-resource-type-name": "Wireless",
                "cached-resource-name": "Detroit Office Wireless",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2014-12-15T18:09:34.000Z",
                "updated-at": "2018-01-30T22:34:16.000Z"
              }
            },
            {
              "id": "177",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/17702",
                "restricted": false,
                "my-glue": false,
                "name": "GoDaddy SSL Account",
                "autofill-selectors": null,
                "username": "admin",
                "url": "https://example.com",
                "notes": null,
                "password-updated-at": "2017-08-01T19:08:24.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2015-03-05T16:25:40.000Z",
                "updated-at": "2018-01-30T22:32:40.000Z"
              }
            },
            {
              "id": "222",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/222232",
                "restricted": false,
                "my-glue": false,
                "name": "UPS Web Interface",
                "autofill-selectors": null,
                "username": "administrator",
                "password": "p4ssw0rd",
                "url": "http://10.10.10.5:5020",
                "notes": null,
                "password-updated-at": "2015-12-16T00:56:49.000Z",
                "updated-by": 44234,
                "resource-id": 2282563,
                "resource-type": "Configuration",
                "cached-resource-type-name": "Configuration",
                "cached-resource-name": "HF-SF-UPS01",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2015-12-16T00:56:49.000Z",
                "updated-at": "2017-12-22T12:31:40.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGluePassword cmdlet invokes the GET method of the /passwords/{id} endpoint (Retrieve a password)

        Returns the details of an existing password.

        Example return value:

        {
          "data": {
            "id": "54",
            "type": "passwords",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "http://example.com/1013/passwords/541",
              "restricted": false,
              "my-glue": false,
              "name": "Office 365 Admin",
              "autofill-selectors": null,
              "username": "tech@happyfrog.itglue.com",
              "password": "p4ssw0rd",
              "url": "https://login.itglue.com/",
              "notes": "Admin account for all Office 365 users at Happy Frog.",
              "password-updated-at": "2017-08-24T00:34:40.000Z",
              "updated-by": 4444,
              "resource-id": null,
              "resource-type": null,
              "cached-resource-type-name": null,
              "cached-resource-name": null,
              "password-category-id": 15,
              "password-category-name": "Cloud",
              "created-at": "2014-07-02T21:36:45.000Z",
              "updated-at": "2018-01-30T22:32:34.000Z",
              "is-live": true
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGluePassword cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/passwords/{id} endpoint (Retrieve a password for a particular organization)

        Returns the details of an existing password.

        Example return value:

        {
          "data": {
            "id": "54",
            "type": "passwords",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "http://example.com/1013/passwords/541",
              "restricted": false,
              "my-glue": false,
              "name": "Office 365 Admin",
              "autofill-selectors": null,
              "username": "tech@happyfrog.itglue.com",
              "password": "p4ssw0rd",
              "url": "https://login.itglue.com/",
              "notes": "Admin account for all Office 365 users at Happy Frog.",
              "password-updated-at": "2017-08-24T00:34:40.000Z",
              "updated-by": 4444,
              "resource-id": null,
              "resource-type": null,
              "cached-resource-type-name": null,
              "cached-resource-name": null,
              "password-category-id": 15,
              "password-category-name": "Cloud",
              "created-at": "2014-07-02T21:36:45.000Z",
              "updated-at": "2018-01-30T22:32:34.000Z",
              "is-live": true
            }
          }
        }

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterCachedResourceName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPasswordCategoryId
        Notes: Comma separated values

    .PARAMETER FilterPasswordFolderId
        Notes: Comma separated values

    .PARAMETER FilterUrl
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'network_glue_networks', 'attachments', 'rotatable_password', 'updater', 'shared_links', 'active_shared_links', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'network_glue_networks', 'attachments', 'rotatable_password', 'updater', 'shared_links', 'active_shared_links', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'username', 'url', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'username', '-username', 'url', '-url', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ShowPassword
        defaults to 'true', Can be set to 'false' to not return the password

    .PARAMETER VersionId
        Set the password's version ID to return it's revision

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGluePassword

        Returns the result of the /passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -AllResults

        Returns every item from the /passwords endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/passwords endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePassword -Id 12345

        Returns the result of the /passwords/{id} endpoint

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/passwords/{id} endpoint

    .NOTES
        Endpoint : GET /passwords
        Endpoint : GET /organizations/{organization_id}/relationships/passwords
        Endpoint : GET /passwords/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/passwords/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Passwords/Get-ITGluePassword.html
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
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterCachedResourceName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterPasswordCategoryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterPasswordFolderId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterUrl,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('network_glue_networks', 'attachments', 'rotatable_password', 'updater', 'shared_links', 'active_shared_links', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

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
        [ValidateSet('name', '-name', 'username', '-username', 'url', '-url', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('show_password')]
        [bool]$ShowPassword,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('version_id')]
        [int64]$VersionId,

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
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id' -NameMap @{ 'ShowPassword' = 'show_password'; 'VersionId' = 'version_id' }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'ShowPassword' = 'show_password'; 'VersionId' = 'version_id' }
            }
            default {
                $ResourceUri = "/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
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
