<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Compare-ITGlueSpec.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Compares the local ITGlue OpenAPI spec with the online version

.DESCRIPTION
    The Compare-ITGlueSpec.ps1 script downloads the public (unofficial) OpenAPI spec of the ITGlue REST API
    (https://github.com/Celerium/ITGlue-OpenAPI) and compares it with the local copy that is used to
    generate the public functions (docs\ITGlue-<version>.json)

    The spec is published as JSON on GitHub & is downloaded from raw.githubusercontent.com because a
    github.com/blob url returns an HTML page

    The script reports the endpoints (method & path) that were added, removed, or changed and the
    schemas (components) that were added, removed, or changed. An endpoint is changed when any part
    of its definition is different, such as its parameters, request body, responses, or summary

    Nothing is changed unless -UpdateLocal is used. With -UpdateLocal the online spec is saved as
    docs\ITGlue-<online version>.json & the old local spec is moved (or copied when the name is the same)
    to build\Archive\<date> so nothing is lost. After an update run New-PublicFunctions.ps1 to regenerate
    the functions

    The script works on Windows PowerShell 5.1, PowerShell 7+, Linux, & macOS

    The specs are compared by their content (endpoints & schemas), so a spec that only differs in
    formatting or property order is reported as identical

.PARAMETER LocalPath
    Path to the local OpenAPI spec

    Default value: the newest (highest version) ITGlue-<version>.json file in the docs folder

.PARAMETER Uri
    Url of the online OpenAPI spec

    A github.com/<owner>/<repo>/blob/<path> url is converted to its raw.githubusercontent.com url

    Default value: https://raw.githubusercontent.com/Celerium/ITGlue-OpenAPI/main/ITGlue.json

.PARAMETER ReferencePath
    Compares the local spec with another spec file (JSON) instead of an online spec

.PARAMETER UpdateLocal
    Saves the online spec in the docs folder when the specs are different

    The previous local spec is moved (or copied) to build\Archive\<date> first

.PARAMETER FailOnDifference
    Throws an error when the specs are different so that a CI workflow or scheduled task fails

.EXAMPLE
    .\Compare-ITGlueSpec.ps1

    Compares the local spec with the online spec & returns the differences

.EXAMPLE
    .\Compare-ITGlueSpec.ps1 -ReferencePath .\ITGlue.json -Verbose

    Compares the local spec with a local copy of the spec & shows the progress

.EXAMPLE
    .\Compare-ITGlueSpec.ps1 -UpdateLocal

    Saves the online spec in the docs folder when the specs are different

.EXAMPLE
    .\Compare-ITGlueSpec.ps1 -FailOnDifference

    Throws an error (non zero exit code) when the specs are different

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region     [ Parameters ]

[CmdletBinding(DefaultParameterSetName = 'Online', SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$LocalPath,

        [Parameter(Mandatory = $false, ParameterSetName = 'Online')]
        [ValidateNotNullOrEmpty()]
        [string]$Uri = 'https://raw.githubusercontent.com/Celerium/ITGlue-OpenAPI/main/ITGlue.json',

        [Parameter(Mandatory = $true, ParameterSetName = 'File')]
        [ValidateNotNullOrEmpty()]
        [string]$ReferencePath,

        [Parameter(Mandatory = $false)]
        [switch]$UpdateLocal,

        [Parameter(Mandatory = $false)]
        [switch]$FailOnDifference
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath = Split-Path -Path $PSScriptRoot -Parent

if (-not $LocalPath) {

    # The newest (highest version) ITGlue-<version>.json file in the docs folder is used
    $SpecFiles = @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'docs') -Filter 'ITGlue-*.json' -File -ErrorAction SilentlyContinue | ForEach-Object {
        $Text = $_.BaseName -replace '^ITGlue-v?', ''
        if ($Text -match '^\d+$') { $Text += '.0' }
        $Parsed = $null
        [PSCustomObject]@{ File = $_; Version = if ([System.Version]::TryParse($Text, [ref]$Parsed)) { $Parsed } else { [System.Version]'0.0' } }
    })

    if ($SpecFiles.Count) { $LocalPath = ($SpecFiles | Sort-Object -Property Version, @{ Expression = { $_.File.LastWriteTime } } -Descending | Select-Object -First 1).File.FullName }
    else { throw "No ITGlue-<version>.json spec was found in the docs folder, run Get-ITGlueSpec.ps1" }

}

if (-not (Test-Path -Path $LocalPath -PathType Leaf)) { throw "The local spec was not found at [ $LocalPath ]" }

# A github.com/blob url is an HTML page, the raw file is served by raw.githubusercontent.com
if ($Uri -match '^https://github\.com/(?<Owner>[^/]+)/(?<Repo>[^/]+)/blob/(?<FilePath>.+)$') {
    $Uri = "https://raw.githubusercontent.com/$($Matches['Owner'])/$($Matches['Repo'])/$($Matches['FilePath'])"
}

$HttpMethods = 'get', 'post', 'put', 'patch', 'delete', 'head', 'options'

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function ConvertTo-CanonicalJson {
    # Creates a JSON string where the properties of every object are sorted so that the order of the properties does not matter
    param ($Value)

    if ($null -eq $Value) { return 'null' }
    if ($Value -is [string]) { return (ConvertTo-Json -InputObject $Value -Compress) }
    if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }
    if ($Value -is [System.ValueType]) { return [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, '{0}', $Value) }

    if ($Value -is [System.Management.Automation.PSCustomObject]) {

        $Names = [string[]]@($Value.PSObject.Properties | ForEach-Object { $_.Name })
        [System.Array]::Sort($Names, [System.StringComparer]::Ordinal)

        $Pairs = foreach ($Name in $Names) { (ConvertTo-Json -InputObject $Name -Compress) + ':' + (ConvertTo-CanonicalJson -Value $Value.$Name) }
        return '{' + ($Pairs -join ',') + '}'

    }

    if ($Value -is [System.Collections.IEnumerable]) {
        $Items = foreach ($Item in $Value) { ConvertTo-CanonicalJson -Value $Item }
        return '[' + (@($Items) -join ',') + ']'
    }

    return (ConvertTo-Json -InputObject ([string]$Value) -Compress)
}

