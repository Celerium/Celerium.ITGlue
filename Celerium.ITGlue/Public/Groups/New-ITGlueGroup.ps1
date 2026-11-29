function New-ITGlueGroup {
<#
    .SYNOPSIS
        Create a group

    .DESCRIPTION
        The New-ITGlueGroup cmdlet invokes the POST method of the /groups endpoint (Create a group)

        Creates a group.

        Sample Payload:

        {
            "data": {
                "type": "groups",
                "attributes": {
                    "name": "my group"
                },
                "relationships": {
                    "my-glue-account": {
                        "data": {
                            "type": "my-glue-account",
                            "attributes": {
                                "id": 1688
                            }
                        }
                    },
                    "users": {
                        "data": [
                            {
                                "type": "users",
                                "attributes": {
                                    "id": 33850
                                }
                            }
                        ]
                    },
                    "organizations": {
                        "data": [
                            {
                                "type": "organizations",
                                "attributes": {
                                    "id": 998356
                                }
                            }
                        ]
                    }
                }
            }
        }
          Response:
        {
            "data": {
                "id": "21217",
                "type": "groups",
                "attributes": {
                    "name": "my group",
                    "created-at": "2025-04-16T15:34:28.000Z",
                    "updated-at": "2025-04-16T15:34:28.000Z",
                    "description": null,
                    "my-glue": true,
                    "my-glue-account-id": 1688,
                    "hide-from-my-glue": false,
                    "auto-add-new-organizations": false
                },
                "relationships": {
                    "my-glue-account": {
                        "data": {
                            "id": "1688",
                            "type": "my_glue_account"
                        }
                    },
                    "organizations": {
                        "data": [
                            {
                                "id": "998356",
                                "type": "organizations"
                            }
                        ]
                    }
                }
            }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - groups
        - attributes (object):
          - accounts_user_ids (array) - Array of account user ids
          - auto_add_new_organizations (boolean) - Automatically add new organizations to this group
          - description (string) - Description of the group
          - hide_from_my_glue (boolean) - Hide this group from my glue
          - id (integer) - Unique identifier for the group bulk update
          - name (string) - Name of the group

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueGroup -Data @{} -WhatIf

        Shows the POST request to the /groups endpoint without sending it

    .NOTES
        Endpoint : POST /groups

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Groups/New-ITGlueGroup.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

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

        $ResourceUri = "/groups"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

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
