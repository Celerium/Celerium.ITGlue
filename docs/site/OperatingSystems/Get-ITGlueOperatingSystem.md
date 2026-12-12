---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: OperatingSystems
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/OperatingSystems/Get-ITGlueOperatingSystem.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueOperatingSystem
---

# Get-ITGlueOperatingSystem

## SYNOPSIS

List all operating systems / Retrieve an operating system

## SYNTAX

### List (Default)

```
Get-ITGlueOperatingSystem [-FilterName <string>] [-PageNumber <long>] [-PageSize <long>]
 [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueOperatingSystem [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueOperatingSystem cmdlet invokes the GET method of the /operating_systems endpoint (List all operating systems)

Returns a list of supported operating systems.

Example return value:

{
  "data": [
    {
      "id": "1",
      "type": "operating-systems",
      "attributes": {
        "name": "Mac OS X 10.0 Cheetah",
        "platform-id": 1,
        "platform-name": "Mac OS",
        "created-at": "2016-10-12T21:15:00.000Z",
        "updated-at": "2016-10-12T21:15:00.000Z"
      }
    },
    {
      "id": "2",
      "type": "operating-systems",
      "attributes": {
        "name": "Mac OS X 10.1 Puma",
        "platform-id": 1,
        "platform-name": "Mac OS",
        "created-at": "2016-10-12T21:15:00.000Z",
        "updated-at": "2016-10-12T21:15:00.000Z"
      }
    },
    {
      "id": "3",
      "type": "operating-systems",
      "attributes": {
        "name": "Mac OS X 10.2 Jaguar",
        "platform-id": 1,
        "platform-name": "Mac OS",
        "created-at": "2016-10-12T21:15:00.000Z",
        "updated-at": "2016-10-12T21:15:00.000Z"
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueOperatingSystem cmdlet invokes the GET method of the /operating_systems/{id} endpoint (Retrieve an operating system)

Returns the details of one of the supported operating systems.

Example return value:

{
  "data": {
    "id": "1",
    "type": "operating-systems",
    "attributes": {
      "name": "Mac OS X 10.0 Cheetah",
      "platform-id": 1,
      "platform-name": "Mac OS",
      "created-at": "2016-10-12T21:15:00.000Z",
      "updated-at": "2016-10-12T21:15:00.000Z"
    }
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueOperatingSystem
```

Returns the result of the /operating_systems endpoint

### EXAMPLE 2

```powershell
Get-ITGlueOperatingSystem -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /operating_systems endpoint

### EXAMPLE 3

```powershell
Get-ITGlueOperatingSystem -AllResults
```

Returns every item from the /operating_systems endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueOperatingSystem -Id 12345
```

Returns the result of the /operating_systems/{id} endpoint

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

Endpoint : GET /operating_systems
Endpoint : GET /operating_systems/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/OperatingSystems/Get-ITGlueOperatingSystem.html)
