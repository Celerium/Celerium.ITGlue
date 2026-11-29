function New-ITGlueExport {
<#
    .SYNOPSIS
        Create a exports

    .DESCRIPTION
        The New-ITGlueExport cmdlet invokes the POST method of the /exports endpoint (Create a exports)

        Creates a new export under the current account. The new export will be for a single organization if organization_id is specified; otherwise The new export will be for all organizations of the current account. Returns the created export record if successful.

        The actual export attachment will be created later after the export record is created. Please check back using show endpoint, you will see a downloadable url when the record shows done.

        NOTE: The following fields are only available with the feature flag 'export_password_and_granular_assets' enabled:

        - core-assets-types
        - flexible-assets-types
        - all-flexible-assets
        - include-passwords

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "exports",
            "attributes": {
              "organization-id": 1,
              "include-logs": true,
              "zip-password": "password",
              "core-assets-types": [
                "contacts",
                "configurations",
                "documents",
                "domains",
                "locations",
                "passwords",
                "ssl_certificates"
              ],
              "flexible-assets-types": [1, 2, 3, 4],
              "all-flexible-assets": false,
              "include-passwords": true
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - exports
        - attributes (object):
          - all_flexible_assets (boolean) - Defaults to false if not provided
          - core_assets_types (array) - Contains strings types of core assets which should be included into export, Nil if not provided.
          - flexible_assets_types (array) - Contains ids of flexible assets which should be included into export, Nil if not provided.
          - include_logs (boolean) - Defaults to false if not provided
          - include_passwords (boolean) - Defaults to false if not provided
          - organization_id (integer)
          - zip_password (string)

    .PARAMETER OrganizationId
        The ID of the organization to export, when not defined the entire account is exported

        Sets the organization-id attribute of the request body when -Data is not used

    .PARAMETER IncludeLogs
        Includes the logs in the export

        Sets the include-logs attribute of the request body when -Data is not used

    .PARAMETER ZipPassword
        The password of the exported zip file

        Sets the zip-password attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueExport -Data @{} -WhatIf

        Shows the POST request to the /exports endpoint without sending it

    .NOTES
        Endpoint : POST /exports

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Exports/New-ITGlueExport.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false)]
        [switch]$IncludeLogs,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ZipPassword,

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

        $ResourceUri = "/exports"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'OrganizationId', 'IncludeLogs', 'ZipPassword'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('OrganizationId')) { $Attributes['organization-id'] = $OrganizationId }
            if ($PSBoundParameters.ContainsKey('IncludeLogs')) { $Attributes['include-logs'] = $IncludeLogs.IsPresent }
            if ($PSBoundParameters.ContainsKey('ZipPassword')) { $Attributes['zip-password'] = $ZipPassword }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -OrganizationId, -IncludeLogs, -ZipPassword" }
            $HasData = $true
            $RequestData = @{ type = 'exports'; attributes = $Attributes }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
