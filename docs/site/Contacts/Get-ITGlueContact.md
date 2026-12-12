---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Contacts
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Contacts/Get-ITGlueContact.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueContact
---

# Get-ITGlueContact

## SYNOPSIS

List all contacts in your account / List all contacts for a particular organization / Retrieve a contact / Retrieve a contact for a particular organization

## SYNTAX

### List (Default)

```
Get-ITGlueContact [-FilterContactTypeId <long>] [-FilterFirstName <string>] [-FilterId <long>]
 [-FilterImportant <bool>] [-FilterLastName <string>] [-FilterOrganizationId <long>]
 [-FilterPrimaryEmail <string>] [-FilterPsaId <string>] [-FilterPsaIntegrationType <string>]
 [-FilterTitle <string>] [-Include <string[]>] [-PageNumber <long>] [-PageSize <long>]
 [-Sort <string[]>] [-AllResults] [-Raw] [<CommonParameters>]
```

### ByOrganizationById

```
Get-ITGlueContact [-OrganizationId] <long> [-Id] <long> [-Include <string[]>] [-Raw]
 [<CommonParameters>]
```

### ByOrganization

```
Get-ITGlueContact [-OrganizationId] <long> [-FilterContactTypeId <long>] [-FilterFirstName <string>]
 [-FilterId <long>] [-FilterImportant <bool>] [-FilterLastName <string>]
 [-FilterOrganizationId <long>] [-FilterPrimaryEmail <string>] [-FilterPsaId <string>]
 [-FilterPsaIntegrationType <string>] [-FilterTitle <string>] [-Include <string[]>]
 [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

### ById

```
Get-ITGlueContact [-Id] <long> [-Include <string[]>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueContact cmdlet invokes the GET method of the /contacts endpoint (List all contacts in your account)

Returns a list of contacts for all organizations or for a specified organization.

Example return value:

{
  "data": [
    {
      "id": "72",
      "type": "contacts",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "name": "Robert Storts",
        "first-name": "Robert",
        "last-name": "Storts",
        "title": "Director of IT",
        "contact-type-id": 24,
        "contact-type-name": "Approver",
        "location-id": null,
        "location-name": null,
        "important": null,
        "notes": null,
        "created-at": "2016-09-12T19:10:26.000Z",
        "updated-at": "2016-09-12T19:10:26.000Z",
        "contact-emails": [
          {
            "value": "robert@happyfrog.itglue.com",
            "primary": true,
            "label-name": "Work"
          }
        ],
        "contact-phones": [
          {
            "value": "4155552156",
            "extension": null,
            "primary": true,
            "label-name": "Work",
            "label-type": "phone",
            "formatted-value": "(415) 555-2156"
          },
          {
            "value": "8134890123",
            "extension": null,
            "primary": false,
            "label-name": "Cell",
            "label-type": "phone",
            "formatted-value": "(813) 489-0123"
          }
        ]
      }
    },
    {
      "id": "73",
      "type": "contacts",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "name": "John Morgan",
        "first-name": "John",
        "last-name": "Morgan",
        "title": "VP Operations",
        "contact-type-id": 24,
        "contact-type-name": "Approver",
        "location-id": null,
        "location-name": null,
        "important": true,
        "notes": null,
        "created-at": "2016-09-12T19:10:26.000Z",
        "updated-at": "2016-09-12T19:10:26.000Z",
        "contact-emails": [
          {
            "value": "john.morgan@happyfrog.itglue.com",
            "primary": true,
            "label-name": "Work"
          },
          {
            "value": "john@home.com",
            "primary": false,
            "label-name": "Home"
          }
        ],
        "contact-phones": [
          {
            "value": "4155557673",
            "extension": null,
            "primary": true,
            "label-name": "Work",
            "label-type": "phone",
            "formatted-value": "(415) 555-7673"
          }
        ]
      }
    }
  ]
}

Parameter set [ ByOrganization ] - The Get-ITGlueContact cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/contacts endpoint (List all contacts for a particular organization)

Returns a list of contacts for all organizations or for a specified organization.

Example return value:

