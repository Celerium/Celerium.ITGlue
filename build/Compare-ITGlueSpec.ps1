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

    The Changes property lists every difference in the whole spec (not just endpoints & schemas) with its
    category (Added, Removed, Modified), area, JSON path, & a short description. The report is also
    available as markdown with -ReportPath (written to a file) & -SummaryPath (appended to a file, such
    as the GitHub Actions job summary in $env:GITHUB_STEP_SUMMARY)

    Nothing is changed unless -UpdateLocal is used. With -UpdateLocal the online spec is saved as
    docs\ITGlue-<online version>.json & the old local spec is moved (or copied when the name is the same)
    to build\Archive\<date> so nothing is lost. After an update run New-PublicFunctions.ps1 to regenerate
    the functions

    The script works on Windows PowerShell 5.1, PowerShell 7+, Linux, & macOS

    The specs are compared by their content, so a spec that only differs in formatting or property order
    is reported as identical. A different order of the objects of an array that are matched by name, $ref,
    or url (such as reordered parameters) is not a difference either, the order of an array of values (such
    as an enum) is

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

    The error is thrown after the result, the report, & the summary are written

.PARAMETER ReportPath
    Saves the full report (every change) as markdown in this file

    An existing file is overwritten, the file is UTF-8 without a BOM

.PARAMETER SummaryPath
    Appends the report as markdown to this file, such as the GitHub Actions job summary ($env:GITHUB_STEP_SUMMARY)

    Only the first -MaxSummaryRows changes of every category are added, a note points to the full
    report when changes are left out

.PARAMETER MaxSummaryRows
    The maximum number of changes per category (Added, Removed, Modified) in the -SummaryPath file

    Default value: 250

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

.EXAMPLE
    (.\Compare-ITGlueSpec.ps1).Changes | Format-Table Category, Area, Description

    Lists every change between the local spec & the online spec

.EXAMPLE
    .\Compare-ITGlueSpec.ps1 -ReportPath .\api-spec-report.md -SummaryPath $env:GITHUB_STEP_SUMMARY

    Saves the full markdown report & adds it to the job summary of a GitHub Actions workflow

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
        [switch]$FailOnDifference,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ReportPath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$SummaryPath,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 100000)]
        [int]$MaxSummaryRows = 250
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

$HttpMethods = 'get', 'post', 'put', 'patch', 'delete', 'head', 'options', 'trace'

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

# PowerShell 7 converts date strings to DateTime which loses their original text, PowerShell 7.5+ can keep them as strings
$JsonParameters = @{}
if ((Get-Command -Name ConvertFrom-Json).Parameters.ContainsKey('DateKind')) { $JsonParameters['DateKind'] = 'String' }

$ComponentLabels = @{ schemas = 'Schema'; parameters = 'Parameter'; responses = 'Response'; requestBodies = 'Request body'; securitySchemes = 'Security scheme'; headers = 'Header'; examples = 'Example'; links = 'Link'; callbacks = 'Callback' }

# The fields that identify an item of an array of objects, the first set that is unique in both arrays is used
$IdentitySchemes = @( @('name', 'in'), @('name'), @('$ref'), @('url') )

# Subtrees with fewer segments than this are skipped when they are the same, deeper subtrees are always compared
$FastPathDepth = 4

# Windows PowerShell 5.1 reads a script without a BOM as ANSI so the symbols of the report are created from their code points
$Symbol = @{
    Added    = [char]::ConvertFromUtf32(0x2795)
    Removed  = [char]::ConvertFromUtf32(0x2796)
    Modified = [char]::ConvertFromUtf32(0x270F) + [char]0xFE0F
    Check    = [char]::ConvertFromUtf32(0x2705)
    Warning  = [char]::ConvertFromUtf32(0x26A0) + [char]0xFE0F
    Ellipsis = [string][char]0x2026
}

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function ConvertTo-CanonicalJson {
    # Creates a JSON string where the properties of every object are sorted so that the order of the properties does not matter
    param ($Value)

    if ($null -eq $Value) { return 'null' }
    if ($Value -is [string]) { return (ConvertTo-Json -InputObject $Value -Compress) }
    if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }
    if ($Value -is [datetime] -or $Value -is [datetimeoffset]) { return (ConvertTo-Json -InputObject (Get-PrimitiveText -Value $Value) -Compress) }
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

