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
Get-ITGlueContact [-OrganizationId] <long> [-Id] <long> [-Include <string[]>] [-TrackView <bool>]
 [-VersionId <long>] [-Raw] [<CommonParameters>]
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
Get-ITGlueContact [-Id] <long> [-Include <string[]>] [-TrackView <bool>] [-VersionId <long>] [-Raw]
 [<CommonParameters>]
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

With "version_id", the contact and its emails and phones are returned as they were at that version, and "live-version" is false.
The version must be one of this contact's, and not its create version, or the response is a 404.
Integrations and sync data are always live.

"integrations.spanning" and "integrations.datto" are the contact's Spanning Backup and Datto SaaS Protection data, formatted as the IT Glue contact page renders them.
Like the rest of "integrations" they are returned by this endpoint only, not by the contacts list, and they are null unless the request includes "resource_fields".
Dates are in the requesting user's time zone.
"indicator" is the status word a status dot is drawn for, and is null on fields that have none.
A Spanning field's "group" is the backup it belongs to, null on the status row.
"columns" is the contact page table's header row; Compare Data uses "compare-columns", which adds "Last Backup Status".
Datto table rows are keyed by the entries of "compare-columns".

"contact" inside "it-glue", "office365" and "network-glue" is what that source holds for the contact on its own, with no fallback to another source: one column each of Compare Data.
A null or empty value means the source holds nothing.
"office365.entra" is null unless the Office 365 adapter syncs enhanced Azure AD data.
"office365.mailbox" is null unless the request includes "resource_fields", like "spanning" and "datto".
"tickets-count" is null when the user may not list tickets.

Every date under "integrations" is formatted as the IT Glue contact page renders it, so none of them need parsing.
The three "network-glue.active-directory" dates, like "spanning" and "datto", are in the requesting user's time zone; a request authenticated by API key has no user and so renders them in UTC.
The two "office365.entra" dates are the exception: they keep the offset Microsoft sent, which is UTC, and are never moved into the user's zone.
This matches the Rails page, which treats that block the same way.

Every email and phone, here and under "resolved-profile", carries "updated-at", "last-synced-at" and "adapter-name": the account's own name for the integration the value came from, "Network Glue" for one the directory holds, and null for one no integration syncs.
The logos are not repeated per value; the block that names the same integration carries them.
A contact's own row has both an "updated-at" and an "adapter-name" when an integration syncs it, so it is "adapter-name", not the pair of timestamps, that says where a value came from.
An integration that has let go of the record names nothing, as though the row were the contact's own.

"it-glue": {
  "contact": {
    "name": "Robert Storts",
    "title": "Director of IT",
    "emails": [
      {
        "value": "robert@happyfrog.itglue.com",
        "label": "Work Email",
        "updated-at": "2026-09-12T19:10:26.000Z",
        "last-synced-at": null,
        "adapter-name": null
      }
    ],
    "phones": [
      {
        "value": "4155552156",
        "formatted-value": "(415) 555-2156",
        "label": "Work Phone",
        "ext": null,
        "updated-at": "2026-09-12T19:10:26.000Z",
        "last-synced-at": null,
        "adapter-name": "Happy Frog ConnectWise"
      }
    ]
  }
},
"office365": {
  "adapter-name": "Happy Frog Microsoft 365",
  "logo": {
    "regular": "/developer/images/integration-logos/microsoft.png",
    "small": "/developer/images/integration-logos/microsoft-small.png"
  },
  "entra": { "status": "Active", "last-logon": "Oct 1, 2026", "last-password-change": "Aug 14, 2026" },
  "mailbox": { "usage": null, "aliases": [] },
  "contact": {
    "name": "Robert Storts",
    "title": "IT Director",
    "emails": [
      {
        "value": "robert@happyfrog.onmicrosoft.com",
        "label": "Email",
        "updated-at": null,
        "last-synced-at": "2026-09-28T08:00:00.000Z",
        "adapter-name": "Happy Frog Microsoft 365"
      }
    ],
    "phones": [
      {
        "value": "+14155552156",
        "formatted-value": "+1 (415) 555-2156",
        "label": "Mobile Phone",
        "ext": null,
        "updated-at": null,
        "last-synced-at": "2026-09-28T08:00:00.000Z",
        "adapter-name": "Happy Frog Microsoft 365"
      }
    ]
  }
},
"network-glue": {
  "active-directory": {
    "status": "Active",
    "last-logon": "Oct 1, 2026",
    "last-password-reset": "Aug 14, 2026",
    "password-expires": "Dec 30, 2026"
  },
  "contact": { "name": "Robert Storts", "title": null, "email": "rstorts@happyfrog.local", "phones": [] }
}

"synced-with-items", "adapter-capabilities" and "network-glue-sync" drive the Synced With header and sync panel, and are returned by this endpoint only.
Each item's "status" is "error", "disabled", "pull_pending" or "enabled", in that order of precedence.
"adapter-capabilities" says, per adapters resource id, which sync actions the signed-in user may use, with every condition the IT Glue sync panel checks already applied; the flags are false and "manage-url" (the Manage link into the integration) is null on API key requests.
All three blocks are null for My Glue users.
"sync-disabled" and "has-sync-data" are returned by the contacts list too.

