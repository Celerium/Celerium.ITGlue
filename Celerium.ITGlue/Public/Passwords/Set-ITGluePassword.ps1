function Set-ITGluePassword {
<#
    .SYNOPSIS
        Update multiple passwords / Update a password / Update a password for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /passwords endpoint (Update multiple passwords)

        Updates a list of passwords, also known as bulk updating. Bulk updates using a nested relationships route are not supported.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        When Copilot Smart Assist triggers this endpoint, prefer calling 'PATCH /api/v1/copilot_smart_assist/passwords', which automatically routes to this action and applies the appropriate logging context. Legacy clients can keep using '/api/passwords' and include 'copilot_smart_assist=true' alongside the data payload to ensure activity logs and metrics are attributed to Copilot Smart Assist. Standard bulk updates can omit this flag.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {...}
            },
            {
              "type": "passwords",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /passwords/{id} endpoint (Update a password)

        Updates the details of an existing password.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "passwords",
            "name": "Meraki Dashboard Administrator Login"
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/passwords/{id} endpoint (Update a password for a particular organization)

        Updates the details of an existing password.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "passwords",
            "name": "Meraki Dashboard Administrator Login"
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - passwords
        - attributes (object):
          - archived (boolean)
          - autofill_selectors (string) - Used for identification of fields for password autofill
          - generated_password_type (string) - This value indicates if the user is using the complex password feature, and if the password is complex or pronounceable.
          - id (integer) - Required identifier for bulk updates
          - is_live (boolean) - Used for understanding - is this a live version of the password or not.
          - name (string)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - otp_secret (string) - One Time Password secret
          - password (string)
          - password_category_id (integer)
          - password_updated_at (string) - Date the password last changed
          - restricted (boolean)
          - shareable (boolean) - Indicates if password is can be shared with Secure Password Sharing feature.
          - url (string)
          - username (string)

    .PARAMETER CopilotSmartAssist
        Set to true for Copilot Smart Assist initiated bulk updates so activity logs reflect that context.

        May also be sent at the JSON body root.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ShowPassword
        defaults to 'false', Can be set to 'true' to return the password

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGluePassword -Data @{} -WhatIf

        Shows the PATCH request to the /passwords endpoint without sending it

    .EXAMPLE
        Set-ITGluePassword -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /passwords/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGluePassword -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/passwords/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /passwords
        Endpoint : PATCH /passwords/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/passwords/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Passwords/Set-ITGluePassword.html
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
        [Alias('copilot_smart_assist')]
        [bool]$CopilotSmartAssist,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('show_password')]
        [bool]$ShowPassword,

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
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data' -NameMap @{ 'ShowPassword' = 'show_password' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data' -NameMap @{ 'ShowPassword' = 'show_password' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'CopilotSmartAssist' = 'copilot_smart_assist' }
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
