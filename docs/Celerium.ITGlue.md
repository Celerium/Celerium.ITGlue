---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c12ef5cf-ecf9-4c9f-b9e1-fa2387fdc586
Module Name: Celerium.ITGlue
PlatyPS schema version: 2024-05-01
title: Celerium.ITGlue Module
parent: Home
---

# Celerium.ITGlue Module

## Description

This module provides a PowerShell wrapper for the ITGlue REST API, which documents organizations, configurations, contacts, locations, passwords, flexible assets, documents, & more. Every endpoint of the ITGlue OpenAPI spec has a function: GET = Get-ITGlue*, POST = New-ITGlue*, PATCH = Set-ITGlue*, DELETE = Remove-ITGlue*. Read (GET) requests work as normal. Write (POST, PATCH, DELETE) functions support -WhatIf & ask for confirmation before a request is sent

## Celerium.ITGlue

### [Add-ITGlueAPIKey](site/Internal/Add-ITGlueAPIKey.md)

Sets the API key used to authenticate all API calls

### [Add-ITGlueBaseURI](site/Internal/Add-ITGlueBaseURI.md)

Sets the base URI for the ITGlue API connection

### [ConvertTo-ITGlueQueryString](site/Internal/ConvertTo-ITGlueQueryString.md)

Converts uri filter parameters into a query string

### [Export-ITGlueModuleSettings](site/Internal/Export-ITGlueModuleSettings.md)

Exports the ITGlue BaseURI, API, & JSON configuration information to file

### [Get-ITGlueAPIKey](site/Internal/Get-ITGlueAPIKey.md)

Gets the ITGlue API key

### [Get-ITGlueAttachment](site/Attachments/Get-ITGlueAttachment.md)

List all attachments for a specific resource / Retrieve a specific attachment

### [Get-ITGlueBaseURI](site/Internal/Get-ITGlueBaseURI.md)

Shows the ITGlue base URI

### [Get-ITGlueChecklist](site/Checklists/Get-ITGlueChecklist.md)

List all checklists in your account / List all checklists for a particular organization / Retrieve a checklist / Retrieve a checklist for a particular organization

### [Get-ITGlueConfiguration](site/Configurations/Get-ITGlueConfiguration.md)

List all configurations in your account / List all configurations for a particular organization / Retrieve a configuration / Retrieve a configuration for a particular organization

### [Get-ITGlueConfigurationInterface](site/ConfigurationInterfaces/Get-ITGlueConfigurationInterface.md)

List all configuration interfaces for a particular configuration / Retrieve a configuration interface

### [Get-ITGlueConfigurationStatus](site/ConfigurationStatuses/Get-ITGlueConfigurationStatus.md)

List all configuration statuses / Retrieve a configuration status

### [Get-ITGlueConfigurationType](site/ConfigurationTypes/Get-ITGlueConfigurationType.md)

List all configuration types / Retrieve a configuration type

### [Get-ITGlueContact](site/Contacts/Get-ITGlueContact.md)

List all contacts in your account / List all contacts for a particular organization / Retrieve a contact / Retrieve a contact for a particular organization

### [Get-ITGlueContactType](site/ContactTypes/Get-ITGlueContactType.md)

List all contact types / Retrieve a contact type

### [Get-ITGlueCountry](site/Countries/Get-ITGlueCountry.md)

List all countries / Retrieve a country

### [Get-ITGlueDocument](site/Documents/Get-ITGlueDocument.md)

List all documents for a particular organization / Retrieve complete information of a document including its sections / Retrieve complete information of a document including its sections in the specified organization

### [Get-ITGlueDocumentFolder](site/DocumentFolders/Get-ITGlueDocumentFolder.md)

List all document folders for a particular organization / Retrieve a document folder for a particular organization

### [Get-ITGlueDocumentImage](site/DocumentImages/Get-ITGlueDocumentImage.md)

Retrieve a specific document image

### [Get-ITGlueDocumentSection](site/DocumentSections/Get-ITGlueDocumentSection.md)

List all sections for a document / Retrieve a specific section

### [Get-ITGlueDomain](site/Domains/Get-ITGlueDomain.md)

