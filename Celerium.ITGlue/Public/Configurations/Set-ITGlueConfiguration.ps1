function Set-ITGlueConfiguration {
<#
    .SYNOPSIS
        Update multiple configurations / Update a configuration / Update a configuration for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueConfiguration cmdlet invokes the PATCH method of the /configurations endpoint (Update multiple configurations)

        Updates a list of items, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Unprocessable Entity error if any relationships are present in the request. Returns 422 Unprocessable Entity error if trying to update an externally synced record on attributes other than: archived, asset_tag, notes, purchased_at, restricted, serial_number, warranty_expires_at, mitp_device_expiration_date, mitp_end_of_life_date

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {
                "id": "456",
                "location-id": 126
              }
            },
            {
              "type": "configurations",
              "attributes": {
                "id": "455",
                "location-id": 126
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueConfiguration cmdlet invokes the PATCH method of the /configurations/{id} endpoint (Update a configuration)

        Updates the details of an existing configuration. Returns 422 Unprocessable Entity error if any relationships are present in the request. Returns 422 Unprocessable Entity error if trying to update an externally synced record on attributes other than: archived, asset_tag, notes, purchased_at, restricted, serial_number, warranty_expires_at, mitp_device_expiration_date, mitp_end_of_life_date

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configurations",
            "attributes": {
              "name": "HF-SF-SW01",
              "hostname": "HFSFSW01",
              "location-id": 126
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueConfiguration cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/configurations/{id} endpoint (Update a configuration for a particular organization)

        Updates the details of an existing configuration. Returns 422 Unprocessable Entity error if any relationships are present in the request. Returns 422 Unprocessable Entity error if trying to update an externally synced record on attributes other than: archived, asset_tag, notes, purchased_at, restricted, serial_number, warranty_expires_at, mitp_device_expiration_date, mitp_end_of_life_date

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configurations",
            "attributes": {
              "name": "HF-SF-SW01",
              "hostname": "HFSFSW01",
              "location-id": 126
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configurations
        - attributes (object):
          - archived (boolean)
          - asset_tag (string)
          - configuration_status_id (integer)
          - configuration_type_id (integer)
          - contact_id (integer)
          - default_gateway (string)
          - hostname (string)
          - id (integer) - Required identifier for bulk updates
          - installed_at (string)
          - installed_by (string)
          - location_id (integer)
          - mac_address (string) - 17 Character limit
          - manufacturer_id (integer)
          - mitp_device_expiration_date (string)
          - mitp_end_of_life_date (string)
          - model_id (integer)
          - name (string)
          - notes (string)
          - operating_system_id (integer)
          - operating_system_notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - position (string)
          - primary_ip (string) - IP4 and IP6 are supported
          - purchased_at (string)
          - purchased_by (string)
          - restricted (boolean)
          - serial_number (string)
          - warranty_expires_at (string)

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

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueConfiguration -Data @{} -WhatIf

        Shows the PATCH request to the /configurations endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfiguration -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configurations/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfiguration -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/configurations/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /configurations
        Endpoint : PATCH /configurations/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/configurations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Configurations/Set-ITGlueConfiguration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterAssetTag,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterConfigurationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterConfigurationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterContactId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterMacAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterRmmId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x')]
        [string]$FilterRmmIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterSerialNumber,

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
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/configurations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
