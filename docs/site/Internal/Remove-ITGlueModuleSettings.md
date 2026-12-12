---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Internal/Remove-ITGlueModuleSettings.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ITGlueModuleSettings
---

# Remove-ITGlueModuleSettings

## SYNOPSIS

Removes the stored ITGlue configuration folder

## SYNTAX

### Destroy (Default)

```
Remove-ITGlueModuleSettings [[-ITGlueConfigPath] <string>] [-AndVariables] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ITGlueModuleSettings cmdlet removes the ITGlue folder and its files
This cmdlet also has the option to remove sensitive ITGlue variables as well

By default configuration files are stored in the following location and will be removed:
    $env:USERPROFILE\Celerium.ITGlue

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ITGlueModuleSettings
```

Checks to see if the default configuration folder exists and removes it if it does

The default location of the ITGlue configuration folder is:
    $env:USERPROFILE\Celerium.ITGlue

### EXAMPLE 2

```powershell
Remove-ITGlueModuleSettings -ITGlueConfigPath C:\Celerium.ITGlue -AndVariables
```

Checks to see if the defined configuration folder exists and removes it if it does
If sensitive ITGlue variables exist then they are removed as well

The location of the ITGlue configuration folder in this example is:
    C:\Celerium.ITGlue

## PARAMETERS

### -AndVariables

Define if sensitive ITGlue variables should be removed as well

By default the variables are not removed

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ITGlueConfigPath

Define the location of the ITGlue configuration folder

By default the configuration folder is located at:
    $env:USERPROFILE\Celerium.ITGlue

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.ITGlue"}else{".Celerium.ITGlue"}) )
SupportsWildcards: false
Aliases:
- ITGlueConfPath
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Internal/Remove-ITGlueModuleSettings.html)
