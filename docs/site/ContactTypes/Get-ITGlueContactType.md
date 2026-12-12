---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: ContactTypes
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/ContactTypes/Get-ITGlueContactType.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueContactType
---

# Get-ITGlueContactType

## SYNOPSIS

List all contact types / Retrieve a contact type

## SYNTAX

### List (Default)

```
Get-ITGlueContactType [-FilterName <string>] [-PageNumber <long>] [-PageSize <long>]
 [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueContactType [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueContactType cmdlet invokes the GET method of the /contact_types endpoint (List all contact types)

Returns a list of contact types in your account.

Example return value:

{
  "data": [
    {
      "id": "24",
      "type": "contact-types",
      "attributes": {
        "name": "Approver",
        "created-at": "2016-09-14T17:02:44.000Z",
        "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
      "id": "25",
      "type": "contact-types",
      "attributes": {
        "name": "Champion",
        "created-at": "2016-09-14T17:02:44.000Z",
        "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
      "id": "26",
      "type": "contact-types",
      "attributes": {
        "name": "Decision Maker",
        "created-at": "2016-09-14T17:02:44.000Z",
        "updated-at": "2016-09-14T17:02:44.000Z"
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueContactType cmdlet invokes the GET method of the /contact_types/{id} endpoint (Retrieve a contact type)

Returns the details of an existing contact type.

Example return value:

{
  "data": {
    "id": "24",
    "type": "contact-types",
    "attributes": {
      "name": "Approver",
      "created-at": "2016-09-14T17:02:44.000Z",
      "updated-at": "2016-09-14T17:02:44.000Z"
    }
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueContactType
```

Returns the result of the /contact_types endpoint

### EXAMPLE 2

```powershell
Get-ITGlueContactType -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /contact_types endpoint

### EXAMPLE 3

```powershell
Get-ITGlueContactType -AllResults
```

Returns every item from the /contact_types endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueContactType -Id 12345
```

Returns the result of the /contact_types/{id} endpoint

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

When PageSize is not defined 1000 items are requested with each page

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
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
- Name: List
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

### -PageNumber

Defines the page number to return

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -PageSize

Defines the number of items to return with each page

The maximum page size is 1000

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
  Position: Named
  IsRequired: false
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

### -Sort

Notes: To Invert order use -, eg: -name Comma separated values

Allowed values: 'name', 'id', 'created_at', 'updated_at'

Allowed values:
'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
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

Endpoint : GET /contact_types
Endpoint : GET /contact_types/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/ContactTypes/Get-ITGlueContactType.html)
