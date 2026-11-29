function Export-ITGlueModuleSettings {
<#
    .SYNOPSIS
        Exports the ITGlue BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-ITGlueModuleSettings cmdlet exports the ITGlue BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the ITGLUE_BASE_URI &
        ITGLUE_API_KEY environment variables or a secret store instead

    .PARAMETER ITGlueConfigPath
        Define the location to store the ITGlue configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER ITGlueConfigFile
        Define the name of the ITGlue configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-ITGlueModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's ITGlue configuration file located at:
            $env:USERPROFILE\Celerium.ITGlue\config.psd1

    .EXAMPLE
        Export-ITGlueModuleSettings -ITGlueConfigPath C:\Celerium.ITGlue -ITGlueConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's ITGlue configuration file located at:
            C:\Celerium.ITGlue\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Export-ITGlueModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('ITGlueConfPath')]
        [string]$ITGlueConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.ITGlue"}else{".Celerium.ITGlue"}) ),

        [Parameter()]
        [Alias('ITGlueConfFile')]
        [string]$ITGlueConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the ITGLUE_BASE_URI & ITGLUE_API_KEY environment variables or a more secure & cross-platform storage method"
        }

        $ITGlueConfig = Join-Path -Path $ITGlueConfigPath -ChildPath $ITGlueConfigFile

        $GlobalModuleVariables = @('ITGlueModuleBaseURI', 'ITGlueModuleApiKey', 'ITGlueModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export ITGlue Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $ITGlueModuleApiKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $ITGlueConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $ITGlueConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    ITGlueModuleBaseURI             = '$($ITGlueModuleBaseURI -replace "'","''")'
    ITGlueModuleApiKey              = '$SecureString'
    ITGlueModuleJSONConversionDepth = '$ITGlueModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $ITGlueConfig -Force

    }

    end {}

}
