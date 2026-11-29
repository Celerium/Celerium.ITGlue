function Get-ITGlueAttachment {
<#
    .SYNOPSIS
        List all attachments for a specific resource / Retrieve a specific attachment

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueAttachment cmdlet invokes the GET method of the /{resource_type}/{resource_id}/relationships/attachments endpoint (List all attachments for a specific resource)

        Returns a list of attachments for the specified resource. The attachments are returned in the order they were created, with the most recent attachments appearing first by default.

        Parameter set [ ById ] - The Get-ITGlueAttachment cmdlet invokes the GET method of the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint (Retrieve a specific attachment)

        Returns the details of a specific attachment identified by its ID. The attachment must belong to the specified parent resource.

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Id
        Attachment ID

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345

        Returns the result of the /{resource_type}/{resource_id}/relationships/attachments endpoint

    .EXAMPLE
        Get-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345 -Id 12345

        Returns the result of the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint

    .NOTES
        Endpoint : GET /{resource_type}/{resource_id}/relationships/attachments
        Endpoint : GET /{resource_type}/{resource_id}/relationships/attachments/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Attachments/Get-ITGlueAttachment.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true, Position = 2, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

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
            'ById' {
                $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Id'
            }
            default {
                $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId'
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
