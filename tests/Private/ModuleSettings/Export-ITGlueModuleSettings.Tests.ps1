<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Export-ITGlueModuleSettings.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Export, Import, Get, & Remove ITGlueModuleSettings functions

.DESCRIPTION
    Pester tests for the module settings functions

    The SecureString encryption cmdlets are mocked so that the tests behave the same on
    Windows, Linux, & macOS. A real DPAPI round trip is only tested on Windows

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.ITGlue',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $ExportPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.ITGlue_Test_$([guid]::NewGuid().ToString('N'))"
}

AfterAll {
    if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform = ($PSEdition -eq 'Desktop' -or $IsWindows)
}

Describe "Testing the module settings functions with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeEach {
        Remove-ITGlueAPIKey -WarningAction SilentlyContinue
        Remove-ITGlueBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }

        Mock ConvertFrom-SecureString -ModuleName $ModuleName { 'ENCRYPTEDVALUE' }
        Mock ConvertTo-SecureString -ModuleName $ModuleName { Microsoft.PowerShell.Security\ConvertTo-SecureString @PesterBoundParameters }
        Mock ConvertTo-SecureString -ModuleName $ModuleName -ParameterFilter { -not $AsPlainText } {
            Microsoft.PowerShell.Security\ConvertTo-SecureString -String 'restored-token' -AsPlainText -Force
        }
    }

    Context "[ Export-ITGlueModuleSettings ] testing function" {

        It "Throws when the required settings are not set" {
            { Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningAction SilentlyContinue } | Should -Throw '*not set*'
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Should export successfully" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey '12345'
            Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'config.psd1' | Should -Exist
        }

        It "Configuration directory should be hidden on Windows" -Skip:(-not $IsWindowsPlatform) {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey '12345'
            Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningAction SilentlyContinue
            (Get-Item -Path $ExportPath -Force).Attributes | Should -BeLike '*Hidden*'
        }

        It "Configuration file should contain required values & no plain text API key" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey 'plain-text-token'
            Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningAction SilentlyContinue

            $ConfigFile = Import-PowerShellDataFile -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1')
            $ConfigFile.ITGlueModuleBaseURI                | Should -Be 'https://api.example.org'
            $ConfigFile.ITGlueModuleApiKey                 | Should -Be 'ENCRYPTEDVALUE'
            $ConfigFile.ITGlueModuleJSONConversionDepth    | Should -Not -BeNullOrEmpty

            Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'plain-text-token'
        }

        It "Uses a custom configuration file name" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey '12345'
            Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -ITGlueConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'MyConfig.psd1' | Should -Exist
        }

    }

    Context "[ Get-ITGlueModuleSettings ] testing function" {

        It "Returns nothing when there is no configuration file" {
            Get-ITGlueModuleSettings -ITGlueConfigPath $ExportPath | Should -BeNullOrEmpty
        }

        It "Returns the stored configuration" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey '12345'
            Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningAction SilentlyContinue

            (Get-ITGlueModuleSettings -ITGlueConfigPath $ExportPath).ITGlueModuleBaseURI | Should -Be 'https://api.example.org'
        }

    }

    Context "[ Import-ITGlueModuleSettings ] testing function" {

        It "Sets the user agent & JSON depth when there is no configuration file" {
            Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath
            $ITGlueModuleUserAgent | Should -Match '^Celerium.ITGlue/'
            $ITGlueModuleJSONConversionDepth | Should -Be 100
        }

        It "Imports the stored configuration" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey '12345'
            Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningAction SilentlyContinue

            Remove-ITGlueAPIKey
            Remove-ITGlueBaseURI
            Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath

            Get-ITGlueBaseURI | Should -Be 'https://api.example.org'
            (Get-ITGlueAPIKey -AsPlainText) | Should -Be 'restored-token'
        }

        It "Warns instead of failing when the configuration file is corrupt" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value 'this is not a data file'
            Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningVariable importWarning -WarningAction SilentlyContinue
            $ImportWarning | Should -Not -BeNullOrEmpty
        }

        It "Uses the environment variables" {
            $SavedBase   = $env:ITGLUE_BASE_URI
            $SavedKey    = $env:ITGLUE_API_KEY
            try {
                $env:ITGLUE_BASE_URI    = 'https://env.example.org/'
                $env:ITGLUE_API_KEY     = 'env-key'
                Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath

                Get-ITGlueBaseURI | Should -Be 'https://env.example.org'
                (Get-ITGlueAPIKey -AsPlainText) | Should -Be 'env-key'
            }
            finally {
                $env:ITGLUE_BASE_URI    = $SavedBase
                $env:ITGLUE_API_KEY     = $SavedKey
            }
        }

        It "Uses the default base uri when no base uri is defined" {
            $SavedBase = $env:ITGLUE_BASE_URI
            try {
                $env:ITGLUE_BASE_URI = $null
                Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath
                Get-ITGlueBaseURI | Should -Be 'https://api.itglue.com'
            }
            finally { $env:ITGLUE_BASE_URI = $SavedBase }
        }

        It "Imports a configuration file of the 1.x module versions" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            $OldConfig = "@{`n    ITGlueModuleBaseURI = 'https://api.eu.itglue.com/'`n    ITGlueModuleApiKey = 'ENCRYPTEDVALUE'`n    ITGlueModuleJSONConversionDepth = '100'`n    ITGlueModuleUserAgent = 'Celerium.ITGlue/1.2.0'`n}"
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value $OldConfig

            Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath

            Get-ITGlueBaseURI | Should -Be 'https://api.eu.itglue.com'
            Get-ITGlueAPIKey -AsPlainText | Should -Be 'restored-token'
            $ITGlueModuleUserAgent | Should -Not -Match '1\.2\.0'
        }

        It "Accepts the parameter names of the 1.x module versions" {
            { Import-ITGlueModuleSettings -ITGlueConfPath $ExportPath -ITGlueConfFile 'config.psd1' } | Should -Not -Throw
        }

        It "Warns when the base uri environment variable is not valid" {
            $SavedBase = $env:ITGLUE_BASE_URI
            try {
                $env:ITGLUE_BASE_URI = 'http://insecure.example.org'
                Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningVariable envWarning -WarningAction SilentlyContinue
                $EnvWarning | Should -Not -BeNullOrEmpty
                Get-ITGlueBaseURI -WarningAction SilentlyContinue | Should -Be 'https://api.itglue.com'
            }
            finally { $env:ITGLUE_BASE_URI = $SavedBase }
        }

    }

    Context "[ Remove-ITGlueModuleSettings ] testing function" {

        It "Warns when the configuration folder does not exist" {
            Remove-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WhatIf
            Test-Path -Path $ExportPath | Should -BeTrue
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-ITGlueAPIKey -ModuleName $ModuleName { }
            Mock Remove-ITGlueBaseURI -ModuleName $ModuleName { }

            Remove-ITGlueModuleSettings -ITGlueConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-ITGlueAPIKey -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Remove-ITGlueBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-ITGlueAPIKey -ModuleName $ModuleName { }
            Mock Remove-ITGlueBaseURI -ModuleName $ModuleName { }

            Remove-ITGlueModuleSettings -ITGlueConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-ITGlueAPIKey -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Remove-ITGlueBaseURI -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Removes the configuration folder" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-ITGlueModuleSettings -ITGlueConfigPath $ExportPath | Out-Null
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Removes the module variables with -AndVariables" {
            Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
            Add-ITGlueAPIKey -ApiKey '12345'
            New-Item -Path $ExportPath -ItemType Directory -Force > $null

            Remove-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -AndVariables | Out-Null

            Get-ITGlueBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-ITGlueAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

}

Describe "Testing the module settings round trip using the Windows Data Protection API with [ $PesterTestName ]" -Tag @('moduleSettings') -Skip:(-not $IsWindowsPlatform) {

    BeforeEach {
        Remove-ITGlueAPIKey -WarningAction SilentlyContinue
        Remove-ITGlueBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    }

    It "Encrypts & restores the API key without mocks" {
        Add-ITGlueBaseURI -BaseURI 'https://api.example.org'
        Add-ITGlueAPIKey -ApiKey 'dpapi-token'

        Export-ITGlueModuleSettings -ITGlueConfigPath $ExportPath -WarningAction SilentlyContinue
        Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'dpapi-token'

        Remove-ITGlueAPIKey
        Remove-ITGlueBaseURI
        Import-ITGlueModuleSettings -ITGlueConfigPath $ExportPath

        (Get-ITGlueAPIKey -AsPlainText) | Should -Be 'dpapi-token'
        Get-ITGlueBaseURI | Should -Be 'https://api.example.org'
    }

}