function ConvertTo-SpecJsonByte {
    # Returns the spec as UTF-8 JSON bytes with LF line endings
    param ([byte[]]$Bytes, [string]$Source)

    $Text = [System.Text.Encoding]::UTF8.GetString($Bytes).TrimStart([char]0xFEFF) -replace "`r`n", "`n"

    if ($Text.TrimStart() -notmatch '^[\{\[]') {
        throw "The spec from [ $Source ] is not JSON, an HTML page (such as a github.com/blob url) is not supported"
    }

    try { $null = $Text | ConvertFrom-Json -ErrorAction Stop }
    catch { throw "The spec from [ $Source ] is not valid JSON - $($_.Exception.Message)" }


    return [System.Text.UTF8Encoding]::new($false).GetBytes($Text)
}

function Get-StringHash {
    param ([string]$Text)

    $Sha = [System.Security.Cryptography.SHA256]::Create()
    try { return [System.BitConverter]::ToString($Sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Text))) -replace '-', '' }
    finally { $Sha.Dispose() }
}

function Get-SpecIndex {
    # Creates a lookup of every endpoint & schema with the hash of its definition
    param ($Spec)

    $Endpoints = @{}
    $Schemas   = @{}

    foreach ($Path in $Spec.paths.PSObject.Properties) {
        foreach ($Method in $HttpMethods) {

            $Operation = $Path.Value.PSObject.Properties[$Method]
            if (-not $Operation) { continue }

            $Key = "$($Method.ToUpper()) $($Path.Name)"
            $Endpoints[$Key] = [PSCustomObject]@{ Hash = (Get-StringHash -Text (ConvertTo-CanonicalJson -Value $Operation.Value)); Operation = $Operation.Value }

        }
    }

    # A spec without components only has endpoints to compare
    $Components = if ($Spec.PSObject.Properties['components']) { $Spec.components } else { [PSCustomObject]@{} }

    foreach ($Section in 'schemas', 'requestBodies', 'securitySchemes', 'parameters', 'responses') {

        $Items = $Components.PSObject.Properties[$Section]
        if (-not $Items) { continue }

        foreach ($Item in $Items.Value.PSObject.Properties) {
            $Schemas["$Section/$($Item.Name)"] = [PSCustomObject]@{ Hash = (Get-StringHash -Text (ConvertTo-CanonicalJson -Value $Item.Value)) }
        }

    }

    return [PSCustomObject]@{ Endpoints = $Endpoints; Schemas = $Schemas }
}