function ConvertFrom-SpecText {
    # Parses the spec & checks that it looks like an OpenAPI spec, the description names the spec in the error
    param ([string]$Text, [string]$Description)

    try { $Spec = $Text | ConvertFrom-Json @JsonParameters -ErrorAction Stop }
    catch { throw "The $Description is not valid JSON - $($_.Exception.Message)" }

    if ((Get-JsonKind -Value $Spec) -ne 'object') { throw "The $Description is not an OpenAPI spec, the JSON is not an object" }
    if (-not $Spec.PSObject.Properties['openapi'] -and -not $Spec.PSObject.Properties['swagger']) { throw "The $Description is not an OpenAPI spec, it does not have an openapi or swagger property" }
    if (-not $Spec.PSObject.Properties['paths'] -or (Get-JsonKind -Value $Spec.paths) -ne 'object') { throw "The $Description is not an OpenAPI spec, it does not have a paths object" }

    return $Spec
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
            $Endpoints[$Key] = [PSCustomObject]@{ Hash = (Get-StringHash -Text (ConvertTo-CanonicalJson -Value $Operation.Value)); Operation = $Operation.Value; Value = $Operation.Value }

        }
    }

    # A spec without components only has endpoints to compare
    $Components = if ($Spec.PSObject.Properties['components']) { $Spec.components } else { [PSCustomObject]@{} }

    foreach ($Section in 'schemas', 'requestBodies', 'securitySchemes', 'parameters', 'responses') {

        $Items = $Components.PSObject.Properties[$Section]
        if (-not $Items) { continue }

        foreach ($Item in $Items.Value.PSObject.Properties) {
            $Schemas["$Section/$($Item.Name)"] = [PSCustomObject]@{ Hash = (Get-StringHash -Text (ConvertTo-CanonicalJson -Value $Item.Value)); Value = $Item.Value }
        }

    }

    return [PSCustomObject]@{ Endpoints = $Endpoints; Schemas = $Schemas }
}

function Test-SpecDifference {
    # The hashes are order sensitive, this checks that a part is also different structurally (such as not only reordered parameters)
    param ($Local, $Online)

    $Found = [System.Collections.Generic.List[object]]::new()
    Compare-SpecValue -Local $Local -Upstream $Online -Segments @() -Changes $Found
    return ($Found.Count -gt 0)
}

function Get-ChangedProperty {
    # Lists which parts of an endpoint (parameters, requestBody, responses, etc.) are different
    param ($Local, $Online)

    $Names = @(@($Local.PSObject.Properties.Name) + @($Online.PSObject.Properties.Name) | Select-Object -Unique)

    foreach ($Name in $Names) {
        $LocalJson  = if ($Local.PSObject.Properties[$Name]) { ConvertTo-CanonicalJson -Value $Local.$Name } else { $null }
        $OnlineJson = if ($Online.PSObject.Properties[$Name]) { ConvertTo-CanonicalJson -Value $Online.$Name } else { $null }
        if ($LocalJson -ne $OnlineJson -and ($null -eq $LocalJson -or $null -eq $OnlineJson -or (Test-SpecDifference -Local $Local.$Name -Online $Online.$Name))) { $Name }
    }
}

function Compare-Index {
    param ($Local, $Online)

    $Added   = @($Online.Keys | Where-Object { -not $Local.ContainsKey($_) } | Sort-Object)
    $Removed = @($Local.Keys | Where-Object { -not $Online.ContainsKey($_) } | Sort-Object)
    $Changed = @($Local.Keys | Where-Object { $Online.ContainsKey($_) -and $Online[$_].Hash -ne $Local[$_].Hash -and (Test-SpecDifference -Local $Local[$_].Value -Online $Online[$_].Value) } | Sort-Object)

    return [PSCustomObject]@{ Added = $Added; Removed = $Removed; Changed = $Changed }
}

#EndRegion  [ Helper Functions ]

#Region     [ Diff Functions ]

function Get-JsonKind {
    # Dates are strings in the spec (PowerShell 7 converts them), true & false are one kind so that a changed boolean is not a type change
    param ($Value)

    if ($null -eq $Value) { return 'null' }
    if ($Value -is [string] -or $Value -is [datetime] -or $Value -is [datetimeoffset]) { return 'string' }
    if ($Value -is [bool]) { return 'boolean' }
    if ($Value -is [System.Management.Automation.PSCustomObject]) { return 'object' }
    if ($Value -is [System.Collections.IEnumerable]) { return 'array' }

    return 'number'
}

function Get-PrimitiveText {
    # Text of a primitive that is the same for the same value, such as 1 & 1.0 or a date in a different format
    param ($Value)

    $Culture = [System.Globalization.CultureInfo]::InvariantCulture

    switch (Get-JsonKind -Value $Value) {
        'string' {
            if ($Value -is [datetime]) {
                if ($Value.Kind -eq [System.DateTimeKind]::Unspecified) { return $Value.ToString('o', $Culture) }
                return $Value.ToUniversalTime().ToString('o', $Culture)
            }
            if ($Value -is [datetimeoffset]) { return $Value.UtcDateTime.ToString('o', $Culture) }
            return [string]$Value
        }
        'number' {
            try { return ([decimal]$Value).ToString('0.############################', $Culture) }
            catch { return ([double]$Value).ToString('R', $Culture) }
        }
        'boolean' { return $Value.ToString().ToLowerInvariant() }
        default   { return 'null' }
    }
}

