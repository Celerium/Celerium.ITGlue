---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Documents
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Documents/Set-ITGlueDocument.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ITGlueDocument
---

# Set-ITGlueDocument

## SYNOPSIS

Update multiple documents / Update a document / Update a document for a particular organization

## SYNTAX

### BulkUpdate (Default)

```
Set-ITGlueDocument -OrganizationId <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
```

### ByOrganizationById

```
Set-ITGlueDocument [-OrganizationId] <long> [-Id] <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
```

### ById

```
Set-ITGlueDocument [-Id] <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ BulkUpdate ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /documents endpoint (Update multiple documents)

Updates a list of items, also known as bulk updating.

The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource.
It will accept a partial representation of objects, as long as the required parameters are present.
Any attributes you don't specify will remain unchanged.

Bulk updates using a nested relationships route are not supported.

The request body must contain a JSON array with one or more objects, for example:

{
  "data": [
    {
      "type": "documents",
      "attributes": {
        "id": "10",
        "name": "New Document Name 1",
        "archived": true,
        "public": false
      }
    },
    {
      "type": "documents",
      "attributes": {
        "id": "11",
        "name": "New Document Name 2",
        "archived": true,
        "public": false
      }
    }
  ]
}

Parameter set [ ById ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /documents/{id} endpoint (Update a document)

Updates an existing document.
Returns the updated object if successful.

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "documents",
    "attributes": {
      "name": "Document Name",
      "archived": true,
      "restricted": false,
      "public": false
    }
  }
}

Parameter set [ ByOrganizationById ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/documents/{id} endpoint (Update a document for a particular organization)

Updates an existing document.
Returns the updated object if successful.

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "documents",
    "attributes": {
      "name": "Document Name",
      "archived": true,
      "restricted": false,
      "public": false
    }
  }
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ITGlueDocument -Data @{} -OrganizationId 12345 -WhatIf
```

Shows the PATCH request to the /documents endpoint without sending it

### EXAMPLE 2

```powershell
Set-ITGlueDocument -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /documents/{id} endpoint without sending it

### EXAMPLE 3

```powershell
Set-ITGlueDocument -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /organizations/{organization_id}/relationships/documents/{id} endpoint without sending it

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
- Name: ByOrganizationById
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: ById
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: BulkUpdate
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
- Name: ByOrganizationById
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
- Name: ByOrganizationById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: BulkUpdate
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

Endpoint : PATCH /documents
Endpoint : PATCH /documents/{id}
Endpoint : PATCH /organizations/{organization_id}/relationships/documents/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Documents/Set-ITGlueDocument.html)