"spanning": {
  "title": "Spanning Backup for Microsoft 365",
  "origin": "Microsoft 365",
  "fields": [
    { "name": "Spanning Status", "value": "Protected", "indicator": null, "group": null },
    { "name": "Mail Backup Status", "value": "Successful", "indicator": "successful", "group": "Mail Backup" },
    { "name": "Last Mail Backup", "value": "Aug 1, 2026 - 4:30 pm", "indicator": null, "group": "Mail Backup" },
    { "name": "Total Mail Size", "value": "8.4 GB", "indicator": null, "group": "Mail Backup" }
  ]
},
"datto": {
  "title": "Datto SaaS Protection Backup Information",
  "fields": [
    { "name": "Product Type", "value": "Microsoft 365", "indicator": null },
    { "name": "Protection Status", "value": "Protected", "indicator": "protected" },
    { "name": "Mail Backup Size", "value": "Not Applicable", "indicator": null }
  ],
  "table": {
    "name": "Backup Data By App",
    "columns": ["Microsoft 365 Service", "Last Backup Date"],
    "compare-columns": ["Microsoft 365 Service", "Last Backup Date", "Last Backup Status"],
    "rows": [
      {
        "Microsoft 365 Service": "Microsoft Exchange",
        "Last Backup Date": "Aug 1, 2026 - 4:30 pm",
        "Last Backup Status": "Protected"
      }
    ]
  }
}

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
      ],
      "sync-disabled": false,
      "has-sync-data": true,
      "synced-with-items": [
        {
          "id": 91,
          "name": "Spanning",
          "full-name": "Spanning Backup",
          "status": "enabled",
          "orphaned": false,
          "adapter-active": true,
          "last-pulled-at": "2026-09-28T09:00:00.000Z",
          "pending-push": false,
          "pushed": true,
          "logo": {
            "regular": "/developer/images/integration-logos/connect_wise.png",
            "small": "/developer/images/integration-logos/connect_wise-small.png"
          }
        },
        {
          "id": null,
          "name": "Network Glue",
          "status": "enabled",
          "logo": null
        }
      ],
      "adapter-capabilities": {
        "91": {
          "can-compare": true,
          "can-pull-single-resource": true,
          "can-toggle-sync": false,
          "manage-url": null
        }
      },
      "network-glue-sync": {
        "last-synced-at": "2026-09-28T08:00:00.000Z",
        "orphaned": false
      }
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

With "version_id", the contact and its emails and phones are returned as they were at that version, and "live-version" is false.
The version must be one of this contact's, and not its create version, or the response is a 404.
Integrations and sync data are always live.

"integrations.spanning" and "integrations.datto" are the contact's Spanning Backup and Datto SaaS Protection data, formatted as the IT Glue contact page renders them.
Like the rest of "integrations" they are returned by this endpoint only, not by the contacts list, and they are null unless the request includes "resource_fields".
Dates are in the requesting user's time zone.
"indicator" is the status word a status dot is drawn for, and is null on fields that have none.
A Spanning field's "group" is the backup it belongs to, null on the status row.
"columns" is the contact page table's header row; Compare Data uses "compare-columns", which adds "Last Backup Status".
Datto table rows are keyed by the entries of "compare-columns".

"contact" inside "it-glue", "office365" and "network-glue" is what that source holds for the contact on its own, with no fallback to another source: one column each of Compare Data.
A null or empty value means the source holds nothing.
"office365.entra" is null unless the Office 365 adapter syncs enhanced Azure AD data.
"office365.mailbox" is null unless the request includes "resource_fields", like "spanning" and "datto".
"tickets-count" is null when the user may not list tickets.

Every date under "integrations" is formatted as the IT Glue contact page renders it, so none of them need parsing.
The three "network-glue.active-directory" dates, like "spanning" and "datto", are in the requesting user's time zone; a request authenticated by API key has no user and so renders them in UTC.
The two "office365.entra" dates are the exception: they keep the offset Microsoft sent, which is UTC, and are never moved into the user's zone.
This matches the Rails page, which treats that block the same way.

Every email and phone, here and under "resolved-profile", carries "updated-at", "last-synced-at" and "adapter-name": the account's own name for the integration the value came from, "Network Glue" for one the directory holds, and null for one no integration syncs.
The logos are not repeated per value; the block that names the same integration carries them.
A contact's own row has both an "updated-at" and an "adapter-name" when an integration syncs it, so it is "adapter-name", not the pair of timestamps, that says where a value came from.
An integration that has let go of the record names nothing, as though the row were the contact's own.