function Get-PrimitiveToken {
    param ($Value)

    return '{0}:{1}' -f (Get-JsonKind -Value $Value), (Get-PrimitiveText -Value $Value)
}

function Get-TextWindow {
    # Max 80 characters of the text from the start position
    param ([string]$Text, [int]$Start = 0)

    $Slice = $Text.Substring($Start)
    if ($Slice.Length -gt 80) { $Slice = $Slice.Substring(0, 80) + $Symbol.Ellipsis }
    if ($Start -gt 0) { $Slice = $Symbol.Ellipsis + $Slice }

    return $Slice
}

function Get-ValueText {
    # Single line text of a primitive without backticks so that it fits in a markdown code span
    param ($Value)

    return ((Get-PrimitiveText -Value $Value) -replace '\s*[\r\n]+\s*', ' ') -replace '`', "'"
}

function Format-ValueChange {
    # Long values are shown from just before the first difference, a long value that only differs at the end would look the same
    param ($Local, $Upstream)

    $Old = Get-ValueText -Value $Local
    $New = Get-ValueText -Value $Upstream

    $Start = 0
    if ($Old.Length -gt 80 -or $New.Length -gt 80) {
        $Limit = [Math]::Min($Old.Length, $New.Length)
        while ($Start -lt $Limit -and $Old[$Start] -ceq $New[$Start]) { $Start++ }
        $Start = [Math]::Max(0, $Start - 20)
    }

    return [PSCustomObject]@{
        Old = Get-TextWindow -Text $Old -Start ([Math]::Min($Start, $Old.Length))
        New = Get-TextWindow -Text $New -Start ([Math]::Min($Start, $New.Length))
    }
}

function Format-Count {
    param ([int]$Count, [string]$Noun)

    if ($Count -eq 1) { return "1 $Noun" }
    return "$Count ${Noun}s"
}

function Get-ValuePreview {
    # Short description of an added or removed value
    param ($Value)

    switch (Get-JsonKind -Value $Value) {
        'object' {
            $Type = $Value.PSObject.Properties['type']
            if ($Type -and $Type.Value -is [string]) { return 'type: {0}' -f (Get-TextWindow -Text (Get-ValueText -Value $Type.Value)) }
            return Format-Count -Count @($Value.PSObject.Properties).Count -Noun 'key'
        }
        'array'   { return Format-Count -Count @($Value).Count -Noun 'item' }
        default   { return 'value: `{0}`' -f (Get-TextWindow -Text (Get-ValueText -Value $Value)) }
    }
}

function Get-SortedKey {
    # The sorted (ordinal) union of two lists of names
    param ([string[]]$First, [string[]]$Second)

    $Set = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($Name in @($First) + @($Second)) { $null = $Set.Add($Name) }

    $Keys = [string[]]::new($Set.Count)
    $Set.CopyTo($Keys)
    [System.Array]::Sort($Keys, [System.StringComparer]::Ordinal)

    return , $Keys
}

function Get-ObjectMap {
    # The exact (case sensitive) name of every property, the last duplicate wins
    param ($Value)

    $Map = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
    foreach ($Property in $Value.PSObject.Properties) { $Map[$Property.Name] = $Property.Value }

    return , $Map
}

function ConvertTo-JsonPathLiteral {
    param ([string]$Text)

    return ($Text -replace '\\', '\\') -replace "'", "\'"
}

function ConvertTo-JsonPathKey {
    param ([string]$Key)

    if ($Key -cmatch '^[A-Za-z_$][A-Za-z0-9_$-]*$') { return ".$Key" }
    return "['{0}']" -f (ConvertTo-JsonPathLiteral -Text $Key)
}

function Get-JsonPathSegment {
    # A segment is a key, an index, or a match on the identity of an array item
    param (
        [ValidateSet('key', 'index', 'match')]
        [string]$Type,
        [string]$Name,
        [string]$Text,
        [string]$Label
    )

    switch ($Type) {
        'key'   { $Text = ConvertTo-JsonPathKey -Key $Name; $Label = '`{0}`' -f ($Name -replace '`', "'") }
        'index' { $Text = "[$Name]"; $Label = "Item [$Name]" }
    }

    return [PSCustomObject]@{ Type = $Type; Name = $Name; Text = $Text; Label = $Label }
}

function Get-JsonPath {
    param ([object[]]$Segments)

    return '$' + (($Segments | ForEach-Object { $_.Text }) -join '')
}

