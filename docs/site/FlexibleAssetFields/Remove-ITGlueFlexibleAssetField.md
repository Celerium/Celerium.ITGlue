---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: FlexibleAssetFields
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Remove-ITGlueFlexibleAssetField.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ITGlueFlexibleAssetField
---

# Remove-ITGlueFlexibleAssetField

## SYNOPSIS

Delete a flexible asset field

## SYNTAX

### ById (Default)

```
Remove-ITGlueFlexibleAssetField [-Id] <long> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ByFlexibleAssetTypeById

```
Remove-ITGlueFlexibleAssetField [-FlexibleAssetTypeId] <long> [-Id] <long> [-Raw] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ ById ] - The Remove-ITGlueFlexibleAssetField cmdlet invokes the DELETE method of the /flexible_asset_fields/{id} endpoint (Delete a flexible asset field)

Destroys a single flexible asset field with its ID.
Returns a 204 status code if successful.
Note that this action will cause data loss if the field is already in use.

Parameter set [ ByFlexibleAssetTypeById ] - The Remove-ITGlueFlexibleAssetField cmdlet invokes the DELETE method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Delete a flexible asset field)

Destroys a single flexible asset field with its ID.
Returns a 204 status code if successful.
Note that this action will cause data loss if the field is already in use.

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ITGlueFlexibleAssetField -Id 12345 -WhatIf
```

Shows the DELETE request to the /flexible_asset_fields/{id} endpoint without sending it

### EXAMPLE 2

```powershell
Remove-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345 -WhatIf
```

Shows the DELETE request to the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint without sending it

## PARAMETERS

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

### -FlexibleAssetTypeId

Only required for nested relationships route

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- flexible_asset_type_id
ParameterSets:
- Name: ByFlexibleAssetTypeById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Id

Defines the ID of the item

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByFlexibleAssetTypeById
  Position: 1
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Raw

Returns the full API response (data, meta, links, & included) instead of only the data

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

### System.Int64

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : DELETE /flexible_asset_fields/{id}
Endpoint : DELETE /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Remove-ITGlueFlexibleAssetField.html)