List all domains in your account / List all domains for a particular organization

### [Get-ITGlueExpiration](site/Expirations/Get-ITGlueExpiration.md)

List all expirations in your account / List all expirations for a particular organization / Retrieve an expiration / Retrieve an expiration for a particular organization

### [Get-ITGlueExport](site/Exports/Get-ITGlueExport.md)

List all exports for current account / Retrieve a export

### [Get-ITGlueFlexibleAsset](site/FlexibleAssets/Get-ITGlueFlexibleAsset.md)

List all flexible assets for a specific flexible asset type ID / Retrieve a flexible asset

### [Get-ITGlueFlexibleAssetField](site/FlexibleAssetFields/Get-ITGlueFlexibleAssetField.md)

List all flexible asset fields for a particular flexible asset type / Retrieve a flexible asset field

### [Get-ITGlueFlexibleAssetType](site/FlexibleAssetTypes/Get-ITGlueFlexibleAssetType.md)

List all flexible asset types / Retrieve a flexible asset type

### [Get-ITGlueGroup](site/Groups/Get-ITGlueGroup.md)

List all groups in your account / Retrieve a group

### [Get-ITGlueLocation](site/Locations/Get-ITGlueLocation.md)

List all locations in your account / List all locations for a particular organization / Retrieve a location / Retrieve a location for a particular organization

### [Get-ITGlueLog](site/Logs/Get-ITGlueLog.md)

Get the activity logs for most recent 30 days

### [Get-ITGlueManufacturer](site/Manufacturers/Get-ITGlueManufacturer.md)

List all manufacturers / Retrieve a manufacturer

### [Get-ITGlueModel](site/Models/Get-ITGlueModel.md)

List all models in your account / List all models for a particular manufacturer / Retrieve a model / Retrieve a model for a particular manufacturer

### [Get-ITGlueModuleSettings](site/Internal/Get-ITGlueModuleSettings.md)

Gets the saved ITGlue configuration settings

### [Get-ITGlueOperatingSystem](site/OperatingSystems/Get-ITGlueOperatingSystem.md)

List all operating systems / Retrieve an operating system

### [Get-ITGlueOrganization](site/Organizations/Get-ITGlueOrganization.md)

List all organizations in your account / Retrieve an organization

### [Get-ITGlueOrganizationStatus](site/OrganizationStatuses/Get-ITGlueOrganizationStatus.md)

List all organization statuses / Retrieve an organization status

### [Get-ITGlueOrganizationType](site/OrganizationTypes/Get-ITGlueOrganizationType.md)

List all organization types / Retrieve an organization type

### [Get-ITGluePassword](site/Passwords/Get-ITGluePassword.md)

List all passwords in your account / List all passwords for a particular organization / Retrieve a password / Retrieve a password for a particular organization

### [Get-ITGluePasswordCategory](site/PasswordCategories/Get-ITGluePasswordCategory.md)

List all password categories / Retrieve a password category

### [Get-ITGluePasswordFolder](site/PasswordFolders/Get-ITGluePasswordFolder.md)

List all password folders for a particular organization / Retrieve a password folder for a particular organization

### [Get-ITGluePlatform](site/Platforms/Get-ITGluePlatform.md)

List all platforms / Retrieve a platform

### [Get-ITGlueRegion](site/Regions/Get-ITGlueRegion.md)

List all regions / List all regions for a particular country / Retrieve a region / Retrieve a region for a paricular country

### [Get-ITGlueUriParameter](site/Internal/Get-ITGlueUriParameter.md)

Gets the query string parameters from a public function

### [Get-ITGlueUser](site/Users/Get-ITGlueUser.md)

List all users / Retrieve a user

### [Get-ITGlueUserMetric](site/UserMetrics/Get-ITGlueUserMetric.md)

List all user metrics

### [Import-ITGlueModuleSettings](site/Internal/Import-ITGlueModuleSettings.md)

Imports the ITGlue BaseURI, API, & JSON configuration information to the current session

### [Invoke-ITGlueRequest](site/Internal/Invoke-ITGlueRequest.md)

Makes an API request to the ITGlue API