function Get-ChangeArea {
    # The part of the spec that is changed, used to group the changes
    param ([object[]]$Segments)

    if ($Segments.Count -eq 0) { return 'Document' }

    $Top = $Segments[0].Name

    if ($Top -ceq 'paths' -and $Segments.Count -ge 2) {
        if ($Segments.Count -ge 3 -and $Segments[2].Type -eq 'key' -and $HttpMethods -ccontains $Segments[2].Name) { return 'Endpoint {0} {1}' -f $Segments[2].Name.ToUpper(), $Segments[1].Name }
        return 'Path {0}' -f $Segments[1].Name
    }

    if ($Top -ceq 'components' -and $Segments.Count -ge 3) {
        $Section = if ($ComponentLabels.ContainsKey($Segments[1].Name)) { $ComponentLabels[$Segments[1].Name] } else { $Segments[1].Name }
        return '{0} `{1}`' -f $Section, ($Segments[2].Name -replace '`', "'")
    }

    return $Top
}

function Get-ChangeSubject {
    # The thing that is changed, used to describe the change
    param ([object[]]$Segments)

    $Count = $Segments.Count
    if ($Count -eq 0) { return [PSCustomObject]@{ Text = 'Document'; Kind = 'Other' } }

    $Last   = $Segments[$Count - 1]
    $Parent = if ($Count -ge 2) { $Segments[$Count - 2] } else { $null }

    if ($Segments[0].Name -ceq 'paths') {
        if ($Count -eq 2) { return [PSCustomObject]@{ Text = ('Path `{0}`' -f $Last.Name); Kind = 'Path' } }
        if ($Count -eq 3 -and $HttpMethods -ccontains $Last.Name) { return [PSCustomObject]@{ Text = ('Endpoint `{0} {1}`' -f $Last.Name.ToUpper(), $Segments[1].Name); Kind = 'Endpoint' } }
    }

    if ($Segments[0].Name -ceq 'components' -and $Count -eq 3) {
        $Section = if ($ComponentLabels.ContainsKey($Segments[1].Name)) { $ComponentLabels[$Segments[1].Name] } else { $Segments[1].Name }
        return [PSCustomObject]@{ Text = ('{0} `{1}`' -f $Section, ($Last.Name -replace '`', "'")); Kind = 'Component' }
    }

    $Text = $Last.Label
    if ($Last.Type -eq 'key' -and $Parent -and $Parent.Type -eq 'key') {
        if ($Parent.Name -ceq 'properties') { $Text = 'Property {0}' -f $Last.Label }
        elseif ($Parent.Name -ceq 'responses') { $Text = 'Response {0}' -f $Last.Label }
    }

    return [PSCustomObject]@{ Text = $Text; Kind = 'Other' }
}

function Add-Change {
    param (
        $Changes,
        [ValidateSet('Added', 'Removed', 'Modified')]
        [string]$Category,
        [object[]]$Segments,
        [string]$Description
    )

    $Changes.Add([PSCustomObject]@{
        Category    = $Category
        Area        = Get-ChangeArea -Segments $Segments
        Path        = Get-JsonPath -Segments $Segments
        Description = $Description
    })
}

function Add-ValueChange {
    # An added or removed value, the description includes a preview of the value
    param (
        $Changes,
        [ValidateSet('Added', 'Removed')]
        [string]$Category,
        [object[]]$Segments,
        $Value
    )

    $Subject     = Get-ChangeSubject -Segments $Segments
    $Description = '{0} {1}' -f $Subject.Text, $Category.ToLowerInvariant()

    if ($Subject.Kind -notin 'Endpoint', 'Path') { $Description += ' ({0})' -f (Get-ValuePreview -Value $Value) }

    Add-Change -Changes $Changes -Category $Category -Segments $Segments -Description $Description
}

