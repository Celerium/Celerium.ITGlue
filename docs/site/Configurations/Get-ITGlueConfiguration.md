---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: Configurations
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/Configurations/Get-ITGlueConfiguration.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueConfiguration
---

# Get-ITGlueConfiguration

## SYNOPSIS

List all configurations in your account / List all configurations for a particular organization / Retrieve a configuration / Retrieve a configuration for a particular organization

## SYNTAX

### List (Default)

```
Get-ITGlueConfiguration [-FilterArchived <bool>] [-FilterAssetTag <string>]
 [-FilterConfigurationStatusId <long>] [-FilterConfigurationTypeId <long>] [-FilterContactId <long>]
 [-FilterId <long>] [-FilterMacAddress <string>] [-FilterName <string>]
 [-FilterOrganizationId <long>] [-FilterPsaId <string>] [-FilterPsaIntegrationType <string>]
 [-FilterRmmId <string>] [-FilterRmmIntegrationType <string>] [-FilterSerialNumber <string>]
 [-Include <string[]>] [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>] [-AllResults]
 [-Raw] [<CommonParameters>]
```

### ByOrganizationById

```
Get-ITGlueConfiguration [-OrganizationId] <long> [-Id] <long> [-Include <string[]>] [-Raw]
 [<CommonParameters>]
```

### ByOrganization

```
Get-ITGlueConfiguration [-OrganizationId] <long> [-FilterArchived <bool>] [-FilterAssetTag <string>]
 [-FilterConfigurationStatusId <long>] [-FilterConfigurationTypeId <long>] [-FilterContactId <long>]
 [-FilterId <long>] [-FilterMacAddress <string>] [-FilterName <string>]
 [-FilterOrganizationId <long>] [-FilterPsaId <string>] [-FilterPsaIntegrationType <string>]
 [-FilterRmmId <string>] [-FilterRmmIntegrationType <string>] [-FilterSerialNumber <string>]
 [-Include <string[]>] [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>] [-AllResults]
 [-Raw] [<CommonParameters>]
```

### ById

