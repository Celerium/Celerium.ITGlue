function Add-ITGlueBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the ITGlue API connection

    .DESCRIPTION
        The Add-ITGlueBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme, host, & path of the URL are kept, a trailing slash is removed

    .PARAMETER BaseURI
        Sets the base URI for the ITGlue API connection

        The URL must use https

        Default value: https://api.itglue.com

    .PARAMETER DataCenter
        Defines the data center to use, which sets a predefined base URI

        Allowed values:
        'US', 'EU', 'AU'

        US = https://api.itglue.com
        EU = https://api.eu.itglue.com
        AU = https://api.au.itglue.com

    .EXAMPLE
        Add-ITGlueBaseURI

        The base URI will use https://api.itglue.com

    .EXAMPLE
        Add-ITGlueBaseURI -DataCenter EU

        The base URI will use https://api.eu.itglue.com

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-ITGlueBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Add-ITGlueBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Set-ITGlueBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://api.itglue.com',

        [Parameter(Mandatory = $true, ParameterSetName = 'DataCenter')]
        [ValidateSet('US', 'EU', 'AU')]
        [string]$DataCenter
    )

    begin {}

    process {

        if ($PSCmdlet.ParameterSetName -eq 'DataCenter') {
            switch ($DataCenter) {
                'US' { $BaseURI = 'https://api.itglue.com' }
                'EU' { $BaseURI = 'https://api.eu.itglue.com' }
                'AU' { $BaseURI = 'https://api.au.itglue.com' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://api.itglue.com"
        }

        # A gateway or proxy can use a path, the query string & a trailing slash are removed
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'ITGlueModuleBaseURI' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