function Get-IdentityMap {
    # Maps the identity of every item to the item, $null when an item has no identity or the identity is not unique
    param (
        [object[]]$Items,
        [string[]]$Fields,
        [string]$ArrayKey
    )

    $Map   = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
    $Order = [System.Collections.Generic.List[string]]::new()

    foreach ($Item in $Items) {

        $Properties = Get-ObjectMap -Value $Item
        $Values     = [System.Collections.Generic.List[string]]::new()

        foreach ($Field in $Fields) {
            if (-not $Properties.ContainsKey($Field) -or $Properties[$Field] -isnot [string]) { return $null }
            $Values.Add($Properties[$Field])
        }

        $Key = $Values -join [char]0
        if ($Map.ContainsKey($Key)) { return $null }

        $Conditions = for ($Index = 0; $Index -lt $Fields.Count; $Index++) { '@{0}==''{1}''' -f (ConvertTo-JsonPathKey -Key $Fields[$Index]), (ConvertTo-JsonPathLiteral -Text $Values[$Index]) }

        # Backticks in a value would break the markdown code span
        $Names = @($Values | ForEach-Object { $_ -replace '`', "'" })

        $Label = switch ($Fields -join '+') {
            'name+in' { if ($ArrayKey -ceq 'parameters') { 'Parameter `{0}` (in {1})' -f $Names[0], $Names[1] } else { 'Item `{0}` (in {1})' -f $Names[0], $Names[1] } }
            'name'    { if ($ArrayKey -ceq 'tags') { 'Tag `{0}`' -f $Names[0] } else { 'Item `{0}`' -f $Names[0] } }
            '$ref'    { 'Reference `{0}`' -f $Names[0] }
            'url'     { if ($ArrayKey -ceq 'servers') { 'Server `{0}`' -f $Names[0] } else { 'Item `{0}`' -f $Names[0] } }
        }

        $Map[$Key] = [PSCustomObject]@{
            Item    = $Item
            Segment = Get-JsonPathSegment -Type match -Name $Values[0] -Text ('[?({0})]' -f ($Conditions -join ' && ')) -Label $Label
        }
        $Order.Add($Key)

    }

    return [PSCustomObject]@{ Map = $Map; Order = ($Order -join [char]1) }
}

function Get-TokenIndex {
    # Maps the token of every primitive to the number of times it is used & the first value with that token
    param ([object[]]$Items)

    $Index = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
    $Order = [System.Collections.Generic.List[string]]::new()

    foreach ($Item in $Items) {
        $Token = Get-PrimitiveToken -Value $Item
        $Order.Add($Token)
        if ($Index.ContainsKey($Token)) { $Index[$Token].Count++ }
        else { $Index[$Token] = [PSCustomObject]@{ Count = 1; Item = $Item } }
    }

    return [PSCustomObject]@{ Index = $Index; Order = ($Order -join [char]1) }
}

function Get-ValueSegment {
    param ($Value)

    $Text = Get-PrimitiveText -Value $Value
    $Literal = switch (Get-JsonKind -Value $Value) {
        'string' { "'{0}'" -f (ConvertTo-JsonPathLiteral -Text $Text) }
        default  { $Text }
    }

    return Get-JsonPathSegment -Type match -Name $Text -Text "[?(@==$Literal)]" -Label ('Value `{0}`' -f (Get-TextWindow -Text (Get-ValueText -Value $Value)))
}

function Compare-SpecPrimitiveArray {
    # Primitives are compared as a set, a different order is one change
    param (
        [object[]]$LocalItems,
        [object[]]$UpstreamItems,
        [object[]]$Segments,
        $Changes
    )

    $Local         = Get-TokenIndex -Items $LocalItems
    $Upstream      = Get-TokenIndex -Items $UpstreamItems
    $ArraySubject  = (Get-ChangeSubject -Segments $Segments).Text
    $Different     = $false

    foreach ($Token in (Get-SortedKey -First @($Local.Index.Keys) -Second @($Upstream.Index.Keys))) {

        $LocalCount    = if ($Local.Index.ContainsKey($Token)) { $Local.Index[$Token].Count } else { 0 }
        $UpstreamCount = if ($Upstream.Index.ContainsKey($Token)) { $Upstream.Index[$Token].Count } else { 0 }
        if ($LocalCount -eq $UpstreamCount) { continue }

        $Different = $true
        if ($UpstreamCount -gt $LocalCount) { $Category = 'Added'; $Value = $Upstream.Index[$Token].Item; $Direction = 'to' }
        else { $Category = 'Removed'; $Value = $Local.Index[$Token].Item; $Direction = 'from' }

        $Segment = Get-ValueSegment -Value $Value
        Add-Change -Changes $Changes -Category $Category -Segments ($Segments + $Segment) -Description ('{0} {1} {2} {3}' -f $Segment.Label, $Category.ToLowerInvariant(), $Direction, $ArraySubject)

    }

    if (-not $Different -and $Local.Order -cne $Upstream.Order) {
        Add-Change -Changes $Changes -Category Modified -Segments $Segments -Description ('Item order of {0} changed' -f $ArraySubject)
    }
}

function Compare-SpecIdentifiedArray {
    # Objects with the same identity are compared, a different order (such as reordered parameters) is not a change
    param (
        $Local,
        $Upstream,
        [object[]]$Segments,
        $Changes
    )

    foreach ($Key in (Get-SortedKey -First @($Local.Map.Keys) -Second @($Upstream.Map.Keys))) {

        if (-not $Local.Map.ContainsKey($Key)) {
            Add-ValueChange -Changes $Changes -Category Added -Segments ($Segments + $Upstream.Map[$Key].Segment) -Value $Upstream.Map[$Key].Item
        }
        elseif (-not $Upstream.Map.ContainsKey($Key)) {
            Add-ValueChange -Changes $Changes -Category Removed -Segments ($Segments + $Local.Map[$Key].Segment) -Value $Local.Map[$Key].Item
        }
        else {
            Compare-SpecValue -Local $Local.Map[$Key].Item -Upstream $Upstream.Map[$Key].Item -Segments ($Segments + $Local.Map[$Key].Segment) -Changes $Changes
        }

    }
}

