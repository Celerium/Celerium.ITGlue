---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: ConfigurationInterfaces
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Set-ITGlueConfigurationInterface.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ITGlueConfigurationInterface
---

# Set-ITGlueConfigurationInterface

## SYNOPSIS

Update multiple configuration interfaces / Update a configuration interface

## SYNTAX

### BulkUpdate (Default)

```
Set-ITGlueConfigurationInterface -Data <Object> [-FilterId <long>] [-FilterIpAddress <string>]
 [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ByConfigurationById

```
Set-ITGlueConfigurationInterface [-ConfigurationId] <long> [-Id] <long> -Data <Object> [-Raw]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ById

```
Set-ITGlueConfigurationInterface [-Id] <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ BulkUpdate ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configuration_interfaces endpoint (Update multiple configuration interfaces)

Updates a list of configuration interfaces, also known as bulk updating.
Bulk updates using a nested relationships route are not supported.
Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource.
It will accept a partial representation of objects, as long as the required parameters are present.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON array with one or more objects:

{
  "data": [
    {
      "type": "configuration-interfaces",
      "attributes": {
        "id": 115,
        "primary": true,
        "name": "Ethernet",
        "ip-address": "10.10.2.254"
      }
    },
    {
      "type": "configuration-interfaces",
      "attributes": {
        "id": 116,
        "name": "Public",
        "ip-address": "10.0.1.23",
        "mac-address":"D4:6A:91:13:2D:77"
      }
    }
  ]
}

Parameter set [ ById ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configuration_interfaces/{id} endpoint (Update a configuration interface)

Updates the details of an existing configuration interface.
Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "configuration-interfaces",
    "attributes": {
      "primary": true,
      "name": "Ethernet",
      "ip-address": "10.10.2.254",
      "mac-address":"D4:6A:91:13:2D:77"
    }
  }
}

Parameter set [ ByConfigurationById ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint (Update a configuration interface)

Updates the details of an existing configuration interface.
Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "configuration-interfaces",
    "attributes": {
      "primary": true,
      "name": "Ethernet",
      "ip-address": "10.10.2.254",
      "mac-address":"D4:6A:91:13:2D:77"
    }
  }
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ITGlueConfigurationInterface -Data @{} -WhatIf
```

Shows the PATCH request to the /configuration_interfaces endpoint without sending it

### EXAMPLE 2

```powershell
Set-ITGlueConfigurationInterface -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /configuration_interfaces/{id} endpoint without sending it

### EXAMPLE 3

```powershell
Set-ITGlueConfigurationInterface -ConfigurationId 12345 -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint without sending it

## PARAMETERS

### -ConfigurationId

Only required for nested relationships route.

Notes: Must be a valid configuration ID in your account.

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- configuration_id
ParameterSets:
- Name: ByConfigurationById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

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
- type (string) - configuration_interfaces
- attributes (object):
  - configuration_id (integer) - Not required when using nested relationship routes
  - id (integer) - Required identifier for bulk updates
  - ip_address (string) - IP4 and IP6 are supported
  - mac_address (string) - Must be a valid MAC address
  - name (string)
  - notes (string)
  - primary (boolean)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByConfigurationById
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

### -FilterId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkUpdate
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterIpAddress

Notes: Comma separated values

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkUpdate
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
- Name: ByConfigurationById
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

Endpoint : PATCH /configuration_interfaces
Endpoint : PATCH /configuration_interfaces/{id}
Endpoint : PATCH /configurations/{configuration_id}/relationships/configuration_interfaces/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Set-ITGlueConfigurationInterface.html)
