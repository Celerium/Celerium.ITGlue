---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: FlexibleAssetTypes
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Get-ITGlueFlexibleAssetType.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueFlexibleAssetType
---

# Get-ITGlueFlexibleAssetType

## SYNOPSIS

List all flexible asset types / Retrieve a flexible asset type

## SYNTAX

### List (Default)

```
Get-ITGlueFlexibleAssetType [-FilterEnabled <bool>] [-FilterIcon <string>] [-FilterId <long>]
 [-FilterName <string>] [-Include <string[]>] [-PageNumber <long>] [-PageSize <long>]
 [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueFlexibleAssetType [-Id] <long> [-Include <string[]>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueFlexibleAssetType cmdlet invokes the GET method of the /flexible_asset_types endpoint (List all flexible asset types)

Returns a list of flexible asset types in your account.

Example return value:

{
  "data": [
    {
      "id": "33",
      "type": "flexible-asset-types",
      "attributes": {
        "name": "Email",
        "description": "Email Platform Information",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z",
        "icon": "envelope",
        "show-in-menu": true
      },
      "relationships": {
        "flexible-asset-fields": {
          "data": [
            {
                "id": "401",
                "type": "flexible-asset-fields"
            },
            {
                "id": "402",
                "type": "flexible-asset-fields"
            }
          ]
        }
      }
    },
    {
      "id": "34",
      "type": "flexible-asset-types",
      "attributes": {
        "name": "File Sharing",
        "description": "Network File Shares",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z",
        "icon": "file",
        "show-in-menu": true
      },
      "relationships": {
        "flexible-asset-fields": {
          "data": [
            {
                "id": "425",
                "type": "flexible-asset-fields"
            },
            {
                "id": "426",
                "type": "flexible-asset-fields"
            }
          ]
        }
      }
    },
    {
      "id": "35",
      "type": "flexible-asset-types",
      "attributes": {
        "name": "LAN",
        "description": "LAN Configuration",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z",
        "icon": "arrows",
        "show-in-menu": true
      },
      "relationships": {
        "flexible-asset-fields": {
          "data": [
            {
                "id": "490",
                "type": "flexible-asset-fields"
            },
            {
                "id": "491",
                "type": "flexible-asset-fields"
            }
          ]
        }
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueFlexibleAssetType cmdlet invokes the GET method of the /flexible_asset_types/{id} endpoint (Retrieve a flexible asset type)

Returns the details of an existing flexible asset type.

The following example demonstrates a return value for a request with the 'flexible_asset_fields' parameter included :

{
  "data": {
    "id": "33",
    "type": "flexible-asset-types",
    "attributes": {
      "name": "Email",
      "description": "Email Platform Information",
      "created-at": "2017-07-27T16:20:43.000Z",
      "updated-at": "2017-07-27T16:20:43.000Z",
      "icon": "envelope",
      "show-in-menu": true
    },
    "relationships": {
      "flexible-asset-fields": {
        "data": [
          {
              "id": "401",
              "type": "flexible-asset-fields"
          },
          {
              "id": "402",
              "type": "flexible-asset-fields"
          },
          {
              "id": "403",
              "type": "flexible-asset-fields"
          },
          {
              "id": "404",
              "type": "flexible-asset-fields"
          },
          {
              "id": "405",
              "type": "flexible-asset-fields"
          },
          {
              "id": "406",
              "type": "flexible-asset-fields"
          }
        ]
      }
    }
  },
  "included": [
    {
      "id": 401,
      "type": "flexible-asset-fields",
      "attributes": {
        "flexible-asset-type-id": 33,
        "order": 1,
        "name": "Domains",
        "kind": "Tag",
        "hint": "Tag accepted domains for this email system",
        "decimals": 0,
        "default-value": null,
        "tag-type": "Domains",
        "required": true,
        "use-for-title": false,
        "expiration": false,
        "show-in-list": true,
        "name-key": "domains",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z"
      },
      "relationships": {
        "flexible-asset-type": {
          "data": {
            "id": "33",
            "type": "flexible-asset-types"
          }
        }
      }
    },
    {
      "id": 402,
      "type": "flexible-asset-fields",
      "attributes": {
        "flexible-asset-type-id": 33,
        "order": 2,
        "name": "Type",
        "kind": "Select",
        "hint": "Select the email platform",
        "decimals": 0,
        "default-value": "Office 365\nExchange 2016\nExchange 2013\nGoogle Apps\nPOP/IMAP",
        "tag-type": null,
        "required": true,
        "use-for-title": true,
        "expiration": false,
        "show-in-list": true,
        "name-key": "type",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z"
      },
      "relationships": {
        "flexible-asset-type": {
          "data": {
            "id": "33",
            "type": "flexible-asset-types"
          }
        }
      }
    },
    {
      "id": 403,
      "type": "flexible-asset-fields",
      "attributes": {
        "flexible-asset-type-id": 33,
        "order": 3,
        "name": "Email Servers",
        "kind": "Tag",
        "hint": "Tag server(s) participating in email delivery",
        "decimals": 0,
        "default-value": null,
        "tag-type": "Configurations",
        "required": false,
        "use-for-title": false,
        "expiration": false,
        "show-in-list": true,
        "name-key": "email-servers",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z"
      },
      "relationships": {
        "flexible-asset-type": {
          "data": {
            "id": "33",
            "type": "flexible-asset-types"
          }
        }
      }
    },
    {
      "id": 404,
      "type": "flexible-asset-fields",
      "attributes": {
        "flexible-asset-type-id": 33,
        "order": 4,
        "name": "Location",
        "kind": "Select",
        "hint": "Where is email hosted",
        "decimals": 0,
        "default-value": "Cloud\nOn-Premises",
        "tag-type": null,
        "required": false,
        "use-for-title": false,
        "expiration": false,
        "show-in-list": true,
        "name-key": "location",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z"
      },
      "relationships": {
        "flexible-asset-type": {
          "data": {
            "id": "33",
            "type": "flexible-asset-types"
          }
        }
      }
    },
    {
      "id": 405,
      "type": "flexible-asset-fields",
      "attributes": {
        "flexible-asset-type-id": 33,
        "order": 5,
        "name": "Inbound Delivery",
        "kind": "Select",
        "hint": "How is inbound email delivered",
        "decimals": 0,
        "default-value": "Office 365\nGoogle\nProofpoint\nMimecast\nReflexion",
        "tag-type": null,
        "required": false,
        "use-for-title": false,
        "expiration": false,
        "show-in-list": true,
        "name-key": "inbound-delivery",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z"
      },
      "relationships": {
        "flexible-asset-type": {
          "data": {
            "id": "33",
            "type": "flexible-asset-types"
          }
        }
      }
    },
    {
      "id": 406,
      "type": "flexible-asset-fields",
      "attributes": {
        "flexible-asset-type-id": 33,
        "order": 6,
        "name": "Webmail URL",
        "kind": "Text",
        "hint": null,
        "decimals": 0,
        "default-value": null,
        "tag-type": null,
        "required": false,
        "use-for-title": false,
        "expiration": false,
        "show-in-list": true,
        "name-key": "webmail-url",
        "created-at": "2017-07-27T16:20:43.000Z",
        "updated-at": "2017-07-27T16:20:43.000Z"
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

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueFlexibleAssetType
```

Returns the result of the /flexible_asset_types endpoint

### EXAMPLE 2

```powershell
Get-ITGlueFlexibleAssetType -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /flexible_asset_types endpoint

### EXAMPLE 3

```powershell
Get-ITGlueFlexibleAssetType -AllResults
```

Returns every item from the /flexible_asset_types endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueFlexibleAssetType -Id 12345
```

Returns the result of the /flexible_asset_types/{id} endpoint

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

### -FilterEnabled

Notes: Comma separated values

```yaml
Type: System.Boolean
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

### -FilterIcon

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

### -FilterId

Notes: Comma separated values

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

### -Include

Notes: Comma separated values

Allowed values: 'flexible_asset_fields'

Allowed values:
'flexible_asset_fields'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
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

Allowed values: 'id', 'name', 'created_at', 'updated_at'

Allowed values:
'id', '-id', 'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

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

Endpoint : GET /flexible_asset_types
Endpoint : GET /flexible_asset_types/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Get-ITGlueFlexibleAssetType.html)
