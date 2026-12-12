---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Documents
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Documents/Remove-ITGlueDocument.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ITGlueDocument
---

# Remove-ITGlueDocument

## SYNOPSIS

Delete multiple documents / Delete multiple documents for a particular organization

## SYNTAX

### BulkDestroy (Default)

```
Remove-ITGlueDocument [-Data <Object>] [-Id <long[]>] [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### ByOrganization

```
Remove-ITGlueDocument [-OrganizationId] <long> [-Data <Object>] [-Id <long[]>] [-Raw] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ BulkDestroy ] - The Remove-ITGlueDocument cmdlet invokes the DELETE method of the /documents endpoint (Delete multiple documents)

Deletes one or more specified documents.
Returns the deleted documents and a 200 status code if successful.

Below is a sample request body with a JSON array to delete multiple objects:

{
  "data": [
    {
      "type": "documents",
      "attributes": {
         "id": 2
      }
    },
    {
      "type": "documents",
      "attributes": {
        "id": 10
      }
    }
  ]
}

Parameter set [ ByOrganization ] - The Remove-ITGlueDocument cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/documents endpoint (Delete multiple documents for a particular organization)

Deletes one or more specified documents.
Returns the deleted documents and a 200 status code if successful.

Below is a sample request body with a JSON array to delete multiple objects:

{
  "data": [
    {
      "type": "documents",
      "attributes": {
         "id": 2
      }
    },
    {
      "type": "documents",
      "attributes": {
        "id": 10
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
Remove-ITGlueDocument -Data @{} -WhatIf
```

Shows the DELETE request to the /documents endpoint without sending it

### EXAMPLE 2

```powershell
Remove-ITGlueDocument -OrganizationId 12345 -Data @{} -WhatIf
```

Shows the DELETE request to the /organizations/{organization_id}/relationships/documents endpoint without sending it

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
- type (string) - documents
- attributes (object):
  - archived (boolean)
  - document_folder_id (integer) - Not permitted in PUT/PATCH, optional in POST
  - id (integer) - Required identifier for bulk updates
  - is_uploaded (boolean) - Not permitted in PUT/PATCH, optional in POST
  - my_glue (boolean)
  - name (string)
  - organization_id (integer) - Not required when using nested relationship routes
  - public (boolean)
  - restricted (boolean)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -Id

The IDs of the documents to delete

Sets the id attribute of the request body when -Data is not used

```yaml
Type: System.Int64[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -OrganizationId

Only required for nested relationships route

Notes: Must be a valid Organization Id in your Account

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- organization_id
ParameterSets:
- Name: ByOrganization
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

Endpoint : DELETE /documents
Endpoint : DELETE /organizations/{organization_id}/relationships/documents


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Documents/Remove-ITGlueDocument.html)
