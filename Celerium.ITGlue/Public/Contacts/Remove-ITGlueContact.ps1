function Remove-ITGlueContact {
<#
    .SYNOPSIS
        Delete multiple contacts / Delete multiple contacts for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueContact cmdlet invokes the DELETE method of the /contacts endpoint (Delete multiple contacts)

        Deletes one or more specified contacts. Returns the deleted contacts and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "contacts",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Remove-ITGlueContact cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/contacts endpoint (Delete multiple contacts for a particular organization)

        Deletes one or more specified contacts. Returns the deleted contacts and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "contacts",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - contacts
        - attributes (object):
          - id (integer)

    .PARAMETER FilterContactTypeId
        Notes: Comma separated values

    .PARAMETER FilterFirstName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterImportant
        Notes: Comma separated values

    .PARAMETER FilterLastName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPrimaryEmail
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterTitle
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueContact -Data @{} -WhatIf

        Shows the DELETE request to the /contacts endpoint without sending it

    .EXAMPLE
        Remove-ITGlueContact -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/contacts endpoint without sending it

    .NOTES
        Endpoint : DELETE /contacts
        Endpoint : DELETE /organizations/{organization_id}/relationships/contacts

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterFirstName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterImportant,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterLastName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPrimaryEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterTitle,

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
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]' }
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
