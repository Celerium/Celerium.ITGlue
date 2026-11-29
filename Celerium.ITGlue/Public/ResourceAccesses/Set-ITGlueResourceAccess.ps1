function Set-ITGlueResourceAccess {
<#
    .SYNOPSIS
        Update resource accesses for a particular resource

    .DESCRIPTION
        The Set-ITGlueResourceAccess cmdlet invokes the PATCH method of the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint (Update resource accesses for a particular resource)

        Edit user/group resource accesses to a resource. The "accessor-type" can be "User" or "Group", depending on who is being granted access to the resource. The "accessor-id" is the id value for the "Group" or "User" being granted access.

        All resource-accesses are replaced by the supplied payload, and any pre-existing resource-accesses not included by the new collection are deleted.

        Returns the updated list of "resource accesses" for the resource and a 200 status code if successful.

        Below is a sample request body with a JSON array to update a resource's access.

        {
          "data": [
              {
                "type": "resource-accesses",
                "attributes": {
                  "accessor-id": 2,
                  "accessor-type": "User"
                }
              },
              {
                "type": "resource-accesses",
                "attributes": {
                  "accessor-id": 1,
                  "accessor-type": "Group"
                }
              },
              {
                "type": "resource-accesses",
                "attributes": {...}
              }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - resource-accesses
        - attributes (object):
          - accessor_id (integer)
          - accessor_type (string)

    .PARAMETER AccessorType
        The type of the accessor whose access is changed

        Sets the accessor-type attribute of the request body when -Data is not used

        Allowed values:
        'User', 'Group'

    .PARAMETER AccessorId
        The ID of the user or group whose access is changed

        Sets the accessor-id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueResourceAccess -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint without sending it

    .NOTES
        Endpoint : PATCH /{resource_type}/{resource_id}/relationships/resource_accesses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ResourceAccesses/Set-ITGlueResourceAccess.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('User', 'Group')]
        [string]$AccessorType,

        [Parameter(Mandatory = $false)]
        [int64]$AccessorId,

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

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/resource_accesses"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data', 'AccessorType', 'AccessorId'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('AccessorType')) { $Attributes['accessor-type'] = $AccessorType }
            if ($PSBoundParameters.ContainsKey('AccessorId')) { $Attributes['accessor-id'] = $AccessorId }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -AccessorType, -AccessorId" }
            $HasData = $true
            $RequestData = @{ type = 'resource-accesses'; attributes = $Attributes }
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
