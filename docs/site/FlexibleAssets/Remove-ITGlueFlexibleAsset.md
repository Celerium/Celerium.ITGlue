---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: FlexibleAssets
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/Remove-ITGlueFlexibleAsset.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ITGlueFlexibleAsset
---

# Remove-ITGlueFlexibleAsset

## SYNOPSIS

Delete multiple flexible assets / Delete a flexible asset

## SYNTAX

### BulkDestroy (Default)

```
Remove-ITGlueFlexibleAsset -Data <Object> -FilterFlexibleAssetTypeId <long>
 -FilterOrganizationId <long> [-FilterArchived <bool>] [-FilterId <long>] [-FilterName <string>]
 [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ById

```
Remove-ITGlueFlexibleAsset [-Id] <long> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ BulkDestroy ] - The Remove-ITGlueFlexibleAsset cmdlet invokes the DELETE method of the /flexible_assets endpoint (Delete multiple flexible assets)

Deletes one or more specified flexible assets.
Returns the deleted flexible assets and a 200 status code if successful.

Below is a sample request body with a JSON array to delete multiple objects:

{
  "data": [
    {
      "type": "flexible-assets",
      "attributes": {
          "id": 2
      }
    },
    {
      "type": "flexible-assets",
      "attributes": {
          "id": 4
      }
    }
  ]
}

Parameter set [ ById ] - The Remove-ITGlueFlexibleAsset cmdlet invokes the DELETE method of the /flexible_assets/{id} endpoint (Delete a flexible asset)

Destroys a single flexible asset with its ID.
Returns a 204 status code if successful.

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ITGlueFlexibleAsset -Data @{} -FilterFlexibleAssetTypeId 12345 -FilterOrganizationId 12345 -WhatIf
```

Shows the DELETE request to the /flexible_assets endpoint without sending it

### EXAMPLE 2

```powershell
Remove-ITGlueFlexibleAsset -Id 12345 -WhatIf
```

Shows the DELETE request to the /flexible_assets/{id} endpoint without sending it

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

### -Data

Defines the data of the JSON:API request body.
Accepts a hashtable, an object, or a JSON string

The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }.
An object with a single data property & a JSON string are sent as is

Body properties:
- type (string) - flexible_assets
- attributes (object):
  - id (integer)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDestroy
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterArchived

Notes: Comma separated values

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDestroy
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterFlexibleAssetTypeId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDestroy
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDestroy
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterName

exact match only

Notes: Comma separated values

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDestroy
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterOrganizationId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDestroy
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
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

Endpoint : DELETE /flexible_assets
Endpoint : DELETE /flexible_assets/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/Remove-ITGlueFlexibleAsset.html)
