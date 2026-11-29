function Set-ITGlueChecklist {
<#
    .SYNOPSIS
        Update multiple checklists / Update multiple checklists for a particular organization / Update a checklist / Update a checklist for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /checklists endpoint (Update multiple checklists)

        Updates a list of checklists.

        Parameter set [ ByOrganization ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/checklists endpoint (Update multiple checklists for a particular organization)

        Updates a list of checklists.

        Parameter set [ ById ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /checklists/{id} endpoint (Update a checklist)

        Updates an existing checklist. Returns the updated object if successful.

        JSON data object must be located in request body:

        {
          "data": {
            "type": "checklists",
            "attributes": {
              "name": "Checklist Name",
              "description": "Checklist Description"
            }
          }
        }

        Example return value:

        {
          "data": {
            "id": "20",
            "type": "checklists",
            "attributes": {
              "assignee_id": 1,
              "assignee-name": "assigee's name",
              "creator_id": 1,
              "creator-name": "creator's name"
              "completed": true,
              "description": "Checklist Description",
              "due_date": '2018-01-01',
              "name": "Checklist Name",
              "created-at": "2017-10-19T22:31:00.000Z",
              "updated-at": "2017-10-19T22:31:00.000Z"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/checklists/{id} endpoint (Update a checklist for a particular organization)

        Updates an existing checklist. Returns the updated object if successful.

        JSON data object must be located in request body:

        {
          "data": {
            "type": "checklists",
            "attributes": {
              "name": "Checklist Name",
              "description": "Checklist Description"
            }
          }
        }

        Example return value:

        {
          "data": {
            "id": "20",
            "type": "checklists",
            "attributes": {
              "assignee_id": 1,
              "assignee-name": "assigee's name",
              "creator_id": 1,
              "creator-name": "creator's name"
              "completed": true,
              "description": "Checklist Description",
              "due_date": '2018-01-01',
              "name": "Checklist Name",
              "created-at": "2017-10-19T22:31:00.000Z",
              "updated-at": "2017-10-19T22:31:00.000Z"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - checklists
        - attributes (object):
          - assignee_id (integer)
          - checklist_template_id (integer) - Required when creating a checklist from a checklist template. \
          - completed (boolean)
          - description (string)
          - due_date (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - organization_id (integer)
          - restricted (boolean)

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueChecklist -Data @{} -WhatIf

        Shows the PATCH request to the /checklists endpoint without sending it

    .EXAMPLE
        Set-ITGlueChecklist -OrganizationId 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/checklists endpoint without sending it

    .EXAMPLE
        Set-ITGlueChecklist -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /checklists/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueChecklist -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/checklists/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /checklists
        Endpoint : PATCH /organizations/{organization_id}/relationships/checklists
        Endpoint : PATCH /checklists/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/checklists/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Checklists/Set-ITGlueChecklist.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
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

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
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

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ById' {
                $ResourceUri = "/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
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
