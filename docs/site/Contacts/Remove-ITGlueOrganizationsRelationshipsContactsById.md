---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Contacts
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueOrganizationsRelationshipsContactsById.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ITGlueOrganizationsRelationshipsContactsById
---

# Remove-ITGlueOrganizationsRelationshipsContactsById

## SYNOPSIS

Delete a contact for a particular organization

## SYNTAX

### __AllParameterSets

```
Remove-ITGlueOrganizationsRelationshipsContactsById [-OrganizationId] <long> [-Id] <long> [-Raw]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ITGlueOrganizationsRelationshipsContactsById cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Delete a contact for a particular organization)

Destroys a single contact by its ID.
Returns a 204 status code if successful, with no body - unlike DELETE /api/contacts below, which deletes several and returns them.
The contact's own emails, phones, attachments, passwords, tags, related items and verification requests go with it.
Configurations keep their rows and have contact_id nulled by a background job, so a configuration that referenced the contact is not deleted.

This is a write function.
It changes data in ITGlue.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ITGlueOrganizationsRelationshipsContactsById -OrganizationId 12345 -Id 12345 -WhatIf
```

Shows the DELETE request to the /organizations/{organization_id}/relationships/contacts/{id} endpoint without sending it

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

### -Id

Defines the ID of the item

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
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

Endpoint : DELETE /organizations/{organization_id}/relationships/contacts/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueOrganizationsRelationshipsContactsById.html)
