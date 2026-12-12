---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: FlexibleAssetTypes
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Set-ITGlueFlexibleAssetType.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ITGlueFlexibleAssetType
---

# Set-ITGlueFlexibleAssetType

## SYNOPSIS

Update a flexible asset type

## SYNTAX

### __AllParameterSets

```
Set-ITGlueFlexibleAssetType [-Id] <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Set-ITGlueFlexibleAssetType cmdlet invokes the PATCH method of the /flexible_asset_types/{id} endpoint (Update a flexible asset type)

Updates the details of an existing flexible asset type in your account.
Returns 422 Unprocessable Entity error if any relationships are present in the request.

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "flexible_asset_types",
    "attributes": {
      "name": "Email Archive"
      "description": "Archived Email Platform Information",
    }
  }
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ITGlueFlexibleAssetType -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /flexible_asset_types/{id} endpoint without sending it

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
- type (string) - flexible_asset_types
- attributes (object):
  - description (string)
  - enabled (boolean)
  - fields (array) - List of fields for this flexible asset type; each flexible asset type must have at least one field and at least one field with show_in_list set to true
  - icon (string) - icon image name
  - id (integer) - Required identifier for bulk updates
  - name (string)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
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
- Name: (All)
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

Endpoint : PATCH /flexible_asset_types/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Set-ITGlueFlexibleAssetType.html)
