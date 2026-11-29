<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.ITGlue/refs/heads/main/.github/images/PoSHGallery_Celerium.ITGlue.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.ITGlue_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.ITGlue/)
- :book: ITGlue's REST API documentation can be found in the [ITGlue developer guide](https://api.itglue.com/developer/)

Every example in this folder (not the [Legacy](Legacy) folder) only uses read-only (GET) requests and needs version 2.0.0 or later of the module.

|Script                                                                              |Description                                                                                          |
|------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------|
|[Invoke-OrganizationInventoryExample.ps1](Invoke-OrganizationInventoryExample.ps1)  |Returns the organizations with their number of configurations, contacts, locations, & password folders|

```posh
# The base uri & API key can also come from Export-ITGlueModuleSettings or the ITGLUE_* environment variables
.\Invoke-OrganizationInventoryExample.ps1 -ApiKey (Read-Host -AsSecureString) -First 50 -Verbose

.\Invoke-OrganizationInventoryExample.ps1 -OrganizationId 12345 -Path .\OrganizationInventory.csv
```

### Legacy 1.x examples

The [Legacy](Legacy) folder keeps the example scripts of the 1.x versions for reference. Each script starts with a banner:

- `LEGACY 1.x EXAMPLE - THIS SCRIPT WRITES TO IT GLUE` - 28 scripts create, change, & (with `-RemoveExamples`) delete example data in an IT Glue account. Only run them against a test account
- `LEGACY 1.x EXAMPLE - uses the 1.x response format (.data)` - 8 read-only scripts (countries, domains, expirations, logs, operating systems, platforms, regions, & user metrics)

They were written for the 1.x response format (the `.data` property, version 2.0.0 returns the data directly) & the write functions of version 2.0.0 ask for confirmation, so they may need changes to work with version 2.0.0. `Invoke-ExampleITGlueUser.ps1` uses the images in [Legacy/UserIcons](Legacy/UserIcons). The automated tests never run these scripts & exclude them from the write-safety checks.

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.ITGlue](https://github.com/Celerium/Celerium.ITGlue) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>
