# Shared helpers for the Celerium.ITGlue Pester tests
# This file is dot-sourced by each test file & is not a test file itself

function Get-TestRootPath {
    # The tests folder lives directly under the repository root
    return (Split-Path -Path $PSScriptRoot -Parent)
}

function Get-TestModulePath {
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget
    )

    $RootPath = Get-TestRootPath

    switch ($BuildTarget) {
        'built'     { return Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version }
        'notBuilt'  { return Join-Path -Path $RootPath -ChildPath $ModuleName }
    }
}

function Import-TestModule {
    <#
        Imports the module that is being tested

        Environment variables used to auto configure the module are removed during the import so that
        unit tests always start from a clean state, unless -KeepEnvironment is used (live tests)
    #>
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget,

        [switch]$KeepEnvironment
    )

    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }

    $Saved = @{}
    if (-not $KeepEnvironment) {
        foreach ($Name in 'ITGLUE_BASE_URI', 'ITGLUE_API_KEY') {
            $Saved[$Name] = [Environment]::GetEnvironmentVariable($Name)
            [Environment]::SetEnvironmentVariable($Name, $null)
        }
    }

    try     { Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop *> $null }
    finally { foreach ($Name in $Saved.Keys) { [Environment]::SetEnvironmentVariable($Name, $Saved[$Name]) } }
}

function Remove-TestModule {
    param ([string]$ModuleName)

    foreach ($Name in 'ITGlueModuleApiKey', 'ITGlueModuleBaseURI', 'ITGlueModuleUserAgent', 'ITGlueModuleJSONConversionDepth') {
        Remove-Variable -Name $Name -Scope Global -Force -ErrorAction SilentlyContinue
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

function Add-FakeHttpException {
    # Windows PowerShell & PowerShell Core use different exception types, this type works for both
    if (-not ('FakeHttpException' -as [type])) {
        Add-Type -TypeDefinition @'
public class FakeHttpException : System.Exception
{
    public object Response { get; set; }
    public FakeHttpException(string message) : base(message) { }
}
'@
    }
}

function Get-TestEndpointData {
    # Reads the endpoints.csv tracking file used to generate the public functions & documentation
    $CsvPath = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'docs') -ChildPath 'endpoints.csv'
    $Rows    = @(Import-Csv -Path $CsvPath)

    $Implemented = @($Rows | Where-Object { $_.Category -ne 'Internal' -and $_.Function } | ForEach-Object {

        $IsWrite = $_.Notes -like '*Write*'

        # Pester only exposes the keys of hashtables as variables in -ForEach tests
        @{
            functionName    = $_.Function
            endpointUri     = $_.EndpointUri
            httpMethod      = $_.Method
            isWrite         = $IsWrite
            parameterSet    = if ($_.Notes -match 'Parameter set (\w+)') { $Matches[1] } else { '' }
            isBinary        = $_.Notes -like '*Binary response*'
            pathPattern     = '^' + ([regex]::Escape($_.EndpointUri) -replace '\\\{[^}]+\}', '[^/]+') + '$'
            pathParameters  = ([regex]::Matches($_.EndpointUri, '\{[^}]+\}')).Count
        }
    })

    [PSCustomObject]@{
        Implemented     = $Implemented
        NotImplemented  = @($Rows | Where-Object { $_.Category -ne 'Internal' -and -not $_.Function -and $_.Method -ne 'HEAD' })
        Head            = @($Rows | Where-Object { $_.Method -eq 'HEAD' })
        Internal        = @($Rows | Where-Object { $_.Category -eq 'Internal' })
        Rows            = $Rows
    }
}

function Get-TestSpecPath {
    # The newest (highest version) ITGlue-<version>.json file in the docs folder, which is the spec the functions are generated from
    $Files = @(Get-ChildItem -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'docs') -Filter 'ITGlue-*.json' -File -ErrorAction SilentlyContinue | ForEach-Object {
        $Text = $_.BaseName -replace '^ITGlue-v?', ''
        if ($Text -match '^\d+$') { $Text += '.0' }
        $Parsed = $null
        [PSCustomObject]@{ File = $_; Version = if ([System.Version]::TryParse($Text, [ref]$Parsed)) { $Parsed } else { [System.Version]'0.0' } }
    })

    if ($Files.Count -eq 0) { return $null }
    return ($Files | Sort-Object -Property Version, @{ Expression = { $_.File.LastWriteTime } } -Descending | Select-Object -First 1).File.FullName
}

function Test-IsWindowsPlatform {
    return ($PSEdition -eq 'Desktop' -or $IsWindows)
}

function Get-TestParameterValue {
    # Creates a value that is valid for a function parameter
    param (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ParameterMetadata]$Parameter
    )

    $ValidateSet    = $Parameter.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] } | Select-Object -First 1
    $ValidateRange  = $Parameter.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateRangeAttribute] } | Select-Object -First 1
    $Type           = $Parameter.ParameterType
    $ElementType    = if ($Type.IsArray) { $Type.GetElementType() } else { $Type }
    if ([System.Nullable]::GetUnderlyingType($ElementType)) { $ElementType = [System.Nullable]::GetUnderlyingType($ElementType) }

    $Value = if ($ValidateSet)                                      { $ValidateSet.ValidValues[0] }
             elseif ($ElementType -eq [string])                     { 'abc' }
             elseif ($ElementType -eq [int64])                      { if ($ValidateRange) { $ValidateRange.MinRange } else { 5 } }
             elseif ($ElementType -eq [double])                     { 1.5 }
             elseif ($ElementType -eq [bool])                       { $true }
             elseif ($ElementType -eq [datetime])                   { [datetime]::new(2025, 1, 2, 3, 4, 5, [System.DateTimeKind]::Utc) }
             elseif ($ElementType -eq [hashtable])                  { @{ a = 1 } }
             else                                                   { 'abc' }

    if ($Type.IsArray) { return , @($Value) }
    return $Value
}

function Get-TestParameterSet {
    # Creates a hashtable of values for either the mandatory parameters or every parameter that is not a switch
    # of one parameter set of a command
    param (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.CommandInfo]$Command,

        [string]$ParameterSetName,

        [switch]$All
    )

    $Common = [System.Management.Automation.PSCmdlet]::CommonParameters + [System.Management.Automation.PSCmdlet]::OptionalCommonParameters
    $Set    = @{}

    $SetInfo = if ($ParameterSetName -and $Command.ParameterSets.Count -gt 1) { $Command.ParameterSets | Where-Object { $_.Name -eq $ParameterSetName } | Select-Object -First 1 }
               elseif ($Command.DefaultParameterSet) { $Command.ParameterSets | Where-Object { $_.Name -eq $Command.DefaultParameterSet } | Select-Object -First 1 }
               else { $Command.ParameterSets | Select-Object -First 1 }

    foreach ($Parameter in $SetInfo.Parameters) {

        if ($Parameter.Name -in $Common -or $Parameter.ParameterType -eq [switch]) { continue }

        # -Data is included when it is optional because convenience parameters can build the body instead
        if ($All -or $Parameter.IsMandatory -or $Parameter.Name -eq 'Data') { $Set[$Parameter.Name] = Get-TestParameterValue -Parameter $Command.Parameters[$Parameter.Name] }

    }

    return $Set
}