function Get-ChangedProperty {
    # Lists which parts of an endpoint (parameters, requestBody, responses, etc.) are different
    param ($Local, $Online)

    $Names = @(@($Local.PSObject.Properties.Name) + @($Online.PSObject.Properties.Name) | Select-Object -Unique)

    foreach ($Name in $Names) {
        $LocalJson  = if ($Local.PSObject.Properties[$Name]) { ConvertTo-CanonicalJson -Value $Local.$Name } else { $null }
        $OnlineJson = if ($Online.PSObject.Properties[$Name]) { ConvertTo-CanonicalJson -Value $Online.$Name } else { $null }
        if ($LocalJson -ne $OnlineJson) { $Name }
    }
}

function Compare-Index {
    param ($Local, $Online)

    $Added   = @($Online.Keys | Where-Object { -not $Local.ContainsKey($_) } | Sort-Object)
    $Removed = @($Local.Keys | Where-Object { -not $Online.ContainsKey($_) } | Sort-Object)
    $Changed = @($Local.Keys | Where-Object { $Online.ContainsKey($_) -and $Online[$_].Hash -ne $Local[$_].Hash } | Sort-Object)

    return [PSCustomObject]@{ Added = $Added; Removed = $Removed; Changed = $Changed }
}

#EndRegion  [ Helper Functions ]

#Region     [ Get Specs ]

Write-Verbose " - (1/4) - $(Get-Date -Format MM-dd-HH:mm) - Reading the local spec [ $LocalPath ]"

$LocalBytes = [System.IO.File]::ReadAllBytes($LocalPath)

Write-Verbose " - (2/4) - $(Get-Date -Format MM-dd-HH:mm) - Reading the reference spec"

if ($PSCmdlet.ParameterSetName -eq 'File') {

    if (-not (Test-Path -Path $ReferencePath -PathType Leaf)) { throw "The reference spec was not found at [ $ReferencePath ]" }

    $Source      = $ReferencePath
    $OnlineBytes = [System.IO.File]::ReadAllBytes($ReferencePath)

}
else {

    $Source = $Uri

    # Windows PowerShell does not always negotiate TLS 1.2 by default
    if ($PSEdition -eq 'Desktop') {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    }

    $Request = @{ Uri = $Uri; Method = 'GET'; UseBasicParsing = $true; ErrorAction = 'Stop' }

    try { $Response = Invoke-WebRequest @Request }
    catch { throw "Unable to download the online spec from [ $Uri ] - $($_.Exception.Message)" }

    $OnlineBytes = $Response.RawContentStream.ToArray()

}

$OnlineBytes = ConvertTo-SpecJsonByte -Bytes $OnlineBytes -Source $Source

#EndRegion  [ Get Specs ]

#Region     [ Compare ]

$LocalHash  = [System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($LocalBytes)) -replace '-', ''
$OnlineHash = [System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($OnlineBytes)) -replace '-', ''

$Result = [PSCustomObject]@{
    Identical           = ($LocalHash -eq $OnlineHash)
    LocalPath           = $LocalPath
    Source              = $Source
    LocalVersion        = $null
    OnlineVersion       = $null
    AddedEndpoints      = @()
    RemovedEndpoints    = @()
    ChangedEndpoints    = @()
    AddedSchemas        = @()
    RemovedSchemas      = @()
    ChangedSchemas      = @()
    Updated             = $false
    ArchivePath         = $null
}

