function Set-ITGlueGroup {
<#
    .SYNOPSIS
        Bulk update groups / Update group

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueGroup cmdlet invokes the PATCH method of the /groups endpoint (Bulk update groups)

        Updates a list of groups in bulk. The bulk update PATCH format is similar to the response from a GET on a list resource. It accepts a partial representation of each group-only the attributes you provide will be updated; all others remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "groups",
              "attributes": {
                "id": 1,
                "name": "New Group Name",
                "auto_add_new_organizations": true,
                "accounts_user_ids": [1, 2, 3]
              }
            },
            {
              "type": "groups",
              "attributes": {
                "id": 2,
                "name": "Another Group Name"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueGroup cmdlet invokes the PATCH method of the /groups/{id} endpoint (Update group)

        Updates a group.

        Sample Payload:

        {
          "data": {
            "type": "groups",
            "attributes": {
              "name": "Itglue",
              "accounts_user_ids": [1, 2, 3]
            }
          }
        }
          Response:
        {
            "data": {
                "id": "1",
                "type": "groups",
                "attributes": {
                    "name": "ITGlue",
                    "created-at": "2022-10-06T18:39:51.000Z",
                    "updated-at": "2025-01-17T21:14:45.000Z",
                    "description": "",
                    "my-glue": true,
                    "my-glue-account-id": 1,
                    "hide-from-my-glue": false,
                    "auto-add-new-organizations": false
                },
                "relationships": {}
            }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - groups
        - attributes (object):
          - auto_add_new_organizations (boolean) - Automatically add new organizations to this group
          - description (string) - Description of the group
          - hide_from_my_glue (boolean) - Hide this group from my glue
          - id (integer) - Unique identifier for the group bulk update
          - name (string) - Name of the group

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueGroup -Data @{} -WhatIf

        Shows the PATCH request to the /groups endpoint without sending it

    .EXAMPLE
        Set-ITGlueGroup -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /groups/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /groups
        Endpoint : PATCH /groups/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Groups/Set-ITGlueGroup.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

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
                $ResourceUri = "/groups/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/groups"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterName' = 'filter[name]' }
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
