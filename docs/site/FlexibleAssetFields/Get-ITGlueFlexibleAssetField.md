---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: FlexibleAssetFields
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Get-ITGlueFlexibleAssetField.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueFlexibleAssetField
---

# Get-ITGlueFlexibleAssetField

## SYNOPSIS

List all flexible asset fields for a particular flexible asset type / Retrieve a flexible asset field

## SYNTAX

### ByFlexibleAssetType (Default)

```
Get-ITGlueFlexibleAssetField [-FlexibleAssetTypeId] <long> [-FilterId <long>] [-Include <string[]>]
 [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

### ByFlexibleAssetTypeById

```
Get-ITGlueFlexibleAssetField [-FlexibleAssetTypeId] <long> [-Id] <long> [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueFlexibleAssetField [-Id] <long> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ ByFlexibleAssetType ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint (List all flexible asset fields for a particular flexible asset type)

Returns a list of fields for the specified flexible asset type.

Example return value:

{
  "data": [
    {
      "id": "401",
      "type": "flexible-asset-fields",
      "attributes": {
          "flexible-asset-type-id": 33,
          "order": 1,
          "name": "Domains",
          "kind": "Tag",
          "hint": "Tag accepted domains for this email system",
          "decimals": 0,
          "default-value": "default text",
          "tag-type": "Domains",
          "required": true,
          "use-for-title": false,
          "expiration": false,
          "show-in-list": true,
          "name-key": "domains",
          "created-at": "2017-10-22T00:03:48.000Z",
          "updated-at": "2017-10-22T00:06:17.000Z"
      },
        "relationships": {
          "flexible-asset-type": {
            "data": {
              "id": "33",
              "type": "flexible-asset-types"
            }
          }
        }
      }
    ]
  }

Parameter set [ ById ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_fields/{id} endpoint (Retrieve a flexible asset field)

Returns the details of an existing field.

Example return value:

{
  "data": {
    "id": "401",
    "type": "flexible-asset-fields",
    "attributes": {
      "flexible-asset-type-id": 33,
      "order": 1,
      "name": "Domains",
      "kind": "Tag",
      "hint": "Tag accepted domains for this email system",
      "decimals": 0,
      "default-value": "default text",
      "tag-type": "Domains",
      "required": true,
      "use-for-title": false,
      "expiration": false,
      "show-in-list": true,
      "name-key": "domains",
      "created-at": "2017-10-22T00:03:48.000Z",
      "updated-at": "2017-10-22T00:06:17.000Z"
    },
      "relationships": {
        "flexible-asset-type": {
          "data": {
            "id": "33",
            "type": "flexible-asset-types"
          }
        }
      }
    }
  }

Parameter set [ ByFlexibleAssetTypeById ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Retrieve a flexible asset field)

Returns the details of an existing field.

Example return value:

{
  "data": {
    "id": "401",
    "type": "flexible-asset-fields",
    "attributes": {
      "flexible-asset-type-id": 33,
      "order": 1,
      "name": "Domains",
      "kind": "Tag",
      "hint": "Tag accepted domains for this email system",
      "decimals": 0,
      "default-value": "default text",
      "tag-type": "Domains",
      "required": true,
      "use-for-title": false,
      "expiration": false,
      "show-in-list": true,
      "name-key": "domains",
      "created-at": "2017-10-22T00:03:48.000Z",
      "updated-at": "2017-10-22T00:06:17.000Z"
    },
      "relationships": {
        "flexible-asset-type": {
          "data": {
            "id": "33",
            "type": "flexible-asset-types"
          }
        }
      }
    }
  }

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345
```

Returns the result of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint

### EXAMPLE 2

```powershell
Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint

### EXAMPLE 3

```powershell
Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -AllResults
```

Returns every item from the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueFlexibleAssetField -Id 12345
```

Returns the result of the /flexible_asset_fields/{id} endpoint

### EXAMPLE 5

```powershell
Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345
```

Returns the result of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint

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
- Name: ByFlexibleAssetType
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
- Name: ByFlexibleAssetType
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FlexibleAssetTypeId

Only required for nested relationships route

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- flexible_asset_type_id
ParameterSets:
- Name: ByFlexibleAssetTypeById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: ByFlexibleAssetType
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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
- Name: ByFlexibleAssetTypeById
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

### -Include

Notes: Comma separated values

Allowed values: 'remote_asset_field'

Allowed values:
'remote_asset_field'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByFlexibleAssetType
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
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
- Name: ByFlexibleAssetType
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
- Name: ByFlexibleAssetType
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

Allowed values: 'created_at', 'updated_at'

Allowed values:
'created_at', '-created_at', 'updated_at', '-updated_at'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByFlexibleAssetType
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

Endpoint : GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields
Endpoint : GET /flexible_asset_fields/{id}
Endpoint : GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Get-ITGlueFlexibleAssetField.html)
