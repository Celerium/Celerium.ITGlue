---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: OrganizationTypes
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/Get-ITGlueOrganizationType.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueOrganizationType
---

# Get-ITGlueOrganizationType

## SYNOPSIS

List all organization types / Retrieve an organization type

## SYNTAX

### List (Default)

```
Get-ITGlueOrganizationType [-FilterName <string>] [-PageNumber <long>] [-PageSize <long>]
 [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueOrganizationType [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueOrganizationType cmdlet invokes the GET method of the /organization_types endpoint (List all organization types)

Returns a list of organization types in your account.

Example return value:

{
  "data": [
    {
      "id": "86",
      "type": "organization-types",
      "attributes": {
        "name": "Customer",
        "created-at": "2016-09-14T17:02:44.000Z",
        "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
      "id": "87",
      "type": "organization-types",
      "attributes": {
        "name": "Vendor",
        "created-at": "2016-09-14T17:02:44.000Z",
        "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
      "id": "88",
      "type": "organization-types",
      "attributes": {
        "name": "Testing Only",
        "created-at": "2016-09-14T17:02:44.000Z",
        "updated-at": "2016-09-14T17:02:44.000Z"
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueOrganizationType cmdlet invokes the GET method of the /organization_types/{id} endpoint (Retrieve an organization type)

Returns the details of an existing organization type.

Example return value:

{
  "data": {
    "id": "86",
    "type": "organization-types",
    "attributes": {
      "name": "Customer",
      "created-at": "2016-09-14T17:02:44.000Z",
      "updated-at": "2016-09-14T17:02:44.000Z"
    }
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueOrganizationType
```

Returns the result of the /organization_types endpoint

### EXAMPLE 2

```powershell
Get-ITGlueOrganizationType -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /organization_types endpoint

### EXAMPLE 3

```powershell
Get-ITGlueOrganizationType -AllResults
```

Returns every item from the /organization_types endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueOrganizationType -Id 12345
```

Returns the result of the /organization_types/{id} endpoint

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

Endpoint : GET /organization_types
Endpoint : GET /organization_types/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/Get-ITGlueOrganizationType.html)
