---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Organizations
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Organizations/Set-ITGlueOrganization.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ITGlueOrganization
---

# Set-ITGlueOrganization

## SYNOPSIS

Update multiple organizations / Update an organization

## SYNTAX

### BulkUpdate (Default)

```
Set-ITGlueOrganization -Data <Object> [-FilterCreatedAt <string>] [-FilterExcludeId <long>]
 [-FilterExcludeName <string>] [-FilterExcludeOrganizationStatusId <long>]
 [-FilterExcludeOrganizationTypeId <long>] [-FilterGroupId <long>] [-FilterId <long>]
 [-FilterMyGlueAccountId <long>] [-FilterName <string>] [-FilterOrganizationStatusId <long>]
 [-FilterOrganizationTypeId <long>] [-FilterPrimary <string>] [-FilterPsaId <string>]
 [-FilterPsaIntegrationType <string>] [-FilterUpdatedAt <string>] [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### ById

```
Set-ITGlueOrganization [-Id] <long> -Data <Object> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ BulkUpdate ] - The Set-ITGlueOrganization cmdlet invokes the PATCH method of the /organizations endpoint (Update multiple organizations)

Updates a list of organizations, also known as bulk updating.
Bulk updates using a nested relationships route are not supported.
Returns 422 Bad Request error if trying to update an externally synced record on attributes other than: alert, description, quick_notes, my_glue_account_id

The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource.
It will accept a partial representation of objects, as long as the required parameters are present.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON array with one or more objects:

{
  "data": [
    {
      "type": "organizations",
      "attributes": {
        "id": 28,
        "organization-status-id": 70
      }
    },
    {
      "type": "organizations",
      "attributes": {
        "id": 29,
        "organization-status-id": 70
      }
    }
  ]
}

Parameter set [ ById ] - The Set-ITGlueOrganization cmdlet invokes the PATCH method of the /organizations/{id} endpoint (Update an organization)

Updates the details of an existing organization.
Returns 422 Bad Request error if trying to update an externally synced record on attributes other than: alert, description, quick_notes, my_glue_account_id

A PATCH request does not require that the entire object resource with all of its attributes be enclosed.
Any attributes you don't specify will remain unchanged.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "organizations",
    "attributes": {
      "organization-type-id": 86,
      "organization-status-id": 68,
      "quick-notes": "Onboarding completed week of September 12",
      "short-name": "accfit"
    }
  }
}

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ITGlueOrganization -Data @{} -WhatIf
```

Shows the PATCH request to the /organizations endpoint without sending it

### EXAMPLE 2

```powershell
Set-ITGlueOrganization -Id 12345 -Data @{} -WhatIf
```

Shows the PATCH request to the /organizations/{id} endpoint without sending it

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
- type (string) - organizations
- attributes (object):
  - alert (string)
  - description (string)
  - id (integer) - Required identifier for bulk updates
  - name (string)
  - organization_status_id (integer)
  - organization_type_id (integer)
  - parent_id (integer)
  - quick_notes (string)
  - short_name (string)

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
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

### -FilterCreatedAt

The specified string must be a date range and comma-separated as 'start_date, end_date'.
The dates are UTC.
Use '*' for unspecified 'start_date' or 'end_date'.
Date ranges longer than a week may be disallowed for performance reasons.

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

### -FilterExcludeId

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

### -FilterExcludeName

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

### -FilterExcludeOrganizationStatusId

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

### -FilterExcludeOrganizationTypeId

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

### -FilterGroupId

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

### -FilterMyGlueAccountId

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

### -FilterName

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

### -FilterOrganizationStatusId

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

### -FilterOrganizationTypeId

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

### -FilterPrimary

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

### -FilterPsaId

Notes: This must be accompanied by the filter for psa_integration_type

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

### -FilterPsaIntegrationType

Notes: Comma separated values

Allowed values:
'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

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

### -FilterUpdatedAt

The specified string must be a date range and comma-separated as 'start_date, end_date'.
The dates are UTC.
Use '*' for unspecified 'start_date' or 'end_date'.
Date ranges longer than a week may be disallowed for performance reasons.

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

Endpoint : PATCH /organizations
Endpoint : PATCH /organizations/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Organizations/Set-ITGlueOrganization.html)
