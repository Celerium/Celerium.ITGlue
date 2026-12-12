---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Regions
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Regions/Get-ITGlueRegion.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueRegion
---

# Get-ITGlueRegion

## SYNOPSIS

List all regions / List all regions for a particular country / Retrieve a region / Retrieve a region for a paricular country

## SYNTAX

### List (Default)

```
Get-ITGlueRegion [-FilterCountryId <long>] [-FilterIso <string>] [-FilterName <string>]
 [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

### ByCountryById

```
Get-ITGlueRegion [-CountryId] <long> [-Id] <long> [-Raw] [<CommonParameters>]
```

### ByCountry

```
Get-ITGlueRegion [-CountryId] <long> [-FilterCountryId <long>] [-FilterIso <string>]
 [-FilterName <string>] [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>] [-AllResults]
 [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueRegion [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /regions endpoint (List all regions)

Returns a list of supported regions.

Example return value:

{
  "data": [
    {
      "id": "1",
      "type": "regions",
      "attributes": {
        "name": "Alberta",
        "iso": "AB",
        "country-id": 1
      }
    },
    {
      "id": "2",
      "type": "regions",
      "attributes": {
        "name": "British Columbia",
        "iso": "BC",
        "country-id": 1
      }
    },
    {
      "id": "3",
      "type": "regions",
      "attributes": {
        "name": "Manitoba",
        "iso": "MB",
        "country-id": 1
      }
    }
  ]
}

Parameter set [ ByCountry ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /countries/{country_id}/relationships/regions endpoint (List all regions for a particular country)

Returns a list of supported regions.

Example return value:

{
  "data": [
    {
      "id": "1",
      "type": "regions",
      "attributes": {
        "name": "Alberta",
        "iso": "AB",
        "country-id": 1
      }
    },
    {
      "id": "2",
      "type": "regions",
      "attributes": {
        "name": "British Columbia",
        "iso": "BC",
        "country-id": 1
      }
    },
    {
      "id": "3",
      "type": "regions",
      "attributes": {
        "name": "Manitoba",
        "iso": "MB",
        "country-id": 1
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /regions/{id} endpoint (Retrieve a region)

Returns the details of one of the supported regions.

Example return value:

{
  "data": {
    "id": "1",
    "type": "regions",
    "attributes": {
      "name": "Alberta",
      "iso": "AB",
      "country-id": 1
    }
  }
}

Parameter set [ ByCountryById ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /countries/{country_id}/relationships/regions/{id} endpoint (Retrieve a region for a paricular country)

Returns the details of one of the supported regions.

Example return value:

{
  "data": {
    "id": "1",
    "type": "regions",
    "attributes": {
      "name": "Alberta",
      "iso": "AB",
      "country-id": 1
    }
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueRegion
```

Returns the result of the /regions endpoint

### EXAMPLE 2

```powershell
Get-ITGlueRegion -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /regions endpoint

### EXAMPLE 3

```powershell
Get-ITGlueRegion -AllResults
```

Returns every item from the /regions endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueRegion -CountryId 12345
```

Returns the result of the /countries/{country_id}/relationships/regions endpoint

### EXAMPLE 5

```powershell
Get-ITGlueRegion -CountryId 12345 -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /countries/{country_id}/relationships/regions endpoint

### EXAMPLE 6

```powershell
Get-ITGlueRegion -CountryId 12345 -AllResults
```

Returns every item from the /countries/{country_id}/relationships/regions endpoint by requesting every page of the results

### EXAMPLE 7

```powershell
Get-ITGlueRegion -Id 12345
```

Returns the result of the /regions/{id} endpoint

### EXAMPLE 8

```powershell
Get-ITGlueRegion -CountryId 12345 -Id 12345
```

Returns the result of the /countries/{country_id}/relationships/regions/{id} endpoint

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
- Name: ByCountry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -CountryId

Only required for nested relationships route.

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- country_id
ParameterSets:
- Name: ByCountryById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: ByCountry
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterCountryId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByCountry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: ByCountry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: ByCountry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: ByCountryById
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

### -PageNumber

Defines the page number to return

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByCountry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: ByCountry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: ByCountry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

Endpoint : GET /regions
Endpoint : GET /countries/{country_id}/relationships/regions
Endpoint : GET /regions/{id}
Endpoint : GET /countries/{country_id}/relationships/regions/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Regions/Get-ITGlueRegion.html)