```
Get-ITGlueConfiguration [-Id] <long> [-Include <string[]>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /configurations endpoint (List all configurations in your account)

Returns a list of configurations for all organizations or for a specified organization.

Example return value with the 'configuration_interfaces' parameter included:

{
  "data": [
    {
      "id": "455",
      "type": "configurations",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "resource-url": "https://mycompany.itglue.com/2/configurations/455",
        "name": "HF-SF-CJ452JK",
        "hostname": "HFSFCJ452JK",
        "primary-ip": "10.10.2.231",
        "mac-address": "18-5E-0F-ED-99-9J",
        "serial-number": "C03R3LT7THV8",
        "asset-tag": "BP6549",
        "position": null,
        "installed-by": null,
        "purchased-by": null,
        "notes": null,
        "operating-system-notes": null,
        "warranty-expires-at": "2018-05-05",
        "mitp-device-expiration-date": "2025-06-30",
        "mitp-end-of-life-date": "2026-12-31",
        "installed-at": "2010-05-20",
        "purchased-at": "2010-05-05",
        "created-at": "2016-09-14T18:15:28.000Z",
        "updated-at": "2016-09-29T20:55:16.000Z",
        "organization-short-name": "happy",
        "configuration-type-id": 65,
        "configuration-type-name": "Managed Server",
        "configuration-type-kind": "server",
        "configuration-status-id": 29,
        "configuration-status-name": "Active",
        "manufacturer-id": 60,
        "manufacturer-name": "Dell",
        "model-id": 3,
        "model-name": "Latitude E7470",
        "operating-system-id": 4,
        "operating-system-name": "Windows 10",
        "location-id": null,
        "location-name": null,
        "archived": false
      },
      "relationships": {
        "configuration-interfaces": {
          "data": [
            {
              "id": "68",
              "type": "configuration-interfaces"
            },
            {
              "id": "78",
              "type": "configuration-interfaces"
            }
          ]
        }
      }
    },
    {
      "id": "456",
      "type": "configurations",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "resource-url": "https://mycompany.itglue.com/2/configurations/456",
        "name": "HF-DET-SW01",
        "hostname": null,
        "primary-ip": "10.10.2.254",
        "mac-address": null,
        "serial-number": "FR554H",
        "asset-tag": "3e23e",
        "position": null,
        "installed-by": null,
        "purchased-by": null,
        "notes": null,
        "operating-system-notes": null,
        "warranty-expires-at": "2018-02-27",
        "mitp-device-expiration-date": null,
        "mitp-end-of-life-date": null,
        "installed-at": null,
        "purchased-at": null,
        "created-at": "2017-02-14T12:13:24.000Z",
        "updated-at": "2016-04-19T10:31:16.000Z",
        "organization-short-name": "happy",
        "configuration-type-id": 42,
        "configuration-type-name": "Switch",
        "configuration-type-kind": "switch",
        "configuration-status-id": 29,
        "configuration-status-name": "Active",
        "manufacturer-id": null,
        "manufacturer-name": null,
        "model-id": null,
        "model-name": null,
        "operating-system-id": null,
        "operating-system-name": null,
        "location-id": null,
        "location-name": null,
        "archived": true
      },
      "relationships": {
        "configuration-interfaces": {
          "data": [
            {
              "id": "115",
              "type": "configuration-interfaces"
            },
            {
              "id": "116",
              "type": "configuration-interfaces"
            }
          ]
        }
      }
    }
  ]
}

Parameter set [ ByOrganization ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/configurations endpoint (List all configurations for a particular organization)

Returns a list of configurations for all organizations or for a specified organization.

Example return value with the 'configuration_interfaces' parameter included:

{
  "data": [
    {
      "id": "455",
      "type": "configurations",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "resource-url": "https://mycompany.itglue.com/2/configurations/455",
        "name": "HF-SF-CJ452JK",
        "hostname": "HFSFCJ452JK",
        "primary-ip": "10.10.2.231",
        "mac-address": "18-5E-0F-ED-99-9J",
        "serial-number": "C03R3LT7THV8",
        "asset-tag": "BP6549",
        "position": null,
        "installed-by": null,
        "purchased-by": null,
        "notes": null,
        "operating-system-notes": null,
        "warranty-expires-at": "2018-05-05",
        "mitp-device-expiration-date": "2025-06-30",
        "mitp-end-of-life-date": "2026-12-31",
        "installed-at": "2010-05-20",
        "purchased-at": "2010-05-05",
        "created-at": "2016-09-14T18:15:28.000Z",
        "updated-at": "2016-09-29T20:55:16.000Z",
        "organization-short-name": "happy",
        "configuration-type-id": 65,
        "configuration-type-name": "Managed Server",
        "configuration-type-kind": "server",
        "configuration-status-id": 29,
        "configuration-status-name": "Active",
        "manufacturer-id": 60,
        "manufacturer-name": "Dell",
        "model-id": 3,
        "model-name": "Latitude E7470",
        "operating-system-id": 4,
        "operating-system-name": "Windows 10",
        "location-id": null,
        "location-name": null,
        "archived": false
      },
      "relationships": {
        "configuration-interfaces": {
          "data": [
            {
              "id": "68",
              "type": "configuration-interfaces"
            },
            {
              "id": "78",
              "type": "configuration-interfaces"
            }
          ]
        }
      }
    },
    {
      "id": "456",
      "type": "configurations",
      "attributes": {
        "organization-id": 2,
        "organization-name": "Happy Frog",
        "resource-url": "https://mycompany.itglue.com/2/configurations/456",
        "name": "HF-DET-SW01",
        "hostname": null,
        "primary-ip": "10.10.2.254",
        "mac-address": null,
        "serial-number": "FR554H",
        "asset-tag": "3e23e",
        "position": null,
        "installed-by": null,
        "purchased-by": null,
        "notes": null,
        "operating-system-notes": null,
        "warranty-expires-at": "2018-02-27",
        "mitp-device-expiration-date": null,
        "mitp-end-of-life-date": null,
        "installed-at": null,
        "purchased-at": null,
        "created-at": "2017-02-14T12:13:24.000Z",
        "updated-at": "2016-04-19T10:31:16.000Z",
        "organization-short-name": "happy",
        "configuration-type-id": 42,
        "configuration-type-name": "Switch",
        "configuration-type-kind": "switch",
        "configuration-status-id": 29,
        "configuration-status-name": "Active",
        "manufacturer-id": null,
        "manufacturer-name": null,
        "model-id": null,
        "model-name": null,
        "operating-system-id": null,
        "operating-system-name": null,
        "location-id": null,
        "location-name": null,
        "archived": true
      },
      "relationships": {
        "configuration-interfaces": {
          "data": [
            {
              "id": "115",
              "type": "configuration-interfaces"
            },
            {
              "id": "116",
              "type": "configuration-interfaces"
            }
          ]
        }
      }
    }
  ]
}

Parameter set [ ById ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /configurations/{id} endpoint (Retrieve a configuration)

Returns the details of an existing configuration.

The following example demonstrates a return value for a request with the 'rmm_records', 'configuration_interfaces', and 'attachments' parameters included:

{
  "data": {
    "id": "455",
    "type": "configurations",
    "attributes": {
      "organization-id": 2,
      "organization-name": "Happy Frog",
      "resource-url": "https://mycompany.itglue.com/2/configurations/455",
      "name": "HF-SF-CJ452JK",
      "hostname": "HFSFCJ452JK",
      "primary-ip": "10.10.2.231",
      "mac-address": "18-5E-0F-ED-99-9J",
      "serial-number": "C03R3LT7THV8",
      "asset-tag": "BP6549",
      "position": null,
      "installed-by": null,
      "purchased-by": null,
      "notes": null,
      "operating-system-notes": null,
      "warranty-expires-at": "2018-05-05",
      "mitp-device-expiration-date": "2025-06-30",
      "mitp-end-of-life-date": "2026-12-31",
      "installed-at": "2010-05-20",
      "purchased-at": "2010-05-05",
      "created-at": "2016-09-14T18:15:28.000Z",
      "updated-at": "2016-09-29T20:55:16.000Z",
      "organization-short-name": "happy",
      "configuration-type-id": 65,
      "configuration-type-name": "Managed Server",
      "configuration-type-kind": "server",
      "configuration-status-id": 29,
      "configuration-status-name": "Active",
      "manufacturer-id": 60,
      "manufacturer-name": "Dell",
      "model-id": 3,
      "model-name": "Latitude E7470",
      "operating-system-id": 4,
      "operating-system-name": "Windows 10",
      "location-id": null,
      "location-name": null,
      "archived": true
    },
    "relationships": {
      "attachments": {
        "data": [
          {
            "id": "11296",
            "type": "attachments"
          }
        ]
      },
      "configuration-interfaces": {
        "data": [
          {
            "id": "68",
            "type": "configuration-interfaces"
          },
          {
            "id": "78",
            "type": "configuration-interfaces"
          }
        ],
        "rmm-records": {
          "data": [
            {
              "id": "1",
              "type": "rmm-records"
            }
          ]
        }
      }
    },
    "included": [
      {
        "id": "11296",
        "type": "attachments",
        "attributes": {
          "name": "HP_MSA_2040_Storage_Quickspecs.pdf",
          "attachment-file-name": "HP_MSA_2040_Storage_Quickspecs.pdf",
          "attachment-content-type": "application/pdf",
          "attachment-file-size": 314368,
          "ext": "pdf",
          "viewable": false,
          "download-url": "http://example.com/attachments/11296",
          "created-at": "2018-03-01T23:14:18.000Z",
          "updated-at": "2018-03-01T23:14:18.000Z"
        }
      },
      {
        "id": "1",
        "type": "rmm-records",
        "attributes": {
          "name": "HF-SF-CJ452JK",
          "cpu": "Intel Core i5-6200U @ 2.30GHz",
          "device-type": "Workstation",
          "disks": [
            {
              "name": "C:",
              "used": 33809235968,
              "total": 984920096768
            }
          ],
          "external-url": "RMM-URL-link to this configuration",
          "hostname": "HFPSFCJ452JK",
          "ip-addresses": [
            "10.10.2.231"
          ],
          "last-login-user": "root",
          "last-reboot": "2017-02-10T01:33:04.000Z",
          "last-seen-online": "2017-03-10T18:44:10.000Z",
          "mac-addresses": [
            "00-00-00-00-00-00",
            "00-00-00-00-00-01",
            "00-00-00-00-00-02",
          ],
          "manufacturer-name": "Dell Inc.",
          "memory-total": 8494514176,
          "manufacturer-model-name": "Latitude E7470",
          "ms-office-version": null,
          "operating-system": "Windows 10",
          "patches-applied": null,
          "patches-total": null,
          "serial-number": "C03R3LT7THV8"
        },
        "relationships": {
          "configuration": {
            "data": {
              "id": "455",
              "type": "configurations"
            }
          }
        }
      }
    ]
  }
}

Parameter set [ ByOrganizationById ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/configurations/{id} endpoint (Retrieve a configuration for a particular organization)

Returns the details of an existing configuration.

The following example demonstrates a return value for a request with the 'rmm_records', 'configuration_interfaces', and 'attachments' parameters included:

{
  "data": {
    "id": "455",
    "type": "configurations",
    "attributes": {
      "organization-id": 2,
      "organization-name": "Happy Frog",
      "resource-url": "https://mycompany.itglue.com/2/configurations/455",
      "name": "HF-SF-CJ452JK",
      "hostname": "HFSFCJ452JK",
      "primary-ip": "10.10.2.231",
      "mac-address": "18-5E-0F-ED-99-9J",
      "serial-number": "C03R3LT7THV8",
      "asset-tag": "BP6549",
      "position": null,
      "installed-by": null,
      "purchased-by": null,
      "notes": null,
      "operating-system-notes": null,
      "warranty-expires-at": "2018-05-05",
      "mitp-device-expiration-date": "2025-06-30",
      "mitp-end-of-life-date": "2026-12-31",
      "installed-at": "2010-05-20",
      "purchased-at": "2010-05-05",
      "created-at": "2016-09-14T18:15:28.000Z",
      "updated-at": "2016-09-29T20:55:16.000Z",
      "organization-short-name": "happy",
      "configuration-type-id": 65,
      "configuration-type-name": "Managed Server",
      "configuration-type-kind": "server",
      "configuration-status-id": 29,
      "configuration-status-name": "Active",
      "manufacturer-id": 60,
      "manufacturer-name": "Dell",
      "model-id": 3,
      "model-name": "Latitude E7470",
      "operating-system-id": 4,
      "operating-system-name": "Windows 10",
      "location-id": null,
      "location-name": null,
      "archived": true
    },
    "relationships": {
      "attachments": {
        "data": [
          {
            "id": "11296",
            "type": "attachments"
          }
        ]
      },
      "configuration-interfaces": {
        "data": [
          {
            "id": "68",
            "type": "configuration-interfaces"
          },
          {
            "id": "78",
            "type": "configuration-interfaces"
          }
        ],
        "rmm-records": {
          "data": [
            {
              "id": "1",
              "type": "rmm-records"
            }
          ]
        }
      }
    },
    "included": [
      {
        "id": "11296",
        "type": "attachments",
        "attributes": {
          "name": "HP_MSA_2040_Storage_Quickspecs.pdf",
          "attachment-file-name": "HP_MSA_2040_Storage_Quickspecs.pdf",
          "attachment-content-type": "application/pdf",
          "attachment-file-size": 314368,
          "ext": "pdf",
          "viewable": false,
          "download-url": "http://example.com/attachments/11296",
          "created-at": "2018-03-01T23:14:18.000Z",
          "updated-at": "2018-03-01T23:14:18.000Z"
        }
      },
      {
        "id": "1",
        "type": "rmm-records",
        "attributes": {
          "name": "HF-SF-CJ452JK",
          "cpu": "Intel Core i5-6200U @ 2.30GHz",
          "device-type": "Workstation",
          "disks": [
            {
              "name": "C:",
              "used": 33809235968,
              "total": 984920096768
            }
          ],
          "external-url": "RMM-URL-link to this configuration",
          "hostname": "HFPSFCJ452JK",
          "ip-addresses": [
            "10.10.2.231"
          ],
          "last-login-user": "root",
          "last-reboot": "2017-02-10T01:33:04.000Z",
          "last-seen-online": "2017-03-10T18:44:10.000Z",
          "mac-addresses": [
            "00-00-00-00-00-00",
            "00-00-00-00-00-01",
            "00-00-00-00-00-02",
          ],
          "manufacturer-name": "Dell Inc.",
          "memory-total": 8494514176,
          "manufacturer-model-name": "Latitude E7470",
          "ms-office-version": null,
          "operating-system": "Windows 10",
          "patches-applied": null,
          "patches-total": null,
          "serial-number": "C03R3LT7THV8"
        },
        "relationships": {
          "configuration": {
            "data": {
              "id": "455",
              "type": "configurations"
            }
          }
        }
      }
    ]
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueConfiguration
```