# Identical files do not need to be parsed, a spec that only differs in formatting is also reported as identical after parsing
if ($Result.Identical) {
    Write-Verbose " - (3/4) - $(Get-Date -Format MM-dd-HH:mm) - The files are identical, nothing to compare"
}
else {

    Write-Verbose " - (3/4) - $(Get-Date -Format MM-dd-HH:mm) - Comparing the endpoints & schemas"

    $LocalSpec  = [System.Text.Encoding]::UTF8.GetString($LocalBytes).TrimStart([char]0xFEFF) | ConvertFrom-Json
    $OnlineSpec = [System.Text.Encoding]::UTF8.GetString($OnlineBytes).TrimStart([char]0xFEFF) | ConvertFrom-Json

    $Result.LocalVersion    = "$($LocalSpec.info.version)"
    $Result.OnlineVersion   = "$($OnlineSpec.info.version)"

    $LocalIndex     = Get-SpecIndex -Spec $LocalSpec
    $OnlineIndex    = Get-SpecIndex -Spec $OnlineSpec

    $Endpoints  = Compare-Index -Local $LocalIndex.Endpoints -Online $OnlineIndex.Endpoints
    $Schemas    = Compare-Index -Local $LocalIndex.Schemas -Online $OnlineIndex.Schemas

    $Result.AddedEndpoints      = $Endpoints.Added
    $Result.RemovedEndpoints    = $Endpoints.Removed
    $Result.ChangedEndpoints    = @(foreach ($Key in $Endpoints.Changed) {
        [PSCustomObject]@{
            Endpoint    = $Key
            Changes     = @(Get-ChangedProperty -Local $LocalIndex.Endpoints[$Key].Operation -Online $OnlineIndex.Endpoints[$Key].Operation)
        }
    })
    $Result.AddedSchemas        = $Schemas.Added
    $Result.RemovedSchemas      = $Schemas.Removed
    $Result.ChangedSchemas      = $Schemas.Changed

    # The bytes are different but every endpoint & schema is the same, such as a different order or formatting
    $Result.Identical = (-not $Endpoints.Added.Count) -and (-not $Endpoints.Removed.Count) -and (-not $Endpoints.Changed.Count) -and
                        (-not $Schemas.Added.Count) -and (-not $Schemas.Removed.Count) -and (-not $Schemas.Changed.Count)

}

#EndRegion  [ Compare ]

#Region     [ Update Local ]

Write-Verbose " - (4/4) - $(Get-Date -Format MM-dd-HH:mm) - Updating the local spec"

if ($UpdateLocal -and -not $Result.Identical) {

    $ArchiveFolder  = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')
    $ArchiveFile    = Join-Path -Path $ArchiveFolder -ChildPath (Split-Path -Path $LocalPath -Leaf)

    # The file name of the online spec uses its own version, such as ITGlue-1.118.132.20261114.json
    $OnlineVersion  = if ($Result.OnlineVersion) { $Result.OnlineVersion -replace '[^A-Za-z0-9._+-]', '_' } else { $null }
    $TargetPath     = if ($OnlineVersion) { Join-Path -Path (Split-Path -Path $LocalPath -Parent) -ChildPath "ITGlue-$OnlineVersion.json" } else { $LocalPath }

    if ($PSCmdlet.ShouldProcess($TargetPath, "Save the online spec (the old spec is archived to [ $ArchiveFile ])")) {

        New-Item -Path $ArchiveFolder -ItemType Directory -Force > $null

        # Only the newest spec is kept in the docs folder, the old spec is moved to the archive (& stays in the git history)
        if ($TargetPath -ne $LocalPath) { Move-Item -LiteralPath $LocalPath -Destination $ArchiveFile -Force }
        else { Copy-Item -LiteralPath $LocalPath -Destination $ArchiveFile -Force }

        [System.IO.File]::WriteAllBytes($TargetPath, $OnlineBytes)

        $Result.Updated     = $true
        $Result.LocalPath   = $TargetPath
        $Result.ArchivePath = $ArchiveFile

        Write-Verbose "The local spec was replaced. Run New-PublicFunctions.ps1 to regenerate the functions"

    }

}

#EndRegion  [ Update Local ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

$Result

if ($FailOnDifference -and -not $Result.Identical) {
    throw "The local spec [ $LocalPath ] is different from [ $Source ]: $($Result.AddedEndpoints.Count) endpoints added, $($Result.RemovedEndpoints.Count) removed, $($Result.ChangedEndpoints.Count) changed"
}
