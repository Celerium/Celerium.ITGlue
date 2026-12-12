function Remove-ITGlueOrganization {
<#
    .SYNOPSIS
        Delete multiple organizations

    .DESCRIPTION
        The Remove-ITGlueOrganization cmdlet invokes the DELETE method of the /organizations endpoint (Delete multiple organizations)

        Marks organizations identified by the specified organization IDs for deletion. Because it can be a long procedure to delete organizations, removal from the system may not happen immediately.

        If everything is OK, the server will return a 200 status code and the objects that will be deleted. If an organization can't be deleted or doesn't exist, an error will be returned instead.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "organizations",
              "attributes": {
                "id": 5
              }
            },
            {
              "type": "organizations",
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
        - type (string) - organizations
        - attributes (object):
          - id (integer)

    .PARAMETER FilterCreatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER FilterExcludeId
        Notes: Comma separated values

    .PARAMETER FilterExcludeName
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterGroupId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMyGlueAccountId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterPrimary
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterUpdatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganization -Data @{} -WhatIf

        Shows the DELETE request to the /organizations endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Organizations/Remove-ITGlueOrganization.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false)]
        [int64]$FilterExcludeId,

        [Parameter(Mandatory = $false)]
        [string]$FilterExcludeName,

        [Parameter(Mandatory = $false)]
        [int64]$FilterExcludeOrganizationStatusId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterExcludeOrganizationTypeId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterGroupId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterMyGlueAccountId,

        [Parameter(Mandatory = $false)]
        [string]$FilterName,

        [Parameter(Mandatory = $false)]
        [int64]$FilterOrganizationStatusId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterOrganizationTypeId,

        [Parameter(Mandatory = $false)]
        [string]$FilterPrimary,

        [Parameter(Mandatory = $false)]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false)]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false)]
        [string]$FilterUpdatedAt,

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

        $ResourceUri = "/organizations"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'FilterExcludeId' = 'filter[exclude][id]'; 'FilterExcludeName' = 'filter[exclude][name]'; 'FilterExcludeOrganizationStatusId' = 'filter[exclude][organization_status_id]'; 'FilterExcludeOrganizationTypeId' = 'filter[exclude][organization_type_id]'; 'FilterGroupId' = 'filter[group_id]'; 'FilterId' = 'filter[id]'; 'FilterMyGlueAccountId' = 'filter[my_glue_account_id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationStatusId' = 'filter[organization_status_id]'; 'FilterOrganizationTypeId' = 'filter[organization_type_id]'; 'FilterPrimary' = 'filter[primary]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterUpdatedAt' = 'filter[updated_at]' }
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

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
