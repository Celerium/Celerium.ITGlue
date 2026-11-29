---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: PasswordFolders
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/New-ITGluePasswordFolder.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ITGluePasswordFolder
---

# New-ITGluePasswordFolder

## SYNOPSIS

Create a password folder for a particular organization

## SYNTAX

### __AllParameterSets

```
New-ITGluePasswordFolder [-OrganizationId] <long> [-Data <Object>] [-Name <string>] [-Restricted]
 [-Raw] [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-ITGluePasswordFolder cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/password_folders endpoint (Create a password folder for a particular organization)

Creates a new password folder under the organization specified in the ID parameter.
Returns the created object if successful.

The request body must contain a JSON object, for example:

{
  "data": {
    "type": "password-folders",
    "attributes": {
      "name": "Child Folder",
      "parent-id": 1,
      "restricted": false
    }
  }
}

To create multiple password folders, the JSON object will look something like:

{
  "data": [
    {
      "type": "password-folders",
      "attributes": {...}
    },
    {
      "type": "password-folders",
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
New-ITGluePasswordFolder -OrganizationId 12345 -Data @{} -WhatIf
```

Shows the POST request to the /organizations/{organization_id}/relationships/password_folders endpoint without sending it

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
- type (string) - password_folders
- attributes (object):
  - id (integer) - Required identifier for bulk updates
  - name (string)
  - organization_id (integer) - Not required when using nested relationship routes
  - parent_id (integer)
  - restricted (boolean)

```yaml
Type: System.Object
DefaultValue: ''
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

### -Name

The name of the password folder

Sets the name attribute of the request body when -Data is not used

```yaml
Type: System.String
DefaultValue: ''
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

### -OrganizationId

Only required for nested relationships route

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- organization_id
ParameterSets:
- Name: (All)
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

### -Restricted

Restricts the access to the password folder

Sets the restricted attribute of the request body when -Data is not used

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

Endpoint : POST /organizations/{organization_id}/relationships/password_folders


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/New-ITGluePasswordFolder.html)