Returns the result of the /configurations endpoint

### EXAMPLE 2

```powershell
Get-ITGlueConfiguration -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /configurations endpoint

### EXAMPLE 3

```powershell
Get-ITGlueConfiguration -AllResults
```

Returns every item from the /configurations endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueConfiguration -OrganizationId 12345
```

Returns the result of the /organizations/{organization_id}/relationships/configurations endpoint

### EXAMPLE 5

```powershell
Get-ITGlueConfiguration -OrganizationId 12345 -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /organizations/{organization_id}/relationships/configurations endpoint

### EXAMPLE 6

```powershell
Get-ITGlueConfiguration -OrganizationId 12345 -AllResults
```

Returns every item from the /organizations/{organization_id}/relationships/configurations endpoint by requesting every page of the results

### EXAMPLE 7

```powershell
Get-ITGlueConfiguration -Id 12345
```

Returns the result of the /configurations/{id} endpoint

### EXAMPLE 8

```powershell
Get-ITGlueConfiguration -OrganizationId 12345 -Id 12345
```

Returns the result of the /organizations/{organization_id}/relationships/configurations/{id} endpoint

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

### -FilterArchived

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

### -FilterAssetTag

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

### -FilterConfigurationStatusId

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

### -FilterConfigurationTypeId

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

### -FilterContactId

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

### -FilterMacAddress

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

### -FilterName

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

### -FilterRmmId

Notes: This must be accompanied by the filter for rmm_integration_type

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

### -FilterRmmIntegrationType

Notes: Comma separated values

Allowed values:
'addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x'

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

### -FilterSerialNumber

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

Allowed values: 'adapters_resources', 'configuration_interfaces', 'rmm_records', 'passwords', 'attachments', 'tickets', 'dnet_fa_remote_assets', 'user_resource_accesses', 'group_resource_accesses'

Allowed values:
'adapters_resources', 'configuration_interfaces', 'rmm_records', 'passwords', 'attachments', 'tickets', 'dnet_fa_remote_assets', 'user_resource_accesses', 'group_resource_accesses'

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

Allowed values: 'name', 'id', 'created_at', 'updated_at'

Allowed values:
'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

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

Endpoint : GET /configurations
Endpoint : GET /organizations/{organization_id}/relationships/configurations
Endpoint : GET /configurations/{id}
Endpoint : GET /organizations/{organization_id}/relationships/configurations/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/Configurations/Get-ITGlueConfiguration.html)
