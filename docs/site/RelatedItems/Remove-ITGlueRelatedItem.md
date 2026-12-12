---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: RelatedItems
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/RelatedItems/Remove-ITGlueRelatedItem.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ITGlueRelatedItem
---

# Remove-ITGlueRelatedItem

## SYNOPSIS

Delete multiple related items

## SYNTAX

### __AllParameterSets

```
Remove-ITGlueRelatedItem [-ResourceType] <string> [-ResourceId] <long> -Data <Object> [-Raw]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ITGlueRelatedItem cmdlet invokes the DELETE method of the /{resource_type}/{resource_id}/relationships/related_items endpoint (Delete multiple related items)

Deletes one or more specified related items.
Returns the deleted related items and a 200 status code if successful.

Below is a sample request body with a JSON array to delete multiple objects:

{
  "data": [
    {
      "type": "related_items",
      "attributes": {
        "id": 2
      }
    },
    {
      "type": "related_items",
      "attributes": {
        "id": 4
      }
    }
  ]
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ITGlueRelatedItem -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf
```

Shows the DELETE request to the /{resource_type}/{resource_id}/relationships/related_items endpoint without sending it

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
- type (string) - related_items
- attributes (object):
  - id (integer)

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

### -ResourceId

The resource id of the parent resource.

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- resource_id
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResourceType

The resource type of the parent resource

Allowed values:
'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- resource_type
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

### System.String

{{ Fill in the Description }}

### System.Int64

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : DELETE /{resource_type}/{resource_id}/relationships/related_items


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/RelatedItems/Remove-ITGlueRelatedItem.html)
