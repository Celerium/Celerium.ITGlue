---
document type: cmdlet
external help file: Celerium.ITGlue-Help.xml
grand_parent: DocumentFolders
HelpUri: https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Get-ITGlueDocumentFolder.html
Locale: en-US
Module Name: Celerium.ITGlue
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ITGlueDocumentFolder
---

# Get-ITGlueDocumentFolder

## SYNOPSIS

List all document folders for a particular organization / Retrieve a document folder for a particular organization

## SYNTAX

### ByOrganization (Default)

```
Get-ITGlueDocumentFolder [-OrganizationId] <long> [-FilterId <long>] [-FilterParentId <long>]
 [-PageNumber <long>] [-PageSize <long>] [-Sort <string[]>] [-WithTotalDocumentsCount <bool>]
 [-AllResults] [-Raw] [<CommonParameters>]
```

### ByOrganizationById

```
Get-ITGlueDocumentFolder [-OrganizationId] <long> [-Id] <long> [-WithTotalDocumentsCount <bool>]
 [-Include <string[]>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ ByOrganization ] - The Get-ITGlueDocumentFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/document_folders endpoint (List all document folders for a particular organization)

Returns a list of document folders for a specified organization.

Filtering by parent_id:

Omit filter[parent_id]        - returns all document folders
filter[parent_id]=null        - returns all document folders (no filter applied)
filter[parent_id]=0           - returns only root-level folders
filter[parent_id]=<id>        - returns direct child folders of the given parent folder

Note: Only a single value is accepted; comma-separated values are ignored and return empty results

Document counts:

documents-count        - non-archived documents directly in the folder
total-documents-count  - non-archived documents in the folder and all of its subfolders,
                         the number shown in the web Documents list.
                         Only returned when with_total_documents_count=true is passed.

Both counts include documents in the Recycle Bin, as the web does.
Like the web, total-documents-count only adds up the subfolders the requesting user can see, the same folders this endpoint lists: restricted subfolders the user has no access to, and the folders under them, are not counted.

Example return value:

{
  "data": [
    {
      "id": "1",
      "type": "document-folders",
      "attributes": {
        "organization-id": 1,
        "organization-name": "Happy Frog",
        "resource-url": "https://example.com/1/documents/folder/1",
        "restricted": false,
        "my-glue": false,
        "ancestor-ids": [],
        "name": "Parent Folder",
        "parent-id": null,
        "created-at": "2019-07-29T14:36:37.000Z",
        "updated-at": "2019-07-29T14:36:37.000Z",
        "documents-count": 1,
        "total-documents-count": 3
      }
    },
    {
      "id": "2",
      "type": "document-folders",
      "attributes": {
        "organization-id": 1,
        "organization-name": "Happy Frog",
        "resource-url": "https://example.com/1/documents/folder/2",
        "restricted": false,
        "my-glue": false,
        "ancestor-ids": [1],
        "name": "Child Folder",
        "parent-id": 1,
        "created-at": "2019-07-30T14:36:37.000Z",
        "updated-at": "2019-07-30T14:36:37.000Z",
        "documents-count": 2,
        "total-documents-count": 2
      }
    }
  ]
}

Parameter set [ ByOrganizationById ] - The Get-ITGlueDocumentFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint (Retrieve a document folder for a particular organization)

Returns the details of an existing document folder.
total-documents-count is only returned when with_total_documents_count=true is passed.

Example return value:

{
  "data": {
    "id": "2",
    "type": "document-folders",
    "attributes": {
      "organization-id": 1,
      "organization-name": "Happy Frog",
      "resource-url": "https://example.com/1/documents/folder/2",
      "restricted": false,
      "my-glue": false,
      "ancestor-ids": [1],
      "name": "Child Folder",
      "parent-id": 1,
      "created-at": "2019-07-30T14:36:37.000Z",
      "updated-at": "2019-07-30T14:36:37.000Z",
      "documents-count": 2,
      "total-documents-count": 2
    }
  }
},
"relationships": {
  "documents": {
    "data": [
      {
        "id": "2",
        "type": "documents"
      },
      {
        "id": "3",
        "type": "documents"
      }
    ]
  }
}

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ITGlueDocumentFolder -OrganizationId 12345
```

Returns the result of the /organizations/{organization_id}/relationships/document_folders endpoint

### EXAMPLE 2

```powershell
Get-ITGlueDocumentFolder -OrganizationId 12345 -PageNumber 2 -PageSize 10
```

Returns the second page of 10 items from the /organizations/{organization_id}/relationships/document_folders endpoint

### EXAMPLE 3

```powershell
Get-ITGlueDocumentFolder -OrganizationId 12345 -AllResults
```

Returns every item from the /organizations/{organization_id}/relationships/document_folders endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-ITGlueDocumentFolder -OrganizationId 12345 -Id 12345
```

Returns the result of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint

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
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterParentId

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
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Include

Notes: Comma separated values

Allowed values: 'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

Allowed values:
'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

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

Allowed values: 'name', 'created_at', 'updated_at'

Allowed values:
'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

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
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WithTotalDocumentsCount

When true, adds 'total-documents-count' to each folder: non-archived documents in the folder

and all subfolders the user can see.

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases:
- with_total_documents_count
ParameterSets:
- Name: ByOrganizationById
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

Endpoint : GET /organizations/{organization_id}/relationships/document_folders
Endpoint : GET /organizations/{organization_id}/relationships/document_folders/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Get-ITGlueDocumentFolder.html)
