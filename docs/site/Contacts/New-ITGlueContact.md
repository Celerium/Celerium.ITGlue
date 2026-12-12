---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Contacts
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Contacts/New-ITGlueContact.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ITGlueContact
---

# New-ITGlueContact

## SYNOPSIS

Create a contact / Create a contact for a particular organization

## SYNTAX

### Create (Default)

```
New-ITGlueContact -Data <Object> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ByOrganization

```
New-ITGlueContact [-OrganizationId] <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ Create ] - The New-ITGlueContact cmdlet invokes the POST method of the /contacts endpoint (Create a contact)

Creates a contact under the organization specified in the organization_id parameter.
Returns the created object if successful.
Use the nested relationships route to add multiple contacts to an organization in bulk.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "contacts",
    "attributes": {
      "first-name": "Jackie",
      "last-name": "Tilds",
      "title": "Account Executive",
      "location-id": 795,
      "contact-emails": [
        {
          "value": "jackie@happyfrog.itglue.com",
          "primary": true,
          "label-name": "Work"
        }
      ],
      "contact-phones": [
        {
          "value": "3135552015",
          "extension": null,
          "primary": true,
          "label-name": "Work"
        },
        {
          "value": "3134325679",
          "extension": null,
          "primary": false,
          "label-name": "Home"
        }
      ]
    }
  }
}

To create multiple configurations, the JSON object will look something like:

{
  "data": [
    {
      "type": "contacts",
      "attributes": {...},
      "relationships": {...}
    },
    {
      "type": "contacts",
      "attributes": {...}
    }
  ]
}

Parameter set [ ByOrganization ] - The New-ITGlueContact cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/contacts endpoint (Create a contact for a particular organization)

Creates a contact under the organization specified in the organization_id parameter.
Returns the created object if successful.
Use the nested relationships route to add multiple contacts to an organization in bulk.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "contacts",
    "attributes": {
      "first-name": "Jackie",
      "last-name": "Tilds",
      "title": "Account Executive",
      "location-id": 795,
      "contact-emails": [
        {
          "value": "jackie@happyfrog.itglue.com",
          "primary": true,
          "label-name": "Work"
        }
      ],
      "contact-phones": [
        {
          "value": "3135552015",
          "extension": null,
          "primary": true,
          "label-name": "Work"
        },
        {
          "value": "3134325679",
          "extension": null,
          "primary": false,
          "label-name": "Home"
        }
      ]
    }
  }
}

To create multiple configurations, the JSON object will look something like:

{
  "data": [
    {
      "type": "contacts",
      "attributes": {...},
      "relationships": {...}
    },
    {
      "type": "contacts",
      "attributes": {...}
    }
  ]
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
New-ITGlueContact -Data @{} -WhatIf
```

Shows the POST request to the /contacts endpoint without sending it

### EXAMPLE 2

```powershell
New-ITGlueContact -OrganizationId 12345 -Data @{} -WhatIf
```

Shows the POST request to the /organizations/{organization_id}/relationships/contacts endpoint without sending it

## PARAMETERS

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
- type (string) - contacts
- attributes (object):
  - contact_type_id (integer)
  - first_name (string)
  - id (integer) - Required identifier for bulk updates
  - important (boolean)
  - last_name (string)
  - location_id (integer)
  - notes (string)
  - organization_id (integer) - Not required when using nested relationship routes
  - restricted (boolean)
  - title (string)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Create
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -OrganizationId

Only required for nested relationships route

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- organization_id
ParameterSets:
- Name: ByOrganization
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

Endpoint : POST /contacts
Endpoint : POST /organizations/{organization_id}/relationships/contacts


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Contacts/New-ITGlueContact.html)
