function New-ITGluePasswordFolder {
<#
    .SYNOPSIS
        Create a password folder for a particular organization

    .DESCRIPTION
        The New-ITGluePasswordFolder cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/password_folders endpoint (Create a password folder for a particular organization)

        Creates a new password folder under the organization specified in the ID parameter. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "password-folders",
            "attributes": {
              "name": "Child Folder",
              "parent-id": 1,
              "restricted": false
            }
          }
        }

        To create multiple password folders, the JSON object will look something like:

        {
          "data": [
            {
              "type": "password-folders",
              "attributes": {...}
            },
            {
              "type": "password-folders",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - password_folders
        - attributes (object):
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - parent_id (integer)
          - restricted (boolean)

    .PARAMETER Name
        The name of the password folder

        Sets the name attribute of the request body when -Data is not used

    .PARAMETER Restricted
        Restricts the access to the password folder

        Sets the restricted attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGluePasswordFolder -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/password_folders endpoint without sending it

    .NOTES
        Endpoint : POST /organizations/{organization_id}/relationships/password_folders

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/New-ITGluePasswordFolder.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [switch]$Restricted,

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

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Name', 'Restricted'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('Name')) { $Attributes['name'] = $Name }
            if ($PSBoundParameters.ContainsKey('Restricted')) { $Attributes['restricted'] = $Restricted.IsPresent }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -Name, -Restricted" }
            $HasData = $true
            $RequestData = @{ type = 'password-folders'; attributes = $Attributes }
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
