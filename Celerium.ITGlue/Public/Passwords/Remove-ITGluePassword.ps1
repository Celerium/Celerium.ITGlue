function Remove-ITGluePassword {
<#
    .SYNOPSIS
        Delete multiple passwords / Delete a password / Delete multiple passwords for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGluePassword cmdlet invokes the DELETE method of the /passwords endpoint (Delete multiple passwords)

        Deletes one or more specified passwords. Returns the deleted passwords and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "passwords",
              "attributes": {
                 "id": 24
              }
            }
          ]
        }

        Parameter set [ ById ] - The Remove-ITGluePassword cmdlet invokes the DELETE method of the /passwords/{id} endpoint (Delete a password)

        Destroys a single password with its ID. Returns a 204 status code if successful.

        Parameter set [ ByOrganizationById ] - The Remove-ITGluePassword cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/passwords/{id} endpoint (Delete multiple passwords for a particular organization)

        Deletes one or more specified passwords. Returns the deleted passwords and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "passwords",
              "attributes": {
                 "id": 24
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - passwords
        - attributes (object):
          - id (integer)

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

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGluePassword -Data @{} -WhatIf

        Shows the DELETE request to the /passwords endpoint without sending it

    .EXAMPLE
        Remove-ITGluePassword -Id 12345 -WhatIf

        Shows the DELETE request to the /passwords/{id} endpoint without sending it

    .EXAMPLE
        Remove-ITGluePassword -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/passwords/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /passwords
        Endpoint : DELETE /passwords/{id}
        Endpoint : DELETE /organizations/{organization_id}/relationships/passwords/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Passwords/Remove-ITGluePassword.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterCachedResourceName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterPasswordCategoryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterPasswordFolderId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterUrl,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
