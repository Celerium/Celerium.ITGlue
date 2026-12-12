function Remove-ITGlueConfiguration {
<#
    .SYNOPSIS
        Delete multiple configurations / Delete multiple configurations for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueConfiguration cmdlet invokes the DELETE method of the /configurations endpoint (Delete multiple configurations)

        Deletes one or more specified configurations. Returns the deleted configurations and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {
                  "id": 2
              }
            },
            {
              "type": "configurations",
              "attributes": {
                  "id": 4
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Remove-ITGlueConfiguration cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/configurations endpoint (Delete multiple configurations for a particular organization)

        Deletes one or more specified configurations. Returns the deleted configurations and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {
                  "id": 2
              }
            },
            {
              "type": "configurations",
              "attributes": {
                  "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configurations
        - attributes (object):
          - id (integer)

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterAssetTag
        Notes: Comma separated values

    .PARAMETER FilterConfigurationStatusId
        Notes: Comma separated values

    .PARAMETER FilterConfigurationTypeId
        Notes: Comma separated values

    .PARAMETER FilterContactId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMacAddress
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRmmId
        Notes: This must be accompanied by the filter for rmm_integration_type

        Notes: Comma separated values

    .PARAMETER FilterRmmIntegrationType
        Notes: Comma separated values

        Allowed values:
        'addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x'

    .PARAMETER FilterSerialNumber
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        The IDs of the configurations to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueConfiguration -Data @{} -WhatIf

        Shows the DELETE request to the /configurations endpoint without sending it

    .EXAMPLE
        Remove-ITGlueConfiguration -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/configurations endpoint without sending it

    .NOTES
        Endpoint : DELETE /configurations
        Endpoint : DELETE /organizations/{organization_id}/relationships/configurations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Configurations/Remove-ITGlueConfiguration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterAssetTag,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterConfigurationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterConfigurationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterMacAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterRmmId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x')]
        [string]$FilterRmmIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterSerialNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64[]]$Id,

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
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'configurations'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
            default {
                $ResourceUri = "/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'Id' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'configurations'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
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