"it-glue": {
  "contact": {
    "name": "Robert Storts",
    "title": "Director of IT",
    "emails": [
      {
        "value": "robert@happyfrog.itglue.com",
        "label": "Work Email",
        "updated-at": "2026-09-12T19:10:26.000Z",
        "last-synced-at": null,
        "adapter-name": null
      }
    ],
    "phones": [
      {
        "value": "4155552156",
        "formatted-value": "(415) 555-2156",
        "label": "Work Phone",
        "ext": null,
        "updated-at": "2026-09-12T19:10:26.000Z",
        "last-synced-at": null,
        "adapter-name": "Happy Frog ConnectWise"
      }
    ]
  }
},
"office365": {
  "adapter-name": "Happy Frog Microsoft 365",
  "logo": {
    "regular": "/developer/images/integration-logos/microsoft.png",
    "small": "/developer/images/integration-logos/microsoft-small.png"
  },
  "entra": { "status": "Active", "last-logon": "Oct 1, 2026", "last-password-change": "Aug 14, 2026" },
  "mailbox": { "usage": null, "aliases": [] },
  "contact": {
    "name": "Robert Storts",
    "title": "IT Director",
    "emails": [
      {
        "value": "robert@happyfrog.onmicrosoft.com",
        "label": "Email",
        "updated-at": null,
        "last-synced-at": "2026-09-28T08:00:00.000Z",
        "adapter-name": "Happy Frog Microsoft 365"
      }
    ],
    "phones": [
      {
        "value": "+14155552156",
        "formatted-value": "+1 (415) 555-2156",
        "label": "Mobile Phone",
        "ext": null,
        "updated-at": null,
        "last-synced-at": "2026-09-28T08:00:00.000Z",
        "adapter-name": "Happy Frog Microsoft 365"
      }
    ]
  }
},
"network-glue": {
  "active-directory": {
    "status": "Active",
    "last-logon": "Oct 1, 2026",
    "last-password-reset": "Aug 14, 2026",
    "password-expires": "Dec 30, 2026"
  },
  "contact": { "name": "Robert Storts", "title": null, "email": "rstorts@happyfrog.local", "phones": [] }
}

"synced-with-items", "adapter-capabilities" and "network-glue-sync" drive the Synced With header and sync panel, and are returned by this endpoint only.
Each item's "status" is "error", "disabled", "pull_pending" or "enabled", in that order of precedence.
"adapter-capabilities" says, per adapters resource id, which sync actions the signed-in user may use, with every condition the IT Glue sync panel checks already applied; the flags are false and "manage-url" (the Manage link into the integration) is null on API key requests.
All three blocks are null for My Glue users.
"sync-disabled" and "has-sync-data" are returned by the contacts list too.

"spanning": {
  "title": "Spanning Backup for Microsoft 365",
  "origin": "Microsoft 365",
  "fields": [
    { "name": "Spanning Status", "value": "Protected", "indicator": null, "group": null },
    { "name": "Mail Backup Status", "value": "Successful", "indicator": "successful", "group": "Mail Backup" },
    { "name": "Last Mail Backup", "value": "Aug 1, 2026 - 4:30 pm", "indicator": null, "group": "Mail Backup" },
    { "name": "Total Mail Size", "value": "8.4 GB", "indicator": null, "group": "Mail Backup" }
  ]
},
"datto": {
  "title": "Datto SaaS Protection Backup Information",
  "fields": [
    { "name": "Product Type", "value": "Microsoft 365", "indicator": null },
    { "name": "Protection Status", "value": "Protected", "indicator": "protected" },
    { "name": "Mail Backup Size", "value": "Not Applicable", "indicator": null }
  ],
  "table": {
    "name": "Backup Data By App",
    "columns": ["Microsoft 365 Service", "Last Backup Date"],
    "compare-columns": ["Microsoft 365 Service", "Last Backup Date", "Last Backup Status"],
    "rows": [
      {
        "Microsoft 365 Service": "Microsoft Exchange",
        "Last Backup Date": "Aug 1, 2026 - 4:30 pm",
        "Last Backup Status": "Protected"
      }
    ]
  }
}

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
      ],
      "sync-disabled": false,
      "has-sync-data": true,
      "synced-with-items": [
        {
          "id": 91,
          "name": "Spanning",
          "full-name": "Spanning Backup",
          "status": "enabled",
          "orphaned": false,
          "adapter-active": true,
          "last-pulled-at": "2026-09-28T09:00:00.000Z",
          "pending-push": false,
          "pushed": true,
          "logo": {
            "regular": "/developer/images/integration-logos/connect_wise.png",
            "small": "/developer/images/integration-logos/connect_wise-small.png"
          }
        },
        {
          "id": null,
          "name": "Network Glue",
          "status": "enabled",
          "logo": null
        }
      ],
      "adapter-capabilities": {
        "91": {
          "can-compare": true,
          "can-pull-single-resource": true,
          "can-toggle-sync": false,
          "manage-url": null
        }
      },
      "network-glue-sync": {
        "last-synced-at": "2026-09-28T08:00:00.000Z",
        "orphaned": false
      }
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

Allowed values: 'adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

Allowed values:
'adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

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

### -TrackView

defaults to 'true'.
'false' skips the viewed activity log, for a second call made by the same page

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases:
- track_view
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

### -VersionId

Set the contact's version ID to return the contact as it was at that version

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- version_id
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