### [New-ITGlueAttachment](site/Attachments/New-ITGlueAttachment.md)

Create an attachment for a specific object ID

### [New-ITGlueConfiguration](site/Configurations/New-ITGlueConfiguration.md)

Create a configuration / Create a configuration for a particular organization

### [New-ITGlueConfigurationInterface](site/ConfigurationInterfaces/New-ITGlueConfigurationInterface.md)

Create a configuration interface / Create a configuration interface for a particular configuration

### [New-ITGlueConfigurationStatus](site/ConfigurationStatuses/New-ITGlueConfigurationStatus.md)

Create a configuration status

### [New-ITGlueConfigurationType](site/ConfigurationTypes/New-ITGlueConfigurationType.md)

Create a configuration type

### [New-ITGlueContact](site/Contacts/New-ITGlueContact.md)

Create a contact / Create a contact for a particular organization

### [New-ITGlueContactsCopy](site/Contacts/New-ITGlueContactsCopy.md)

Copy a contact

### [New-ITGlueContactType](site/ContactTypes/New-ITGlueContactType.md)

Create a new contact type

### [New-ITGlueDocument](site/Documents/New-ITGlueDocument.md)

Create a document / Create a document for a particular organization

### [New-ITGlueDocumentFolder](site/DocumentFolders/New-ITGlueDocumentFolder.md)

Create a document folder for a particular organization

### [New-ITGlueDocumentImage](site/DocumentImages/New-ITGlueDocumentImage.md)

Create a new document image

### [New-ITGlueDocumentSection](site/DocumentSections/New-ITGlueDocumentSection.md)

Create a new section

### [New-ITGlueExport](site/Exports/New-ITGlueExport.md)

Create a exports

### [New-ITGlueFlexibleAsset](site/FlexibleAssets/New-ITGlueFlexibleAsset.md)

Create a flexible asset

### [New-ITGlueFlexibleAssetField](site/FlexibleAssetFields/New-ITGlueFlexibleAssetField.md)

Create a flexible asset field / Create a flexible asset field for a particular flexible asset type

### [New-ITGlueFlexibleAssetType](site/FlexibleAssetTypes/New-ITGlueFlexibleAssetType.md)

Create a flexible asset type

### [New-ITGlueGroup](site/Groups/New-ITGlueGroup.md)

Create a group

### [New-ITGlueLocation](site/Locations/New-ITGlueLocation.md)

Create a location / Create a location for a particular organization

### [New-ITGlueManufacturer](site/Manufacturers/New-ITGlueManufacturer.md)

Create a new manufacturer

### [New-ITGlueModel](site/Models/New-ITGlueModel.md)

Create a model / Create a model for a particular manufacturer

### [New-ITGlueOrganization](site/Organizations/New-ITGlueOrganization.md)

Create an organization

### [New-ITGlueOrganizationStatus](site/OrganizationStatuses/New-ITGlueOrganizationStatus.md)

Create an organization status

### [New-ITGlueOrganizationType](site/OrganizationTypes/New-ITGlueOrganizationType.md)

Create an organization type

### [New-ITGluePassword](site/Passwords/New-ITGluePassword.md)

Create a password / Create a password for a particular organization

### [New-ITGluePasswordCategory](site/PasswordCategories/New-ITGluePasswordCategory.md)

Create a password category

### [New-ITGluePasswordFolder](site/PasswordFolders/New-ITGluePasswordFolder.md)

Create a password folder for a particular organization

### [New-ITGlueRelatedItem](site/RelatedItems/New-ITGlueRelatedItem.md)

Create a related item

### [New-ITGlueResourceAccess](site/ResourceAccesses/New-ITGlueResourceAccess.md)

Create resource accesses for a particular resource

### [Publish-ITGlueDocument](site/Documents/Publish-ITGlueDocument.md)

Publish a document / Publish a document in the specified organization

### [Remove-ITGlueAPIKey](site/Internal/Remove-ITGlueAPIKey.md)

Removes the ITGlue API key from the global variable

### [Remove-ITGlueAttachment](site/Attachments/Remove-ITGlueAttachment.md)

Delete multiple attachments

