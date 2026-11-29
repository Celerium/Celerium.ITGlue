function New-ITGlueResourceAccess {
<#
    .SYNOPSIS
        Create resource accesses for a particular resource

    .DESCRIPTION
        The New-ITGlueResourceAccess cmdlet invokes the POST method of the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint (Create resource accesses for a particular resource)

        Add user/group resource accesses to the resource specified in the ID parameter. All user/groups accessible by an API key can be used to assign resource accesses. Returns the created object(s) if successful. Multiple user/group resource accesses can be created in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "resource-accesses",
            "attributes": {
              "accessor-type": "User",
              "accessor-id": 1
            }
          }
        }

        To create multiple resource accesses, the JSON object will look something like:

        {
          "data": [
            {
              "type": "resource-accesses",
              "attributes": {
                "accessor-type": "User",
                "accessor-id": 1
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
        The type of the accessor that is given access

        Sets the accessor-type attribute of the request body when -Data is not used

        Allowed values:
        'User', 'Group'

    .PARAMETER AccessorId
        The ID of the user or group that is given access

        Sets the accessor-id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueResourceAccess -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the POST request to the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint without sending it

    .NOTES
        Endpoint : POST /{resource_type}/{resource_id}/relationships/resource_accesses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ResourceAccesses/New-ITGlueResourceAccess.html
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
