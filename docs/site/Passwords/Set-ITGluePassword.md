---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Passwords
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Passwords/Set-ITGluePassword.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ITGluePassword
---

# Set-ITGluePassword

## SYNOPSIS

Update multiple passwords / Update a password / Update a password for a particular organization

## SYNTAX

### BulkUpdate (Default)

```
Set-ITGluePassword -Data <Object> [-CopilotSmartAssist <bool>] [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### ByOrganizationById

```
Set-ITGluePassword [-OrganizationId] <long> [-Id] <long> -Data <Object> [-ShowPassword <bool>]
 [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ById

```
Set-ITGluePassword [-Id] <long> -Data <Object> [-ShowPassword <bool>] [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ BulkUpdate ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /passwords endpoint (Update multiple passwords)

Updates a list of passwords, also known as bulk updating.
Bulk updates using a nested relationships route are not supported.

The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource.
It will accept a partial representation of objects, as long as the required parameters are present.
Any attributes you don't specify will remain unchanged.

When Copilot Smart Assist triggers this endpoint, prefer calling 'PATCH /api/v1/copilot_smart_assist/passwords', which automatically routes to this action and applies the appropriate logging context.
Legacy clients can keep using '/api/passwords' and include 'copilot_smart_assist=true' alongside the data payload to ensure activity logs and metrics are attributed to Copilot Smart Assist.
Standard bulk updates can omit this flag.

The request body must contain a JSON array with one or more objects, for example:

{
  "data": [
    {
      "type": "passwords",
      "attributes": {...}
    },
    {
      "type": "passwords",
      "attributes": {...}
    }
  ]
}

Parameter set [ ById ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /passwords/{id} endpoint (Update a password)

Updates the details of an existing password.

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "passwords",
    "name": "Meraki Dashboard Administrator Login"
  }
}

Parameter set [ ByOrganizationById ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/passwords/{id} endpoint (Update a password for a particular organization)

Updates the details of an existing password.

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "passwords",
    "name": "Meraki Dashboard Administrator Login"
  }
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ITGluePassword -Data @{} -WhatIf
```

Shows the PATCH request to the /passwords endpoint without sending it

### EXAMPLE 2

```powershell
Set-ITGluePassword -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /passwords/{id} endpoint without sending it

### EXAMPLE 3

```powershell
Set-ITGluePassword -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /organizations/{organization_id}/relationships/passwords/{id} endpoint without sending it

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

### -CopilotSmartAssist

Set to true for Copilot Smart Assist initiated bulk updates so activity logs reflect that context.

May also be sent at the JSON body root.

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases:
- copilot_smart_assist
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

### -Data

Defines the data of the JSON:API request body.
Accepts a hashtable, an object, or a JSON string

The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }.
An object with a single data property & a JSON string are sent as is

Body properties:
- type (string) - passwords
- attributes (object):
  - archived (boolean)
  - autofill_selectors (string) - Used for identification of fields for password autofill
  - generated_password_type (string) - This value indicates if the user is using the complex password feature, and if the password is complex or pronounceable.
  - id (integer) - Required identifier for bulk updates
  - is_live (boolean) - Used for understanding - is this a live version of the password or not.
  - name (string)
  - notes (string)
  - organization_id (integer) - Not required when using nested relationship routes
  - otp_secret (string) - One Time Password secret
  - password (string)
  - password_category_id (integer)
  - password_updated_at (string) - Date the password last changed
  - restricted (boolean)
  - shareable (boolean) - Indicates if password is can be shared with Secure Password Sharing feature.
  - url (string)
  - username (string)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganizationById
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

### -Id

Defines the ID of the item

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganizationById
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

### -OrganizationId

Only required for nested relationships route

Notes: Must be a valid Organization Id in your Account

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- organization_id
ParameterSets:
- Name: ByOrganizationById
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

### -ShowPassword

defaults to 'false', Can be set to 'true' to return the password

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases:
- show_password
ParameterSets:
- Name: ByOrganizationById
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: ById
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

Endpoint : PATCH /passwords
Endpoint : PATCH /passwords/{id}
Endpoint : PATCH /organizations/{organization_id}/relationships/passwords/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Passwords/Set-ITGluePassword.html)