function Compare-SpecIndexedArray {
    param (
        [object[]]$LocalItems,
        [object[]]$UpstreamItems,
        [object[]]$Segments,
        $Changes
    )

    $Length = [Math]::Max($LocalItems.Count, $UpstreamItems.Count)

    for ($Index = 0; $Index -lt $Length; $Index++) {

        $ItemSegments = $Segments + (Get-JsonPathSegment -Type index -Name $Index)

        if ($Index -ge $LocalItems.Count) { Add-ValueChange -Changes $Changes -Category Added -Segments $ItemSegments -Value $UpstreamItems[$Index] }
        elseif ($Index -ge $UpstreamItems.Count) { Add-ValueChange -Changes $Changes -Category Removed -Segments $ItemSegments -Value $LocalItems[$Index] }
        else { Compare-SpecValue -Local $LocalItems[$Index] -Upstream $UpstreamItems[$Index] -Segments $ItemSegments -Changes $Changes }

    }
}

function Compare-SpecArray {
    param (
        $Local,
        $Upstream,
        [object[]]$Segments,
        $Changes
    )

    $LocalItems    = @($Local)
    $UpstreamItems = @($Upstream)

    $Kinds = @{}
    foreach ($Item in $LocalItems + $UpstreamItems) { $Kinds[(Get-JsonKind -Value $Item)] = $true }

    if (-not $Kinds.ContainsKey('object') -and -not $Kinds.ContainsKey('array')) {
        Compare-SpecPrimitiveArray -LocalItems $LocalItems -UpstreamItems $UpstreamItems -Segments $Segments -Changes $Changes
        return
    }

    if ($Kinds.Count -eq 1 -and $Kinds.ContainsKey('object')) {

        $ArrayKey = if ($Segments.Count -and $Segments[-1].Type -eq 'key') { $Segments[-1].Name } else { '' }

        foreach ($Fields in $IdentitySchemes) {
            $LocalMap    = Get-IdentityMap -Items $LocalItems -Fields $Fields -ArrayKey $ArrayKey
            $UpstreamMap = Get-IdentityMap -Items $UpstreamItems -Fields $Fields -ArrayKey $ArrayKey
            if ($null -eq $LocalMap -or $null -eq $UpstreamMap) { continue }

            Compare-SpecIdentifiedArray -Local $LocalMap -Upstream $UpstreamMap -Segments $Segments -Changes $Changes
            return
        }

    }

    Compare-SpecIndexedArray -LocalItems $LocalItems -UpstreamItems $UpstreamItems -Segments $Segments -Changes $Changes
}

function Compare-SpecObject {
    param (
        $Local,
        $Upstream,
        [object[]]$Segments,
        $Changes
    )

    $LocalMap    = Get-ObjectMap -Value $Local
    $UpstreamMap = Get-ObjectMap -Value $Upstream

    foreach ($Key in (Get-SortedKey -First @($LocalMap.Keys) -Second @($UpstreamMap.Keys))) {

        $KeySegments = $Segments + (Get-JsonPathSegment -Type key -Name $Key)

        if (-not $LocalMap.ContainsKey($Key)) { Add-ValueChange -Changes $Changes -Category Added -Segments $KeySegments -Value $UpstreamMap[$Key] }
        elseif (-not $UpstreamMap.ContainsKey($Key)) { Add-ValueChange -Changes $Changes -Category Removed -Segments $KeySegments -Value $LocalMap[$Key] }
        else { Compare-SpecValue -Local $LocalMap[$Key] -Upstream $UpstreamMap[$Key] -Segments $KeySegments -Changes $Changes }

    }
}

