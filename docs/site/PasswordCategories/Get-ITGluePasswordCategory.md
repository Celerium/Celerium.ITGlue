---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: PasswordCategories
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/PasswordCategories/Get-ITGluePasswordCategory.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGluePasswordCategory
---

# Get-ITGluePasswordCategory

## SYNOPSIS

List all password categories / Retrieve a password category

## SYNTAX

### List (Default)

```
Get-ITGluePasswordCategory [-FilterName <string>] [-PageNumber <long>] [-PageSize <long>]
 [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGluePasswordCategory [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGluePasswordCategory cmdlet invokes the GET method of the /password_categories endpoint (List all password categories)

Returns a list of password categories in your account.

Example return value:

{
  "data": [
    {
      "id": "1",
      "type": "password-categories",
      "attributes": {
        "name": "Application",
        "created-at": "2018-02-23T00:57:22.000Z",
        "updated-at": "2018-02-23T00:57:22.000Z",
        "passwords-count": 85
      }
    },
    {
      "id": "2",
      "type": "password-categories",
      "attributes": {
        "name": "Cloud",
        "created-at": "2018-02-23T00:57:22.000Z",
        "updated-at": "2018-02-23T00:57:22.000Z",
        "passwords-count": 91
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGluePasswordCategory cmdlet invokes the GET method of the /password_categories/{id} endpoint (Retrieve a password category)

Returns the details of an existing password category.

Example return value:

{
  "data": {
    "id": "1",
    "type": "password-categories",
    "attributes": {
      "name": "Application",
      "created-at": "2018-02-23T00:57:22.000Z",
      "updated-at": "2018-02-23T00:57:22.000Z",
      "passwords-count": 85
    }
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGluePasswordCategory
```

Returns the result of the /password_categories endpoint

### EXAMPLE 2

```powershell
Get-ITGluePasswordCategory -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /password_categories endpoint

### EXAMPLE 3

```powershell
Get-ITGluePasswordCategory -AllResults
```

Returns every item from the /password_categories endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGluePasswordCategory -Id 12345
```

Returns the result of the /password_categories/{id} endpoint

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

Allowed values: 'name', 'created_at', 'updated_at'

Allowed values:
'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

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

Endpoint : GET /password_categories
Endpoint : GET /password_categories/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/PasswordCategories/Get-ITGluePasswordCategory.html)
