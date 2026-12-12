function Get-ITGlueChecklist {
<#
    .SYNOPSIS
        List all checklists in your account / List all checklists for a particular organization / Retrieve a checklist / Retrieve a checklist for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /checklists endpoint (List all checklists in your account)

        Returns a list of checklists in your account.

        Parameter set [ ByOrganization ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/checklists endpoint (List all checklists for a particular organization)

        Returns a list of checklists in your account.

        Parameter set [ ById ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /checklists/{id} endpoint (Retrieve a checklist)

        Returns the details of an existing checklist.

        Parameter set [ ByOrganizationById ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/checklists/{id} endpoint (Retrieve a checklist for a particular organization)

        Returns the details of an existing checklist.

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'attachments', 'checklist_tasks', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'attachments', 'checklist_tasks', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'completed', 'created_at', 'updated_at'

        Allowed values:
        'completed', '-completed', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueChecklist

        Returns the result of the /checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -AllResults

        Returns every item from the /checklists endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/checklists endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueChecklist -Id 12345

        Returns the result of the /checklists/{id} endpoint

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/checklists/{id} endpoint

    .NOTES
        Endpoint : GET /checklists
        Endpoint : GET /organizations/{organization_id}/relationships/checklists
        Endpoint : GET /checklists/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/checklists/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Checklists/Get-ITGlueChecklist.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('attachments', 'checklist_tasks', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('completed', '-completed', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
