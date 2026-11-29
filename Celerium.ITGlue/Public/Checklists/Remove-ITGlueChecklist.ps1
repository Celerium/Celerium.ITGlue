function Remove-ITGlueChecklist {
<#
    .SYNOPSIS
        Delete multiple checklists / Delete multiple checklists for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueChecklist cmdlet invokes the DELETE method of the /checklists endpoint (Delete multiple checklists)

        Deletes one or more specified checklists.

        Parameter set [ ByOrganization ] - The Remove-ITGlueChecklist cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/checklists endpoint (Delete multiple checklists for a particular organization)

        Deletes one or more specified checklists.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - checklists
        - attributes (object):
          - id (integer)

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        The IDs of the checklists to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueChecklist -Data @{} -WhatIf

        Shows the DELETE request to the /checklists endpoint without sending it

    .EXAMPLE
        Remove-ITGlueChecklist -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/checklists endpoint without sending it

    .NOTES
        Endpoint : DELETE /checklists
        Endpoint : DELETE /organizations/{organization_id}/relationships/checklists

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Checklists/Remove-ITGlueChecklist.html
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
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'checklists'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
            default {
                $ResourceUri = "/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'checklists'; attributes = @{ 'id' = $Item } } })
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
