---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Countries
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Countries/Get-ITGlueCountry.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueCountry
---

# Get-ITGlueCountry

## SYNOPSIS

List all countries / Retrieve a country

## SYNTAX

### List (Default)

```
Get-ITGlueCountry [-FilterIso <string>] [-FilterName <string>] [-PageNumber <long>]
 [-PageSize <long>] [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueCountry [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueCountry cmdlet invokes the GET method of the /countries endpoint (List all countries)

Returns a list of supported countries.

Example return value:

{
  "data": [
    {
      "id": "1",
      "type": "countries",
      "attributes": {
        "name": "Canada",
        "iso": "CA"
      }
    },
    {
      "id": "2",
      "type": "countries",
      "attributes": {
        "name": "United States",
        "iso": "US"
      }
    },
    {
      "id": "3",
      "type": "countries",
      "attributes": {
        "name": "Afghanistan",
        "iso": "AF"
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueCountry cmdlet invokes the GET method of the /countries/{id} endpoint (Retrieve a country)

Returns the details of one of the supported countries.

Example return value:

{
  "data": {
    "id": "1",
    "type": "countries",
    "attributes": {
      "name": "Canada",
      "iso": "CA"
    }
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueCountry
```

Returns the result of the /countries endpoint

### EXAMPLE 2

```powershell
Get-ITGlueCountry -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /countries endpoint

### EXAMPLE 3

```powershell
Get-ITGlueCountry -AllResults
```

Returns every item from the /countries endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueCountry -Id 12345
```

Returns the result of the /countries/{id} endpoint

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

### -FilterIso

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

Endpoint : GET /countries
Endpoint : GET /countries/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Countries/Get-ITGlueCountry.html)
