function Remove-ITGlueAPIKey {
<#
    .SYNOPSIS
        Removes the ITGlue API key from the global variable

    .DESCRIPTION
        The Remove-ITGlueAPIKey cmdlet removes the ITGlue API key
        from the global variable

    .EXAMPLE
        Remove-ITGlueAPIKey

        Removes the ITGlue API key from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Remove-ITGlueAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$ITGlueModuleApiKey) {
            if ($PSCmdlet.ShouldProcess('ITGlueModuleApiKey')) {
                Remove-Variable -Name 'ITGlueModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The ITGlue API key is not set. Nothing to remove" }

    }

    end {}

}
