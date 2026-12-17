function Get-ITGlueContact {
<#
    .SYNOPSIS
        List all contacts in your account / List all contacts for a particular organization / Retrieve a contact / Retrieve a contact for a particular organization

    .DESCRIPTION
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

        With "version_id", the contact and its emails and phones are returned as they were at that version, and "live-version" is false. The version must be one of this contact's, and not its create version, or the response is a 404. Integrations and sync data are always live.

        "integrations.spanning" and "integrations.datto" are the contact's Spanning Backup and Datto SaaS Protection data, formatted as the IT Glue contact page renders them. Like the rest of "integrations" they are returned by this endpoint only, not by the contacts list, and they are null unless the request includes "resource_fields". Dates are in the requesting user's time zone. "indicator" is the status word a status dot is drawn for, and is null on fields that have none. A Spanning field's "group" is the backup it belongs to, null on the status row. "columns" is the contact page table's header row; Compare Data uses "compare-columns", which adds "Last Backup Status". Datto table rows are keyed by the entries of "compare-columns".

        "contact" inside "it-glue", "office365" and "network-glue" is what that source holds for the contact on its own, with no fallback to another source: one column each of Compare Data. A null or empty value means the source holds nothing. "office365.entra" is null unless the Office 365 adapter syncs enhanced Azure AD data. "office365.mailbox" is null unless the request includes "resource_fields", like "spanning" and "datto". "tickets-count" is null when the user may not list tickets.

        Every date under "integrations" is formatted as the IT Glue contact page renders it, so none of them need parsing. The three "network-glue.active-directory" dates, like "spanning" and "datto", are in the requesting user's time zone; a request authenticated by API key has no user and so renders them in UTC. The two "office365.entra" dates are the exception: they keep the offset Microsoft sent, which is UTC, and are never moved into the user's zone. This matches the Rails page, which treats that block the same way.

        Every email and phone, here and under "resolved-profile", carries "updated-at", "last-synced-at" and "adapter-name": the account's own name for the integration the value came from, "Network Glue" for one the directory holds, and null for one no integration syncs. The logos are not repeated per value; the block that names the same integration carries them. A contact's own row has both an "updated-at" and an "adapter-name" when an integration syncs it, so it is "adapter-name", not the pair of timestamps, that says where a value came from. An integration that has let go of the record names nothing, as though the row were the contact's own.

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

        "synced-with-items", "adapter-capabilities" and "network-glue-sync" drive the Synced With header and sync panel, and are returned by this endpoint only. Each item's "status" is "error", "disabled", "pull_pending" or "enabled", in that order of precedence. "adapter-capabilities" says, per adapters resource id, which sync actions the signed-in user may use, with every condition the IT Glue sync panel checks already applied; the flags are false and "manage-url" (the Manage link into the integration) is null on API key requests. All three blocks are null for My Glue users. "sync-disabled" and "has-sync-data" are returned by the contacts list too.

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

        With "version_id", the contact and its emails and phones are returned as they were at that version, and "live-version" is false. The version must be one of this contact's, and not its create version, or the response is a 404. Integrations and sync data are always live.

        "integrations.spanning" and "integrations.datto" are the contact's Spanning Backup and Datto SaaS Protection data, formatted as the IT Glue contact page renders them. Like the rest of "integrations" they are returned by this endpoint only, not by the contacts list, and they are null unless the request includes "resource_fields". Dates are in the requesting user's time zone. "indicator" is the status word a status dot is drawn for, and is null on fields that have none. A Spanning field's "group" is the backup it belongs to, null on the status row. "columns" is the contact page table's header row; Compare Data uses "compare-columns", which adds "Last Backup Status". Datto table rows are keyed by the entries of "compare-columns".

        "contact" inside "it-glue", "office365" and "network-glue" is what that source holds for the contact on its own, with no fallback to another source: one column each of Compare Data. A null or empty value means the source holds nothing. "office365.entra" is null unless the Office 365 adapter syncs enhanced Azure AD data. "office365.mailbox" is null unless the request includes "resource_fields", like "spanning" and "datto". "tickets-count" is null when the user may not list tickets.

        Every date under "integrations" is formatted as the IT Glue contact page renders it, so none of them need parsing. The three "network-glue.active-directory" dates, like "spanning" and "datto", are in the requesting user's time zone; a request authenticated by API key has no user and so renders them in UTC. The two "office365.entra" dates are the exception: they keep the offset Microsoft sent, which is UTC, and are never moved into the user's zone. This matches the Rails page, which treats that block the same way.

        Every email and phone, here and under "resolved-profile", carries "updated-at", "last-synced-at" and "adapter-name": the account's own name for the integration the value came from, "Network Glue" for one the directory holds, and null for one no integration syncs. The logos are not repeated per value; the block that names the same integration carries them. A contact's own row has both an "updated-at" and an "adapter-name" when an integration syncs it, so it is "adapter-name", not the pair of timestamps, that says where a value came from. An integration that has let go of the record names nothing, as though the row were the contact's own.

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

        "synced-with-items", "adapter-capabilities" and "network-glue-sync" drive the Synced With header and sync panel, and are returned by this endpoint only. Each item's "status" is "error", "disabled", "pull_pending" or "enabled", in that order of precedence. "adapter-capabilities" says, per adapters resource id, which sync actions the signed-in user may use, with every condition the IT Glue sync panel checks already applied; the flags are false and "manage-url" (the Manage link into the integration) is null on API key requests. All three blocks are null for My Glue users. "sync-disabled" and "has-sync-data" are returned by the contacts list too.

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

    .PARAMETER FilterContactTypeId
        Notes: Comma separated values

    .PARAMETER FilterFirstName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterImportant
        Notes: Comma separated values

    .PARAMETER FilterLastName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPrimaryEmail
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterTitle
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'first_name', 'last_name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'first_name', '-first_name', 'last_name', '-last_name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER TrackView
        defaults to 'true'. 'false' skips the viewed activity log, for a second call made by the same page

    .PARAMETER VersionId
        Set the contact's version ID to return the contact as it was at that version

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueContact

        Returns the result of the /contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -AllResults

        Returns every item from the /contacts endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/contacts endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueContact -Id 12345

        Returns the result of the /contacts/{id} endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/contacts/{id} endpoint

    .NOTES
        Endpoint : GET /contacts
        Endpoint : GET /organizations/{organization_id}/relationships/contacts
        Endpoint : GET /contacts/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Get-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterFirstName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterImportant,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterLastName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPrimaryEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterTitle,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('first_name', '-first_name', 'last_name', '-last_name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('track_view')]
        [bool]$TrackView,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('version_id')]
        [int64]$VersionId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id' -NameMap @{ 'TrackView' = 'track_view'; 'VersionId' = 'version_id' }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'TrackView' = 'track_view'; 'VersionId' = 'version_id' }
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