function Compare-SpecValue {
    # Structural compare, the order of properties & whitespace are not a difference
    param (
        $Local,
        $Upstream,
        [object[]]$Segments,
        $Changes
    )

    $LocalKind    = Get-JsonKind -Value $Local
    $UpstreamKind = Get-JsonKind -Value $Upstream

    if ($LocalKind -ne $UpstreamKind) {
        $Subject = Get-ChangeSubject -Segments $Segments
        Add-Change -Changes $Changes -Category Modified -Segments $Segments -Description ('{0} value type changed from `{1}` to `{2}`' -f $Subject.Text, $LocalKind, $UpstreamKind)
        return
    }

    if ($LocalKind -eq 'object' -or $LocalKind -eq 'array') {

        # Canonical JSON is slow for the whole spec, so it is only used for the upper levels to skip the parts that are the same
        if ($Segments.Count -lt $FastPathDepth -and (ConvertTo-CanonicalJson -Value $Local) -ceq (ConvertTo-CanonicalJson -Value $Upstream)) { return }

        if ($LocalKind -eq 'object') { Compare-SpecObject -Local $Local -Upstream $Upstream -Segments $Segments -Changes $Changes }
        else { Compare-SpecArray -Local $Local -Upstream $Upstream -Segments $Segments -Changes $Changes }
        return

    }

    if ((Get-PrimitiveToken -Value $Local) -cne (Get-PrimitiveToken -Value $Upstream)) {
        $Subject = Get-ChangeSubject -Segments $Segments
        $Text    = Format-ValueChange -Local $Local -Upstream $Upstream
        Add-Change -Changes $Changes -Category Modified -Segments $Segments -Description ('{0} changed from `{1}` to `{2}`' -f $Subject.Text, $Text.Old, $Text.New)
    }
}

#EndRegion  [ Diff Functions ]

#Region     [ Report Functions ]

function ConvertTo-MarkdownCell {
    param ([string]$Text)

    return ($Text -replace '\s*[\r\n]+\s*', ' ') -replace '\|', '\|'
}

function Add-ChangeSection {
    param (
        $Lines,
        [string]$Heading,
        [object[]]$Items,
        [int]$MaxRows
    )

    if (-not $Items.Count) { return }

    $Lines.Add("### $Heading ($($Items.Count))")
    $Lines.Add('')
    $Lines.Add('| Area | JSON path | Change |')
    $Lines.Add('| --- | --- | --- |')

    $Shown = @(if ($MaxRows -gt 0) { $Items | Select-Object -First $MaxRows } else { $Items })
    foreach ($Item in $Shown) {
        $Lines.Add(('| {0} | `{1}` | {2} |' -f (ConvertTo-MarkdownCell -Text $Item.Area), (ConvertTo-MarkdownCell -Text ($Item.Path -replace '`', "'")), (ConvertTo-MarkdownCell -Text $Item.Description)))
    }

    $Lines.Add('')
    if ($Shown.Count -lt $Items.Count) {
        $Lines.Add("> Showing the first $($Shown.Count) of $($Items.Count) changes, the full list is in the ``api-spec-report`` artifact")
        $Lines.Add('')
    }
}

function Get-ReportMarkdown {
    # MaxRows 0 is every change
    param (
        [object[]]$Changes,
        [string]$LocalName,
        [string]$LocalVersion,
        [string]$Source,
        [string]$SourceVersion,
        [int]$MaxRows
    )

    $Added    = @($Changes | Where-Object { $_.Category -eq 'Added' })
    $Removed  = @($Changes | Where-Object { $_.Category -eq 'Removed' })
    $Modified = @($Changes | Where-Object { $_.Category -eq 'Modified' })

    # A file is shown by its name, a url as a link
    $SourceText = if ($Source -match '^https?://') { '[{0}]({0})' -f $Source } else { '`{0}`' -f (Split-Path -Path $Source -Leaf) }

    $Lines = [System.Collections.Generic.List[string]]::new()
    $Lines.Add('## ITGlue API spec comparison')
    $Lines.Add('')
    $Lines.Add('| | |')
    $Lines.Add('| --- | --- |')
    $Lines.Add(('| Local spec | `{0}` (version `{1}`) |' -f $LocalName, $LocalVersion))
    $Lines.Add(('| Online spec | {0} (version `{1}`) |' -f $SourceText, $SourceVersion))
    $Lines.Add("| $($Symbol.Added) Added | $($Added.Count) |")
    $Lines.Add("| $($Symbol.Removed) Removed | $($Removed.Count) |")
    $Lines.Add("| $($Symbol.Modified) Modified | $($Modified.Count) |")
    $Lines.Add('')

    if (-not $Changes.Count) {
        $Lines.Add("$($Symbol.Check) The specs are identical (structurally) - the local spec is up to date.")
        $Lines.Add('')
    }
    else {

        $Lines.Add("$($Symbol.Warning) The online spec has changed")
        $Lines.Add('')
        $Lines.Add('To update the module run `./build/Get-ITGlueSpec.ps1` (or `./build/Compare-ITGlueSpec.ps1 -UpdateLocal`), then `./build/New-PublicFunctions.ps1`, review & commit the changes')
        $Lines.Add('')

        Add-ChangeSection -Lines $Lines -Heading "$($Symbol.Added) Added" -Items $Added -MaxRows $MaxRows
        Add-ChangeSection -Lines $Lines -Heading "$($Symbol.Removed) Removed" -Items $Removed -MaxRows $MaxRows
        Add-ChangeSection -Lines $Lines -Heading "$($Symbol.Modified) Modified" -Items $Modified -MaxRows $MaxRows

    }

    return ($Lines -join "`n") + "`n"
}

