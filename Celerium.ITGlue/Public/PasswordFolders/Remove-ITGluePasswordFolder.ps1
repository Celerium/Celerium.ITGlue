function Remove-ITGluePasswordFolder {
<#
    .SYNOPSIS
        Delete multiple password folders for a particular organization

    .DESCRIPTION
        The Remove-ITGluePasswordFolder cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/password_folders endpoint (Delete multiple password folders for a particular organization)

        Deletes one or more specified password folders. Returns the deleted password folders and a 200 status code if successful. Returns 422 Unprocessable Entity error if trying to delete a password folder that has dependent folders or passwords.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "password-folders",
              "attributes": {
                "id": 2
              }
            },
            {
              "type": "password-folders",
              "attributes": {
                "id": 4
              }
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
          - id (integer)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGluePasswordFolder -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/password_folders endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations/{organization_id}/relationships/password_folders

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/Remove-ITGluePasswordFolder.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterParentId,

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
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]' }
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
