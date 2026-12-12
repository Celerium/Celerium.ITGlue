---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Models
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Models/Get-ITGlueModel.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueModel
---

# Get-ITGlueModel

## SYNOPSIS

List all models in your account / List all models for a particular manufacturer / Retrieve a model / Retrieve a model for a particular manufacturer

## SYNTAX

### List (Default)

```
Get-ITGlueModel [-FilterId <long>] [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>]
 [-AllResults] [-Raw] [<CommonParameters>]
```

### ByManufacturerById

```
Get-ITGlueModel [-ManufacturerId] <long> [-Id] <long> [-Raw] [<CommonParameters>]
```

### ByManufacturer

```
Get-ITGlueModel [-ManufacturerId] <long> [-FilterId <long>] [-PageNumber <long>] [-PageSize <long>]
 [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueModel [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueModel cmdlet invokes the GET method of the /models endpoint (List all models in your account)

Returns a list of model names for all manufacturers or for a specified manufacturer.

Example return value:

 {
   "data": [
    {
       "id": "1",
       "type": "models",
       "attributes": {
         "name": "MX64",
         "created-at": "2016-09-14T17:02:44.000Z",
         "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
       "id": "2",
       "type": "models",
       "attributes": {
         "name": "MX80",
         "created-at": "2016-09-14T17:02:44.000Z",
         "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
       "id": "3",
       "type": "models",
       "attributes": {
         "name": "MX42",
         "created-at": "2016-09-14T17:02:44.000Z",
         "updated-at": "2016-09-14T17:02:44.000Z"
      }
    }
  ]
}

Parameter set [ ByManufacturer ] - The Get-ITGlueModel cmdlet invokes the GET method of the /manufacturers/{manufacturer_id}/relationships/models endpoint (List all models for a particular manufacturer)

Returns a list of model names for all manufacturers or for a specified manufacturer.

Example return value:

 {
   "data": [
    {
       "id": "1",
       "type": "models",
       "attributes": {
         "name": "MX64",
         "created-at": "2016-09-14T17:02:44.000Z",
         "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
       "id": "2",
       "type": "models",
       "attributes": {
         "name": "MX80",
         "created-at": "2016-09-14T17:02:44.000Z",
         "updated-at": "2016-09-14T17:02:44.000Z"
      }
    },
    {
       "id": "3",
       "type": "models",
       "attributes": {
         "name": "MX42",
         "created-at": "2016-09-14T17:02:44.000Z",
         "updated-at": "2016-09-14T17:02:44.000Z"
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueModel cmdlet invokes the GET method of the /models/{id} endpoint (Retrieve a model)

Returns the details of an existing model name.

Example return value:

{
  "data": {
    "id": "2",
    "type": "models",
    "attributes": {
      "name": "MX80",
      "created-at": "2016-09-14T17:02:44.000Z",
      "updated-at": "2016-09-14T17:02:44.000Z"
    }
  }
}

Parameter set [ ByManufacturerById ] - The Get-ITGlueModel cmdlet invokes the GET method of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint (Retrieve a model for a particular manufacturer)

Returns the details of an existing model name.

Example return value:

{
  "data": {
    "id": "2",
    "type": "models",
    "attributes": {
      "name": "MX80",
      "created-at": "2016-09-14T17:02:44.000Z",
      "updated-at": "2016-09-14T17:02:44.000Z"
    }
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueModel
```

Returns the result of the /models endpoint

### EXAMPLE 2

```powershell
Get-ITGlueModel -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /models endpoint

### EXAMPLE 3

```powershell
Get-ITGlueModel -AllResults
```

Returns every item from the /models endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueModel -ManufacturerId 12345
```

Returns the result of the /manufacturers/{manufacturer_id}/relationships/models endpoint

### EXAMPLE 5

```powershell
Get-ITGlueModel -ManufacturerId 12345 -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /manufacturers/{manufacturer_id}/relationships/models endpoint

### EXAMPLE 6

```powershell
Get-ITGlueModel -ManufacturerId 12345 -AllResults
```

Returns every item from the /manufacturers/{manufacturer_id}/relationships/models endpoint by requesting every page of the results

### EXAMPLE 7

```powershell
Get-ITGlueModel -Id 12345
```

Returns the result of the /models/{id} endpoint

### EXAMPLE 8

```powershell
Get-ITGlueModel -ManufacturerId 12345 -Id 12345
```

Returns the result of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint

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
- Name: ByManufacturer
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

### -FilterId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByManufacturer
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
- Name: ByManufacturerById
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

### -ManufacturerId

Only required for nested relationships route

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- manufacturer_id
ParameterSets:
- Name: ByManufacturerById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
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

### -PageNumber

Defines the page number to return

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByManufacturer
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
- Name: ByManufacturer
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

Allowed values: 'id', 'name', 'manufacturer_id', 'created_at', 'updated_at'

Allowed values:
'id', '-id', 'name', '-name', 'manufacturer_id', '-manufacturer_id', 'created_at', '-created_at', 'updated_at', '-updated_at'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByManufacturer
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

Endpoint : GET /models
Endpoint : GET /manufacturers/{manufacturer_id}/relationships/models
Endpoint : GET /models/{id}
Endpoint : GET /manufacturers/{manufacturer_id}/relationships/models/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Models/Get-ITGlueModel.html)