function Resolve-OutputPath {
    # The path is relative to the current location of the session, not the process
    param ([string]$Path)

    return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
}

#EndRegion  [ Report Functions ]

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

$LocalSpec  = ConvertFrom-SpecText -Text ([System.Text.Encoding]::UTF8.GetString($LocalBytes).TrimStart([char]0xFEFF)) -Description "local spec [ $LocalPath ]"
$OnlineSpec = ConvertFrom-SpecText -Text ([System.Text.Encoding]::UTF8.GetString($OnlineBytes).TrimStart([char]0xFEFF)) -Description "$(if ($PSCmdlet.ParameterSetName -eq 'File') { 'reference' } else { 'online' }) spec [ $Source ]"

$Result = [PSCustomObject]@{
    Identical           = ($LocalHash -eq $OnlineHash)
    LocalPath           = $LocalPath
    Source              = $Source
    LocalVersion        = "$($LocalSpec.info.version)"
    OnlineVersion       = "$($OnlineSpec.info.version)"
    Changes             = @()
    AddedEndpoints      = @()
    RemovedEndpoints    = @()
    ChangedEndpoints    = @()
    AddedSchemas        = @()
    RemovedSchemas      = @()
    ChangedSchemas      = @()
    Updated             = $false
    ArchivePath         = $null
}

# Identical files do not need to be compared, a spec that only differs in formatting is also reported as identical after comparing
if ($Result.Identical) {
    Write-Verbose " - (3/4) - $(Get-Date -Format MM-dd-HH:mm) - The files are identical, nothing to compare"
}
else {

    Write-Verbose " - (3/4) - $(Get-Date -Format MM-dd-HH:mm) - Comparing the specs"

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

    $Changes = [System.Collections.Generic.List[object]]::new()
    Compare-SpecValue -Local $LocalSpec -Upstream $OnlineSpec -Segments @() -Changes $Changes

    $CategoryOrder  = @{ Added = 0; Removed = 1; Modified = 2 }
    $Result.Changes = @($Changes | Sort-Object -Property @{ Expression = { $CategoryOrder[$_.Category] } }, Area, Path)

    # The bytes are different but nothing in the specs is, such as a different order or formatting
    $Result.Identical = ($Result.Changes.Count -eq 0)

}

#EndRegion  [ Compare ]

#Region     [ Report ]

if ($ReportPath -or $SummaryPath) {

    $LocalFullPath = (Resolve-OutputPath -Path $LocalPath)
    $LocalName     = if ($LocalFullPath.StartsWith($RootPath, [System.StringComparison]::OrdinalIgnoreCase)) { $LocalFullPath.Substring($RootPath.Length).TrimStart('\', '/') -replace '\\', '/' } else { $LocalFullPath }
    $ReportArgs    = @{ Changes = $Result.Changes; LocalName = $LocalName; LocalVersion = $(if ($Result.LocalVersion) { $Result.LocalVersion } else { 'unknown' }); Source = $Source; SourceVersion = $(if ($Result.OnlineVersion) { $Result.OnlineVersion } else { 'unknown' }) }

    if ($ReportPath) {

        $FullReportPath = Resolve-OutputPath -Path $ReportPath

        if ($PSCmdlet.ShouldProcess($FullReportPath, 'Save the markdown report')) {
            $ReportFolder = Split-Path -Path $FullReportPath -Parent
            if ($ReportFolder -and -not (Test-Path -Path $ReportFolder -PathType Container)) { New-Item -Path $ReportFolder -ItemType Directory -Force > $null }
            [System.IO.File]::WriteAllText($FullReportPath, (Get-ReportMarkdown @ReportArgs -MaxRows 0), $Utf8NoBom)
        }

    }

    if ($SummaryPath) {

        $FullSummaryPath = Resolve-OutputPath -Path $SummaryPath

        if ($PSCmdlet.ShouldProcess($FullSummaryPath, 'Append the markdown report')) {
            [System.IO.File]::AppendAllText($FullSummaryPath, (Get-ReportMarkdown @ReportArgs -MaxRows $MaxSummaryRows), $Utf8NoBom)
        }

    }

}

#EndRegion  [ Report ]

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
    $Counts = foreach ($Category in 'Added', 'Removed', 'Modified') { '{0} {1}' -f @($Result.Changes | Where-Object { $_.Category -eq $Category }).Count, $Category.ToLowerInvariant() }
    throw "The local spec [ $LocalPath ] is different from [ $Source ]: $($Counts -join ', ') ($($Result.AddedEndpoints.Count) endpoints added, $($Result.RemovedEndpoints.Count) removed, $($Result.ChangedEndpoints.Count) changed)"
}