### [Remove-ITGlueBaseURI](site/Internal/Remove-ITGlueBaseURI.md)

Removes the ITGlue base URI global variable

### [Remove-ITGlueChecklist](site/Checklists/Remove-ITGlueChecklist.md)

Delete multiple checklists / Delete multiple checklists for a particular organization

### [Remove-ITGlueConfiguration](site/Configurations/Remove-ITGlueConfiguration.md)

Delete multiple configurations / Delete multiple configurations for a particular organization

### [Remove-ITGlueConfigurationInterface](site/ConfigurationInterfaces/Remove-ITGlueConfigurationInterface.md)

Delete a configuration interface

### [Remove-ITGlueConfigurationType](site/ConfigurationTypes/Remove-ITGlueConfigurationType.md)

Delete the given configuration type

### [Remove-ITGlueContact](site/Contacts/Remove-ITGlueContact.md)

Delete multiple contacts / Delete multiple contacts for a particular organization

### [Remove-ITGlueContactsById](site/Contacts/Remove-ITGlueContactsById.md)

Delete a contact

### [Remove-ITGlueContactType](site/ContactTypes/Remove-ITGlueContactType.md)

Delete a contact type

### [Remove-ITGlueDocument](site/Documents/Remove-ITGlueDocument.md)

Delete multiple documents / Delete multiple documents for a particular organization

### [Remove-ITGlueDocumentFolder](site/DocumentFolders/Remove-ITGlueDocumentFolder.md)

Delete multiple document folders for a particular organization

### [Remove-ITGlueDocumentImage](site/DocumentImages/Remove-ITGlueDocumentImage.md)

Delete a document image

### [Remove-ITGlueDocumentSection](site/DocumentSections/Remove-ITGlueDocumentSection.md)

Delete a section

### [Remove-ITGlueExport](site/Exports/Remove-ITGlueExport.md)

Delete a exports

### [Remove-ITGlueFlexibleAsset](site/FlexibleAssets/Remove-ITGlueFlexibleAsset.md)

Delete multiple flexible assets / Delete a flexible asset

### [Remove-ITGlueFlexibleAssetField](site/FlexibleAssetFields/Remove-ITGlueFlexibleAssetField.md)

Delete a flexible asset field

### [Remove-ITGlueFlexibleAssetType](site/FlexibleAssetTypes/Remove-ITGlueFlexibleAssetType.md)

Delete a flexible asset type

### [Remove-ITGlueGroup](site/Groups/Remove-ITGlueGroup.md)

Delete a group

### [Remove-ITGlueLocation](site/Locations/Remove-ITGlueLocation.md)

Delete multiple locations / Delete multiple locations for a particular organization

### [Remove-ITGlueModuleSettings](site/Internal/Remove-ITGlueModuleSettings.md)

Removes the stored ITGlue configuration folder

### [Remove-ITGlueOrganization](site/Organizations/Remove-ITGlueOrganization.md)

Delete multiple organizations

### [Remove-ITGlueOrganizationsRelationshipsContactsById](site/Contacts/Remove-ITGlueOrganizationsRelationshipsContactsById.md)

Delete a contact for a particular organization

### [Remove-ITGlueOrganizationStatus](site/OrganizationStatuses/Remove-ITGlueOrganizationStatus.md)

Delete the given organization status

### [Remove-ITGlueOrganizationType](site/OrganizationTypes/Remove-ITGlueOrganizationType.md)

Delete the given organization type

### [Remove-ITGluePassword](site/Passwords/Remove-ITGluePassword.md)

Delete multiple passwords / Delete a password / Delete multiple passwords for a particular organization

### [Remove-ITGluePasswordFolder](site/PasswordFolders/Remove-ITGluePasswordFolder.md)

Delete multiple password folders for a particular organization

### [Remove-ITGlueRelatedItem](site/RelatedItems/Remove-ITGlueRelatedItem.md)

Delete multiple related items

### [Remove-ITGlueResourceAccess](site/ResourceAccesses/Remove-ITGlueResourceAccess.md)

Delete multiple resource accesses

### [Set-ITGlueAttachment](site/Attachments/Set-ITGlueAttachment.md)

