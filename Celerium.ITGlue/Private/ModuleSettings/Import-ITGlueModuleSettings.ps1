function Import-ITGlueModuleSettings {
<#
    .SYNOPSIS
        Imports the ITGlue BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-ITGlueModuleSettings cmdlet imports the ITGlue BaseURI, API, & JSON configuration
        information stored in the ITGlue configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

        The ITGLUE_BASE_URI & ITGLUE_API_KEY environment variables are also supported and take
        precedence over the values stored in the configuration file

        When no base URI is found the default base URI (https://api.itglue.com) is used

    .PARAMETER ITGlueConfigPath
        Define the location to store the ITGlue configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER ITGlueConfigFile
        Define the name of the ITGlue configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-ITGlueModuleSettings

        Validates that the configuration file created with the Export-ITGlueModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the ITGlue configuration file is:
            $env:USERPROFILE\Celerium.ITGlue\config.psd1

    .EXAMPLE
        Import-ITGlueModuleSettings -ITGlueConfigPath C:\Celerium.ITGlue -ITGlueConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-ITGlueModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the ITGlue configuration file in this example is:
            C:\Celerium.ITGlue\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Import-ITGlueModuleSettings.html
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

    begin {

        $ITGlueConfig = Join-Path -Path $ITGlueConfigPath -ChildPath $ITGlueConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '2.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.ITGlue/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.ITGlue/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.ITGlue/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "ITGlueModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "ITGlueModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $ITGlueConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $ITGlueConfig -ErrorAction Stop

                if ($TempConfig.ITGlueModuleBaseURI) {
                    Add-ITGlueBaseURI -BaseURI $TempConfig.ITGlueModuleBaseURI
                }

                if ($TempConfig.ITGlueModuleJSONConversionDepth) {
                    Set-Variable -Name "ITGlueModuleJSONConversionDepth" -Value ([int]$TempConfig.ITGlueModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.ITGlueModuleApiKey) {
                    $ApiKey = ConvertTo-SecureString $TempConfig.ITGlueModuleApiKey
                    Set-Variable -Name "ITGlueModuleApiKey" -Value $ApiKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.ITGlue Module configuration loaded successfully from [ $ITGlueConfig ]"
            }
            catch {
                Write-Warning "The Celerium.ITGlue Module configuration at [ $ITGlueConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $ITGlueConfig ] run Add-ITGlueAPIKey to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:ITGLUE_BASE_URI) {
            try { Add-ITGlueBaseURI -BaseURI $env:ITGLUE_BASE_URI }
            catch { Write-Warning "The ITGLUE_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:ITGLUE_API_KEY) {
            Add-ITGlueAPIKey -ApiKey $env:ITGLUE_API_KEY
        }

        # The default (US) base URI is used when no base URI was defined
        if (-not $ITGlueModuleBaseURI) { Add-ITGlueBaseURI }

    }

    end {}

}
