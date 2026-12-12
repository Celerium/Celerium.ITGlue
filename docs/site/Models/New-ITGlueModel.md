---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Models
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Models/New-ITGlueModel.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ITGlueModel
---

# New-ITGlueModel

## SYNOPSIS

Create a model / Create a model for a particular manufacturer

## SYNTAX

### Create (Default)

```
New-ITGlueModel -Data <Object> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ByManufacturer

```
New-ITGlueModel [-ManufacturerId] <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ Create ] - The New-ITGlueModel cmdlet invokes the POST method of the /models endpoint (Create a model)

Creates a model name under the manufacturer specified in the ID parameter.
Returns the created object if successful.
Use the nested relationships route to add multiple models to a manufacturer in bulk.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "models",
    "attributes": {
      "name": "MX80",
      "manufacturer-id": 494
    }
  }
}

Parameter set [ ByManufacturer ] - The New-ITGlueModel cmdlet invokes the POST method of the /manufacturers/{manufacturer_id}/relationships/models endpoint (Create a model for a particular manufacturer)

Creates a model name under the manufacturer specified in the ID parameter.
Returns the created object if successful.
Use the nested relationships route to add multiple models to a manufacturer in bulk.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "models",
    "attributes": {
      "name": "MX80",
      "manufacturer-id": 494
    }
  }
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
New-ITGlueModel -Data @{} -WhatIf
```

Shows the POST request to the /models endpoint without sending it

### EXAMPLE 2

```powershell
New-ITGlueModel -ManufacturerId 12345 -Data @{} -WhatIf
```

Shows the POST request to the /manufacturers/{manufacturer_id}/relationships/models endpoint without sending it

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
- type (string) - models
- attributes (object):
  - id (integer) - Required identifier for bulk updates
  - manufacturer_id (integer) - Not required when using nested relationship routes
  - name (string)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByManufacturer
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Create
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ManufacturerId

Only required for nested relationships route

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- manufacturer_id
ParameterSets:
- Name: ByManufacturer
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

Endpoint : POST /models
Endpoint : POST /manufacturers/{manufacturer_id}/relationships/models


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Models/New-ITGlueModel.html)