Update an attachment for a particular resource

### [Set-ITGlueChecklist](site/Checklists/Set-ITGlueChecklist.md)

Update multiple checklists / Update multiple checklists for a particular organization / Update a checklist / Update a checklist for a particular organization

### [Set-ITGlueConfiguration](site/Configurations/Set-ITGlueConfiguration.md)

Update multiple configurations / Update a configuration / Update a configuration for a particular organization

### [Set-ITGlueConfigurationInterface](site/ConfigurationInterfaces/Set-ITGlueConfigurationInterface.md)

Update multiple configuration interfaces / Update a configuration interface

### [Set-ITGlueConfigurationStatus](site/ConfigurationStatuses/Set-ITGlueConfigurationStatus.md)

Update a configuration status

### [Set-ITGlueConfigurationType](site/ConfigurationTypes/Set-ITGlueConfigurationType.md)

Update a configuration type

### [Set-ITGlueContact](site/Contacts/Set-ITGlueContact.md)

Update multiple contacts / Update a contact / Update a contact for a particular organization

### [Set-ITGlueContactType](site/ContactTypes/Set-ITGlueContactType.md)

Update a contact type

### [Set-ITGlueDocument](site/Documents/Set-ITGlueDocument.md)

Update multiple documents / Update a document / Update a document for a particular organization

### [Set-ITGlueDocumentFolder](site/DocumentFolders/Set-ITGlueDocumentFolder.md)

Update multiple document folders / Update a document folder for a particular organization

### [Set-ITGlueDocumentSection](site/DocumentSections/Set-ITGlueDocumentSection.md)

Update a section

### [Set-ITGlueFlexibleAsset](site/FlexibleAssets/Set-ITGlueFlexibleAsset.md)

Update multiple flexible assets / Update a flexible asset

### [Set-ITGlueFlexibleAssetField](site/FlexibleAssetFields/Set-ITGlueFlexibleAssetField.md)

Update multiple flexible asset fields / Update a flexible asset field

### [Set-ITGlueFlexibleAssetType](site/FlexibleAssetTypes/Set-ITGlueFlexibleAssetType.md)

Update a flexible asset type

### [Set-ITGlueGroup](site/Groups/Set-ITGlueGroup.md)

Bulk update groups / Update group

### [Set-ITGlueLocation](site/Locations/Set-ITGlueLocation.md)

Update multiple locations / Update a location / Update a location for a particular organization

### [Set-ITGlueManufacturer](site/Manufacturers/Set-ITGlueManufacturer.md)

Update a manufacturer

### [Set-ITGlueModel](site/Models/Set-ITGlueModel.md)

Update multiple models / Update a model / Update a model for a particular manufacturer

### [Set-ITGlueOrganization](site/Organizations/Set-ITGlueOrganization.md)

Update multiple organizations / Update an organization

### [Set-ITGlueOrganizationStatus](site/OrganizationStatuses/Set-ITGlueOrganizationStatus.md)

Update an organization status

### [Set-ITGlueOrganizationType](site/OrganizationTypes/Set-ITGlueOrganizationType.md)

Update an organization type

### [Set-ITGluePassword](site/Passwords/Set-ITGluePassword.md)

Update multiple passwords / Update a password / Update a password for a particular organization

### [Set-ITGluePasswordCategory](site/PasswordCategories/Set-ITGluePasswordCategory.md)

Update a password category

### [Set-ITGluePasswordFolder](site/PasswordFolders/Set-ITGluePasswordFolder.md)

Update multiple password folders / Update a password folder for a particular organization

### [Set-ITGlueRelatedItem](site/RelatedItems/Set-ITGlueRelatedItem.md)

Update an related item for a particular resource

### [Set-ITGlueResourceAccess](site/ResourceAccesses/Set-ITGlueResourceAccess.md)

Update resource accesses for a particular resource

### [Set-ITGlueUser](site/Users/Set-ITGlueUser.md)

Bulk update multiple users / Update a user

### [Test-ITGlueAPIKey](site/Internal/Test-ITGlueAPIKey.md)

Test the ITGlue API key