{
  "data": [
    {
      "id": "72",
      "type": "contacts",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "name": "Robert Storts",
        "first-name": "Robert",
        "last-name": "Storts",
        "title": "Director of IT",
        "contact-type-id": 24,
        "contact-type-name": "Approver",
        "location-id": null,
        "location-name": null,
        "important": null,
        "notes": null,
        "created-at": "2016-09-12T19:10:26.000Z",
        "updated-at": "2016-09-12T19:10:26.000Z",
        "contact-emails": [
          {
            "value": "robert@happyfrog.itglue.com",
            "primary": true,
            "label-name": "Work"
          }
        ],
        "contact-phones": [
          {
            "value": "4155552156",
            "extension": null,
            "primary": true,
            "label-name": "Work",
            "label-type": "phone",
            "formatted-value": "(415) 555-2156"
          },
          {
            "value": "8134890123",
            "extension": null,
            "primary": false,
            "label-name": "Cell",
            "label-type": "phone",
            "formatted-value": "(813) 489-0123"
          }
        ]
      }
    },
    {
      "id": "73",
      "type": "contacts",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "name": "John Morgan",
        "first-name": "John",
        "last-name": "Morgan",
        "title": "VP Operations",
        "contact-type-id": 24,
        "contact-type-name": "Approver",
        "location-id": null,
        "location-name": null,
        "important": true,
        "notes": null,
        "created-at": "2016-09-12T19:10:26.000Z",
        "updated-at": "2016-09-12T19:10:26.000Z",
        "contact-emails": [
          {
            "value": "john.morgan@happyfrog.itglue.com",
            "primary": true,
            "label-name": "Work"
          },
          {
            "value": "john@home.com",
            "primary": false,
            "label-name": "Home"
          }
        ],
        "contact-phones": [
          {
            "value": "4155557673",
            "extension": null,
            "primary": true,
            "label-name": "Work",
            "label-type": "phone",
            "formatted-value": "(415) 555-7673"
          }
        ]
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueContact cmdlet invokes the GET method of the /contacts/{id} endpoint (Retrieve a contact)

Returns the details of an existing contact.

Example return value:

{
  "data": {
    "id": "72",
    "type": "contacts",
    "attributes": {
      "organization-id": 2,
      "organization-name": "Happy Frog",
      "name": "Robert Storts",
      "first-name": "Robert",
      "last-name": "Storts",
      "title": "Director of IT",
      "contact-type-id": 24,
      "contact-type-name": "Approver",
      "location-id": null,
      "location-name": null,
      "important": null,
      "notes": null,
      "created-at": "2016-09-12T19:10:26.000Z",
      "updated-at": "2016-09-12T19:10:26.000Z",
      "contact-emails": [
        {
          "value": "robert@happyfrog.itglue.com",
          "primary": true,
          "label-name": "Work"
        }
      ],
      "contact-phones": [
        {
          "value": "4155552156",
          "extension": null,
          "primary": true,
          "label-name": "Work",
          "label-type": "phone",
          "formatted-value": "(415) 555-2156"
        },
        {
          "value": "8134890123",
          "extension": null,
          "primary": false,
          "label-name": "Cell",
          "label-type": "phone",
          "formatted-value": "(813) 489-0123"
        }
      ]
    },
    "relationships": {
      "attachments": {
        "data": [
          {
            "id": "1",
            "type": "attachments"
          }
        ]
      }
    },
    "included": [
      {
        "id": "1",
        "type": "attachments",
        "attributes": {
          "name": "xxx.txt",
          "attachment-file-name": "xxx.txt",
          "attachment-content-type": "text/x-ruby-script",
          "attachment-file-size": 314368,
          "ext": "txt",
          "viewable": true,
          "download-url": "/download/url",
          "created-at": "2018-03-01T23:14:18.000Z",
          "updated-at": "2018-03-01T23:14:18.000Z"
        }
      }
    ]
  }
}

Parameter set [ ByOrganizationById ] - The Get-ITGlueContact cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Retrieve a contact for a particular organization)

Returns the details of an existing contact.

Example return value:

{
  "data": {
    "id": "72",
    "type": "contacts",
    "attributes": {
      "organization-id": 2,
      "organization-name": "Happy Frog",
      "name": "Robert Storts",
      "first-name": "Robert",
      "last-name": "Storts",
      "title": "Director of IT",
      "contact-type-id": 24,
      "contact-type-name": "Approver",
      "location-id": null,
      "location-name": null,
      "important": null,
      "notes": null,
      "created-at": "2016-09-12T19:10:26.000Z",
      "updated-at": "2016-09-12T19:10:26.000Z",
      "contact-emails": [
        {
          "value": "robert@happyfrog.itglue.com",
          "primary": true,
          "label-name": "Work"
        }
      ],
      "contact-phones": [
        {
          "value": "4155552156",
          "extension": null,
          "primary": true,
          "label-name": "Work",
          "label-type": "phone",
          "formatted-value": "(415) 555-2156"
        },
        {
          "value": "8134890123",
          "extension": null,
          "primary": false,
          "label-name": "Cell",
          "label-type": "phone",
          "formatted-value": "(813) 489-0123"
        }
      ]
    },
    "relationships": {
      "attachments": {
        "data": [
          {
            "id": "1",
            "type": "attachments"
          }
        ]
      }
    },
    "included": [
      {
        "id": "1",
        "type": "attachments",
        "attributes": {
          "name": "xxx.txt",
          "attachment-file-name": "xxx.txt",
          "attachment-content-type": "text/x-ruby-script",
          "attachment-file-size": 314368,
          "ext": "txt",
          "viewable": true,
          "download-url": "/download/url",
          "created-at": "2018-03-01T23:14:18.000Z",
          "updated-at": "2018-03-01T23:14:18.000Z"
        }
      }
    ]
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueContact
```

Returns the result of the /contacts endpoint

### EXAMPLE 2

```powershell
Get-ITGlueContact -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /contacts endpoint

### EXAMPLE 3

```powershell
Get-ITGlueContact -AllResults
```

Returns every item from the /contacts endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueContact -OrganizationId 12345
```

Returns the result of the /organizations/{organization_id}/relationships/contacts endpoint

### EXAMPLE 5

```powershell
Get-ITGlueContact -OrganizationId 12345 -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /organizations/{organization_id}/relationships/contacts endpoint

### EXAMPLE 6

```powershell
Get-ITGlueContact -OrganizationId 12345 -AllResults
```

Returns every item from the /organizations/{organization_id}/relationships/contacts endpoint by requesting every page of the results

### EXAMPLE 7

```powershell
Get-ITGlueContact -Id 12345
```

Returns the result of the /contacts/{id} endpoint

### EXAMPLE 8

```powershell
Get-ITGlueContact -OrganizationId 12345 -Id 12345
```

Returns the result of the /organizations/{organization_id}/relationships/contacts/{id} endpoint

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
- Name: ByOrganization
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

### -FilterContactTypeId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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

### -FilterFirstName

Notes: Comma separated values

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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
- Name: ByOrganization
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

### -FilterImportant

Notes: Comma separated values

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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

### -FilterLastName

Notes: Comma separated values

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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

### -FilterOrganizationId

Notes: Comma separated values

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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

### -FilterPrimaryEmail

Notes: Comma separated values

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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

### -FilterPsaId

Notes: This must be accompanied by the filter for psa_integration_type

Notes: Comma separated values

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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
- Name: ByOrganization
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

### -FilterTitle

Notes: Comma separated values

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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

### -Include

Notes: Comma separated values

Allowed values: 'adapters_resources', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

Allowed values:
'adapters_resources', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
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
- Name: ByOrganization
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

### -OrganizationId

Only required for nested relationships route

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

### -PageNumber

Defines the page number to return

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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
- Name: ByOrganization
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

Allowed values: 'first_name', 'last_name', 'id', 'created_at', 'updated_at'

Allowed values:
'first_name', '-first_name', 'last_name', '-last_name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByOrganization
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

Endpoint : GET /contacts
Endpoint : GET /organizations/{organization_id}/relationships/contacts
Endpoint : GET /contacts/{id}
Endpoint : GET /organizations/{organization_id}/relationships/contacts/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Contacts/Get-ITGlueContact.html)
