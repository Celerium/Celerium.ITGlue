<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-ITGlueSpec.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Downloads the latest online ITGlue OpenAPI spec to the docs folder

.DESCRIPTION
    The Get-ITGlueSpec.ps1 script downloads the public (unofficial) OpenAPI spec of the ITGlue REST API
    (https://github.com/Celerium/ITGlue-OpenAPI) and saves it to the docs folder with the following
    naming convention:

        {product}-{version}.json

    The product is ITGlue & the version is the info.version value of the spec, such as ITGlue-1.118.132.20261114.json

    The spec is published as JSON on GitHub. It is downloaded from raw.githubusercontent.com because a
    github.com/blob url returns an HTML page. The JSON text is saved as is, only CRLF line endings are changed to LF

    The script never overwrites a different file without keeping it. When a file with the same
    name already exists & is different, the existing file is copied to build\Archive\<date> first.
    When the existing file is identical nothing is changed

    The New-PublicFunctions.ps1 & Compare-ITGlueSpec.ps1 scripts use the newest spec (highest
    version) in the docs folder, so after a download run New-PublicFunctions.ps1 to regenerate the
    functions

    PowerShell 7+ is required so that the saved JSON file is identical on Windows, Linux, & macOS

.PARAMETER Uri
    Url of the online OpenAPI spec

    A github.com/<owner>/<repo>/blob/<path> url is converted to its raw.githubusercontent.com url

    Default value: https://raw.githubusercontent.com/Celerium/ITGlue-OpenAPI/main/ITGlue.json

.PARAMETER ReferencePath
    Uses a local spec file (JSON) instead of downloading one, helpful for testing or offline use

.PARAMETER Product
    The product name used in the file name

    Default value: ITGlue

.PARAMETER OutputPath
    The folder to save the spec in

    Default value: the docs folder of the repository

.EXAMPLE
    .\Get-ITGlueSpec.ps1

    Downloads the online spec & saves it as docs\ITGlue-<version>.json

.EXAMPLE
    .\Get-ITGlueSpec.ps1 -ReferencePath .\ITGlue.json -Verbose

    Saves a local copy of the spec & shows the progress

.EXAMPLE
    .\Get-ITGlueSpec.ps1 -WhatIf

    Shows what would be saved without writing any files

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
#Requires -Version 7.0

#Region     [ Parameters ]

[CmdletBinding(DefaultParameterSetName = 'Online', SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Online')]
        [ValidateNotNullOrEmpty()]
        [string]$Uri = 'https://raw.githubusercontent.com/Celerium/ITGlue-OpenAPI/main/ITGlue.json',

        [Parameter(Mandatory = $true, ParameterSetName = 'File')]
        [ValidateNotNullOrEmpty()]
        [string]$ReferencePath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Product = 'ITGlue',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputPath
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath = Split-Path -Path $PSScriptRoot -Parent
if (-not $OutputPath) { $OutputPath = Join-Path -Path $RootPath -ChildPath 'docs' }

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function ConvertTo-SpecJson {
    # Returns the spec as JSON text with LF line endings
    param ([string]$Text, [string]$Source)

    $Text = $Text.TrimStart([char]0xFEFF) -replace "`r`n", "`n"

    if ($Text.TrimStart() -notmatch '^[\{\[]') {
        throw "The spec from [ $Source ] is not JSON, an HTML page (such as a github.com/blob url) is not supported"
    }

    try { $null = $Text | ConvertFrom-Json -ErrorAction Stop }
    catch { throw "The spec from [ $Source ] is not valid JSON - $($_.Exception.Message)" }


    return $Text
}

#EndRegion  [ Helper Functions ]

#Region     [ Download ]

Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Getting the spec"

if ($PSCmdlet.ParameterSetName -eq 'File') {

    if (-not (Test-Path -Path $ReferencePath -PathType Leaf)) { throw "The reference spec was not found at [ $ReferencePath ]" }

    $Source = $ReferencePath
    $Text   = [System.IO.File]::ReadAllText($ReferencePath, [System.Text.Encoding]::UTF8)

}
else {

    # A github.com/blob url is an HTML page, the raw file is served by raw.githubusercontent.com
    if ($Uri -match '^https://github\.com/(?<Owner>[^/]+)/(?<Repo>[^/]+)/blob/(?<FilePath>.+)$') {
        $Uri = "https://raw.githubusercontent.com/$($Matches['Owner'])/$($Matches['Repo'])/$($Matches['FilePath'])"
    }

    $Source = $Uri

    try { $Response = Invoke-WebRequest -Uri $Uri -Method GET -UseBasicParsing -ErrorAction Stop }
    catch { throw "Unable to download the spec from [ $Uri ] - $($_.Exception.Message)" }

    $Text = [System.Text.Encoding]::UTF8.GetString($Response.RawContentStream.ToArray())

}

#EndRegion  [ Download ]

#Region     [ Validate ]

Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Validating the spec"

$Json   = ConvertTo-SpecJson -Text $Text -Source $Source
$Spec   = $Json | ConvertFrom-Json

if (-not $Spec.openapi -and -not $Spec.swagger) { throw "The file from [ $Source ] is not an OpenAPI spec, it does not have an openapi or swagger property" }
if (-not $Spec.paths -or @($Spec.paths.PSObject.Properties).Count -eq 0) { throw "The spec from [ $Source ] does not have any paths" }
if (-not $Spec.info.version) { throw "The spec from [ $Source ] does not have an info.version value" }

# Only characters that are safe in a file name on Windows, Linux, & macOS are kept
$Version    = ("$($Spec.info.version)").Trim() -replace '[^A-Za-z0-9._+-]', '_'
$FileName   = "$Product-$Version.json"
$FilePath   = Join-Path -Path $OutputPath -ChildPath $FileName
$Bytes      = $Utf8NoBom.GetBytes($Json)

#EndRegion  [ Validate ]

#Region     [ Save ]

Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Saving [ $FilePath ]"

$Status      = 'Created'
$ArchiveFile = $null

if (Test-Path -Path $FilePath -PathType Leaf) {

    $Existing = [System.IO.File]::ReadAllBytes($FilePath)

    $Sha        = [System.Security.Cryptography.SHA256]::Create()
    $SameFile   = [System.BitConverter]::ToString($Sha.ComputeHash($Existing)) -eq [System.BitConverter]::ToString($Sha.ComputeHash($Bytes))
    $Sha.Dispose()

    $Status = if ($SameFile) { 'Unchanged' } else { 'Replaced' }

}

if ($Status -eq 'Replaced') {

    # The previous file is kept so that nothing is lost
    $ArchiveFolder  = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')
    $ArchiveFile    = Join-Path -Path $ArchiveFolder -ChildPath $FileName

    if ($PSCmdlet.ShouldProcess($FilePath, "Replace with the new spec (the existing file is copied to [ $ArchiveFile ])")) {
        New-Item -Path $ArchiveFolder -ItemType Directory -Force > $null
        Copy-Item -Path $FilePath -Destination $ArchiveFile -Force
        [System.IO.File]::WriteAllBytes($FilePath, $Bytes)
    }
    else { $ArchiveFile = $null }

}
elseif ($Status -eq 'Created') {

    if ($PSCmdlet.ShouldProcess($FilePath, 'Save the spec')) {
        if (-not (Test-Path -Path $OutputPath -PathType Container)) { New-Item -Path $OutputPath -ItemType Directory -Force > $null }
        [System.IO.File]::WriteAllBytes($FilePath, $Bytes)
    }

}

#EndRegion  [ Save ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

[PSCustomObject]@{
    Status      = $Status
    Path        = $FilePath
    Product     = $Product
    Version     = $Version
    Title       = "$($Spec.info.title)"
    Endpoints   = @($Spec.paths.PSObject.Properties).Count
    Source      = $Source
    ArchivePath = $ArchiveFile
}
