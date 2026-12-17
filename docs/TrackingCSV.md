---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below

[Tracking CSV](https://github.com/Celerium/Celerium.ITGlue/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Internal||GET|ConvertTo-ITGlueQueryString|N/A|Yes||
|Internal||GET|Get-ITGlueUriParameter|N/A|Yes||
|Internal||GET|Invoke-ITGlueRequest|N/A|Yes||
|Internal||PUT|Add-ITGlueAPIKey|N/A|Yes||
|Internal||GET|Get-ITGlueAPIKey|N/A|Yes||
|Internal||DELETE|Remove-ITGlueAPIKey|N/A|Yes||
|Internal||GET|Test-ITGlueAPIKey|N/A|Yes||
|Internal||PUT|Add-ITGlueBaseURI|N/A|Yes||
|Internal||GET|Get-ITGlueBaseURI|N/A|Yes||
|Internal||DELETE|Remove-ITGlueBaseURI|N/A|Yes||
|Internal||PUT|Export-ITGlueModuleSettings|N/A|Yes||
|Internal||GET|Get-ITGlueModuleSettings|N/A|Yes||
|Internal||GET|Import-ITGlueModuleSettings|N/A|Yes||
|Internal||DELETE|Remove-ITGlueModuleSettings|N/A|Yes||
|Checklists|/checklists/{id}|GET|Get-ITGlueChecklist||Yes|Parameter set ById|
|Checklists|/checklists/{id}|PATCH|Set-ITGlueChecklist||Yes|Parameter set ById; Write|
|Checklists|/checklists|GET|Get-ITGlueChecklist||Yes|Parameter set List|
|Checklists|/checklists|PATCH|Set-ITGlueChecklist||Yes|Parameter set BulkUpdate; Write|
|Checklists|/checklists|DELETE|Remove-ITGlueChecklist||Yes|Parameter set BulkDestroy; Write|
|ConfigurationInterfaces|/configuration_interfaces/{id}|GET|Get-ITGlueConfigurationInterface||Yes|Parameter set ById|
|ConfigurationInterfaces|/configuration_interfaces/{id}|PATCH|Set-ITGlueConfigurationInterface||Yes|Parameter set ById; Write|
|ConfigurationInterfaces|/configuration_interfaces|POST|New-ITGlueConfigurationInterface||Yes|Parameter set Create; Write|
|ConfigurationInterfaces|/configuration_interfaces|PATCH|Set-ITGlueConfigurationInterface||Yes|Parameter set BulkUpdate; Write|
|ConfigurationStatuses|/configuration_statuses/{id}|GET|Get-ITGlueConfigurationStatus||Yes|Parameter set ById|
|ConfigurationStatuses|/configuration_statuses/{id}|PATCH|Set-ITGlueConfigurationStatus||Yes|Write|
|ConfigurationStatuses|/configuration_statuses|GET|Get-ITGlueConfigurationStatus||Yes|Parameter set List|
|ConfigurationStatuses|/configuration_statuses|POST|New-ITGlueConfigurationStatus||Yes|Write|
|ConfigurationTypes|/configuration_types/{id}|GET|Get-ITGlueConfigurationType||Yes|Parameter set ById|
|ConfigurationTypes|/configuration_types/{id}|PATCH|Set-ITGlueConfigurationType||Yes|Write|
|ConfigurationTypes|/configuration_types/{id}|DELETE|Remove-ITGlueConfigurationType||Yes|Write|
|ConfigurationTypes|/configuration_types|GET|Get-ITGlueConfigurationType||Yes|Parameter set List|
|ConfigurationTypes|/configuration_types|POST|New-ITGlueConfigurationType||Yes|Write|
|ConfigurationInterfaces|/configurations/{configuration_id}/relationships/configuration_interfaces/{id}|GET|Get-ITGlueConfigurationInterface||Yes|Parameter set ByConfigurationById|
|ConfigurationInterfaces|/configurations/{configuration_id}/relationships/configuration_interfaces/{id}|PATCH|Set-ITGlueConfigurationInterface||Yes|Parameter set ByConfigurationById; Write|
|ConfigurationInterfaces|/configurations/{configuration_id}/relationships/configuration_interfaces/{id}|DELETE|Remove-ITGlueConfigurationInterface||Yes|Write|
|ConfigurationInterfaces|/configurations/{configuration_id}/relationships/configuration_interfaces|GET|Get-ITGlueConfigurationInterface||Yes|Parameter set ByConfiguration|
|ConfigurationInterfaces|/configurations/{configuration_id}/relationships/configuration_interfaces|POST|New-ITGlueConfigurationInterface||Yes|Parameter set ByConfiguration; Write|
|Configurations|/configurations/{id}|GET|Get-ITGlueConfiguration|Invoke-OrganizationInventoryExample|Yes|Parameter set ById|
|Configurations|/configurations/{id}|PATCH|Set-ITGlueConfiguration||Yes|Parameter set ById; Write|
|Configurations|/configurations|GET|Get-ITGlueConfiguration|Invoke-OrganizationInventoryExample|Yes|Parameter set List|
|Configurations|/configurations|POST|New-ITGlueConfiguration||Yes|Parameter set Create; Write|
|Configurations|/configurations|PATCH|Set-ITGlueConfiguration||Yes|Parameter set BulkUpdate; Write|
|Configurations|/configurations|DELETE|Remove-ITGlueConfiguration||Yes|Parameter set BulkDestroy; Write|
|ContactTypes|/contact_types/{id}|GET|Get-ITGlueContactType||Yes|Parameter set ById|
|ContactTypes|/contact_types/{id}|PATCH|Set-ITGlueContactType||Yes|Write|
|ContactTypes|/contact_types/{id}|DELETE|Remove-ITGlueContactType||Yes|Write|
|ContactTypes|/contact_types|GET|Get-ITGlueContactType||Yes|Parameter set List|
|ContactTypes|/contact_types|POST|New-ITGlueContactType||Yes|Write|
|Contacts|/contacts/{id}/copy|POST|New-ITGlueContactsCopy||Yes|Write|
|Contacts|/contacts/{id}|GET|Get-ITGlueContact|Invoke-OrganizationInventoryExample|Yes|Parameter set ById|
|Contacts|/contacts/{id}|PATCH|Set-ITGlueContact||Yes|Parameter set ById; Write|
|Contacts|/contacts/{id}|DELETE|Remove-ITGlueContactsById||Yes|Write|
|Contacts|/contacts|GET|Get-ITGlueContact|Invoke-OrganizationInventoryExample|Yes|Parameter set List|
|Contacts|/contacts|POST|New-ITGlueContact||Yes|Parameter set Create; Write|
|Contacts|/contacts|PATCH|Set-ITGlueContact||Yes|Parameter set BulkUpdate; Write|
|Contacts|/contacts|DELETE|Remove-ITGlueContact||Yes|Parameter set BulkDestroy; Write|
|Regions|/countries/{country_id}/relationships/regions/{id}|GET|Get-ITGlueRegion||Yes|Parameter set ByCountryById|
|Regions|/countries/{country_id}/relationships/regions|GET|Get-ITGlueRegion||Yes|Parameter set ByCountry|
|Countries|/countries/{id}|GET|Get-ITGlueCountry||Yes|Parameter set ById|
|Countries|/countries|GET|Get-ITGlueCountry||Yes|Parameter set List|
|DocumentFolders|/document_folders|PATCH|Set-ITGlueDocumentFolder||Yes|Parameter set BulkUpdate; Write|
|DocumentImages|/document_images/{id}|GET|Get-ITGlueDocumentImage||Yes||
|DocumentImages|/document_images/{id}|DELETE|Remove-ITGlueDocumentImage||Yes|Write|
|DocumentImages|/document_images|POST|New-ITGlueDocumentImage||Yes|Write|
|DocumentSections|/documents/{document_id}/relationships/sections/{id}|GET|Get-ITGlueDocumentSection||Yes|Parameter set ByDocumentById|
|DocumentSections|/documents/{document_id}/relationships/sections/{id}|PATCH|Set-ITGlueDocumentSection||Yes|Write|
|DocumentSections|/documents/{document_id}/relationships/sections/{id}|DELETE|Remove-ITGlueDocumentSection||Yes|Write|
|DocumentSections|/documents/{document_id}/relationships/sections|GET|Get-ITGlueDocumentSection||Yes|Parameter set ByDocument|
|DocumentSections|/documents/{document_id}/relationships/sections|POST|New-ITGlueDocumentSection||Yes|Write|
|Documents|/documents/{id}/publish|PATCH|Publish-ITGlueDocument||Yes|Parameter set ById; Write|
|Documents|/documents/{id}|GET|Get-ITGlueDocument||Yes|Parameter set ById|
|Documents|/documents/{id}|PATCH|Set-ITGlueDocument||Yes|Parameter set ById; Write|
|Documents|/documents|POST|New-ITGlueDocument||Yes|Parameter set Create; Write|
|Documents|/documents|PATCH|Set-ITGlueDocument||Yes|Parameter set BulkUpdate; Write|
|Documents|/documents|DELETE|Remove-ITGlueDocument||Yes|Parameter set BulkDestroy; Write|
|Domains|/domains|GET|Get-ITGlueDomain||Yes|Parameter set List|
|Expirations|/expirations/{id}|GET|Get-ITGlueExpiration||Yes|Parameter set ById|
|Expirations|/expirations|GET|Get-ITGlueExpiration||Yes|Parameter set List|
|Exports|/exports/{id}|GET|Get-ITGlueExport||Yes|Parameter set ById|
|Exports|/exports/{id}|DELETE|Remove-ITGlueExport||Yes|Write|
|Exports|/exports|GET|Get-ITGlueExport||Yes|Parameter set List|
|Exports|/exports|POST|New-ITGlueExport||Yes|Write|
|FlexibleAssetFields|/flexible_asset_fields/{id}|GET|Get-ITGlueFlexibleAssetField||Yes|Parameter set ById|
|FlexibleAssetFields|/flexible_asset_fields/{id}|PATCH|Set-ITGlueFlexibleAssetField||Yes|Parameter set ById; Write|
|FlexibleAssetFields|/flexible_asset_fields/{id}|DELETE|Remove-ITGlueFlexibleAssetField||Yes|Parameter set ById; Write|
|FlexibleAssetFields|/flexible_asset_fields|POST|New-ITGlueFlexibleAssetField||Yes|Parameter set Create; Write|
|FlexibleAssetFields|/flexible_asset_fields|PATCH|Set-ITGlueFlexibleAssetField||Yes|Parameter set BulkUpdate; Write|
|FlexibleAssetFields|/flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}|GET|Get-ITGlueFlexibleAssetField||Yes|Parameter set ByFlexibleAssetTypeById|
|FlexibleAssetFields|/flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}|PATCH|Set-ITGlueFlexibleAssetField||Yes|Parameter set ByFlexibleAssetTypeById; Write|
|FlexibleAssetFields|/flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}|DELETE|Remove-ITGlueFlexibleAssetField||Yes|Parameter set ByFlexibleAssetTypeById; Write|
|FlexibleAssetFields|/flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields|GET|Get-ITGlueFlexibleAssetField||Yes|Parameter set ByFlexibleAssetType|
|FlexibleAssetFields|/flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields|POST|New-ITGlueFlexibleAssetField||Yes|Parameter set ByFlexibleAssetType; Write|
|FlexibleAssetTypes|/flexible_asset_types/{id}|GET|Get-ITGlueFlexibleAssetType||Yes|Parameter set ById|
|FlexibleAssetTypes|/flexible_asset_types/{id}|PATCH|Set-ITGlueFlexibleAssetType||Yes|Write|
|FlexibleAssetTypes|/flexible_asset_types/{id}|DELETE|Remove-ITGlueFlexibleAssetType||Yes|Write|
|FlexibleAssetTypes|/flexible_asset_types|GET|Get-ITGlueFlexibleAssetType||Yes|Parameter set List|
|FlexibleAssetTypes|/flexible_asset_types|POST|New-ITGlueFlexibleAssetType||Yes|Write|
|FlexibleAssets|/flexible_assets/{id}|GET|Get-ITGlueFlexibleAsset||Yes|Parameter set ById|
|FlexibleAssets|/flexible_assets/{id}|PATCH|Set-ITGlueFlexibleAsset||Yes|Parameter set ById; Write|
|FlexibleAssets|/flexible_assets/{id}|DELETE|Remove-ITGlueFlexibleAsset||Yes|Parameter set ById; Write|
|FlexibleAssets|/flexible_assets|GET|Get-ITGlueFlexibleAsset||Yes|Parameter set List|
|FlexibleAssets|/flexible_assets|POST|New-ITGlueFlexibleAsset||Yes|Parameter set Create; Write|
|FlexibleAssets|/flexible_assets|PATCH|Set-ITGlueFlexibleAsset||Yes|Parameter set BulkUpdate; Write|
|FlexibleAssets|/flexible_assets|DELETE|Remove-ITGlueFlexibleAsset||Yes|Parameter set BulkDestroy; Write|
|Groups|/groups/{id}|GET|Get-ITGlueGroup||Yes|Parameter set ById|
|Groups|/groups/{id}|PATCH|Set-ITGlueGroup||Yes|Parameter set ById; Write|
|Groups|/groups/{id}|DELETE|Remove-ITGlueGroup||Yes|Write|
|Groups|/groups|GET|Get-ITGlueGroup||Yes|Parameter set List|
|Groups|/groups|POST|New-ITGlueGroup||Yes|Write|
|Groups|/groups|PATCH|Set-ITGlueGroup||Yes|Parameter set BulkUpdate; Write|
|Locations|/locations/{id}|GET|Get-ITGlueLocation|Invoke-OrganizationInventoryExample|Yes|Parameter set ById|
|Locations|/locations/{id}|PATCH|Set-ITGlueLocation||Yes|Parameter set ById; Write|
|Locations|/locations|GET|Get-ITGlueLocation|Invoke-OrganizationInventoryExample|Yes|Parameter set List|
|Locations|/locations|POST|New-ITGlueLocation||Yes|Parameter set Create; Write|
|Locations|/locations|PATCH|Set-ITGlueLocation||Yes|Parameter set BulkUpdate; Write|
|Locations|/locations|DELETE|Remove-ITGlueLocation||Yes|Parameter set BulkDestroy; Write|
|Logs|/logs|GET|Get-ITGlueLog||Yes||
|Manufacturers|/manufacturers/{id}|GET|Get-ITGlueManufacturer||Yes|Parameter set ById|
|Manufacturers|/manufacturers/{id}|PATCH|Set-ITGlueManufacturer||Yes|Write|
|Models|/manufacturers/{manufacturer_id}/relationships/models/{id}|GET|Get-ITGlueModel||Yes|Parameter set ByManufacturerById|
|Models|/manufacturers/{manufacturer_id}/relationships/models/{id}|PATCH|Set-ITGlueModel||Yes|Parameter set ByManufacturerById; Write|
|Models|/manufacturers/{manufacturer_id}/relationships/models|GET|Get-ITGlueModel||Yes|Parameter set ByManufacturer|
|Models|/manufacturers/{manufacturer_id}/relationships/models|POST|New-ITGlueModel||Yes|Parameter set ByManufacturer; Write|
|Manufacturers|/manufacturers|GET|Get-ITGlueManufacturer||Yes|Parameter set List|
|Manufacturers|/manufacturers|POST|New-ITGlueManufacturer||Yes|Write|
|Models|/models/{id}|GET|Get-ITGlueModel||Yes|Parameter set ById|
|Models|/models/{id}|PATCH|Set-ITGlueModel||Yes|Parameter set ById; Write|
|Models|/models|GET|Get-ITGlueModel||Yes|Parameter set List|
|Models|/models|POST|New-ITGlueModel||Yes|Parameter set Create; Write|
|Models|/models|PATCH|Set-ITGlueModel||Yes|Parameter set BulkUpdate; Write|
|OperatingSystems|/operating_systems/{id}|GET|Get-ITGlueOperatingSystem||Yes|Parameter set ById|
|OperatingSystems|/operating_systems|GET|Get-ITGlueOperatingSystem||Yes|Parameter set List|
|OrganizationStatuses|/organization_statuses/{id}|GET|Get-ITGlueOrganizationStatus||Yes|Parameter set ById|
|OrganizationStatuses|/organization_statuses/{id}|PATCH|Set-ITGlueOrganizationStatus||Yes|Write|
|OrganizationStatuses|/organization_statuses/{id}|DELETE|Remove-ITGlueOrganizationStatus||Yes|Write|
|OrganizationStatuses|/organization_statuses|GET|Get-ITGlueOrganizationStatus||Yes|Parameter set List|
|OrganizationStatuses|/organization_statuses|POST|New-ITGlueOrganizationStatus||Yes|Write|
|OrganizationTypes|/organization_types/{id}|GET|Get-ITGlueOrganizationType||Yes|Parameter set ById|
|OrganizationTypes|/organization_types/{id}|PATCH|Set-ITGlueOrganizationType||Yes|Write|
|OrganizationTypes|/organization_types/{id}|DELETE|Remove-ITGlueOrganizationType||Yes|Write|
|OrganizationTypes|/organization_types|GET|Get-ITGlueOrganizationType||Yes|Parameter set List|
|OrganizationTypes|/organization_types|POST|New-ITGlueOrganizationType||Yes|Write|
|Organizations|/organizations/{id}|GET|Get-ITGlueOrganization|Invoke-OrganizationInventoryExample|Yes|Parameter set ById|
|Organizations|/organizations/{id}|PATCH|Set-ITGlueOrganization||Yes|Parameter set ById; Write|
|Checklists|/organizations/{organization_id}/relationships/checklists/{id}|GET|Get-ITGlueChecklist||Yes|Parameter set ByOrganizationById|
|Checklists|/organizations/{organization_id}/relationships/checklists/{id}|PATCH|Set-ITGlueChecklist||Yes|Parameter set ByOrganizationById; Write|
|Checklists|/organizations/{organization_id}/relationships/checklists|GET|Get-ITGlueChecklist||Yes|Parameter set ByOrganization|
|Checklists|/organizations/{organization_id}/relationships/checklists|PATCH|Set-ITGlueChecklist||Yes|Parameter set ByOrganization; Write|
|Checklists|/organizations/{organization_id}/relationships/checklists|DELETE|Remove-ITGlueChecklist||Yes|Parameter set ByOrganization; Write|
|Configurations|/organizations/{organization_id}/relationships/configurations/{id}|GET|Get-ITGlueConfiguration|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganizationById|
|Configurations|/organizations/{organization_id}/relationships/configurations/{id}|PATCH|Set-ITGlueConfiguration||Yes|Parameter set ByOrganizationById; Write|
|Configurations|/organizations/{organization_id}/relationships/configurations|GET|Get-ITGlueConfiguration|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganization|
|Configurations|/organizations/{organization_id}/relationships/configurations|POST|New-ITGlueConfiguration||Yes|Parameter set ByOrganization; Write|
|Configurations|/organizations/{organization_id}/relationships/configurations|DELETE|Remove-ITGlueConfiguration||Yes|Parameter set ByOrganization; Write|
|Contacts|/organizations/{organization_id}/relationships/contacts/{id}|GET|Get-ITGlueContact|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganizationById|
|Contacts|/organizations/{organization_id}/relationships/contacts/{id}|PATCH|Set-ITGlueContact||Yes|Parameter set ByOrganizationById; Write|
|Contacts|/organizations/{organization_id}/relationships/contacts/{id}|DELETE|Remove-ITGlueOrganizationsRelationshipsContactsById||Yes|Write|
|Contacts|/organizations/{organization_id}/relationships/contacts|GET|Get-ITGlueContact|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganization|
|Contacts|/organizations/{organization_id}/relationships/contacts|POST|New-ITGlueContact||Yes|Parameter set ByOrganization; Write|
|Contacts|/organizations/{organization_id}/relationships/contacts|DELETE|Remove-ITGlueContact||Yes|Parameter set ByOrganization; Write|
|DocumentFolders|/organizations/{organization_id}/relationships/document_folders/{id}|GET|Get-ITGlueDocumentFolder||Yes|Parameter set ByOrganizationById|
|DocumentFolders|/organizations/{organization_id}/relationships/document_folders/{id}|PATCH|Set-ITGlueDocumentFolder||Yes|Parameter set ByOrganizationById; Write|
|DocumentFolders|/organizations/{organization_id}/relationships/document_folders|GET|Get-ITGlueDocumentFolder||Yes|Parameter set ByOrganization|
|DocumentFolders|/organizations/{organization_id}/relationships/document_folders|POST|New-ITGlueDocumentFolder||Yes|Write|
|DocumentFolders|/organizations/{organization_id}/relationships/document_folders|DELETE|Remove-ITGlueDocumentFolder||Yes|Write|
|Documents|/organizations/{organization_id}/relationships/documents/{id}/publish|PATCH|Publish-ITGlueDocument||Yes|Parameter set ByOrganizationById; Write|
|Documents|/organizations/{organization_id}/relationships/documents/{id}|GET|Get-ITGlueDocument||Yes|Parameter set ByOrganizationById|
|Documents|/organizations/{organization_id}/relationships/documents/{id}|PATCH|Set-ITGlueDocument||Yes|Parameter set ByOrganizationById; Write|
|Documents|/organizations/{organization_id}/relationships/documents|GET|Get-ITGlueDocument||Yes|Parameter set ByOrganization|
|Documents|/organizations/{organization_id}/relationships/documents|POST|New-ITGlueDocument||Yes|Parameter set ByOrganization; Write|
|Documents|/organizations/{organization_id}/relationships/documents|DELETE|Remove-ITGlueDocument||Yes|Parameter set ByOrganization; Write|
|Domains|/organizations/{organization_id}/relationships/domains|GET|Get-ITGlueDomain||Yes|Parameter set ByOrganization|
|Expirations|/organizations/{organization_id}/relationships/expirations/{id}|GET|Get-ITGlueExpiration||Yes|Parameter set ByOrganizationById|
|Expirations|/organizations/{organization_id}/relationships/expirations|GET|Get-ITGlueExpiration||Yes|Parameter set ByOrganization|
|FlexibleAssets|/organizations/{organization_id}/relationships/flexible_assets|POST|New-ITGlueFlexibleAsset||Yes|Parameter set ByOrganization; Write|
|Locations|/organizations/{organization_id}/relationships/locations/{id}|GET|Get-ITGlueLocation|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganizationById|
|Locations|/organizations/{organization_id}/relationships/locations/{id}|PATCH|Set-ITGlueLocation||Yes|Parameter set ByOrganizationById; Write|
|Locations|/organizations/{organization_id}/relationships/locations/{id}|DELETE|Remove-ITGlueLocation||Yes|Parameter set ByOrganizationById; Write|
|Locations|/organizations/{organization_id}/relationships/locations|GET|Get-ITGlueLocation|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganization|
|Locations|/organizations/{organization_id}/relationships/locations|POST|New-ITGlueLocation||Yes|Parameter set ByOrganization; Write|
|PasswordFolders|/organizations/{organization_id}/relationships/password_folders/{id}|GET|Get-ITGluePasswordFolder|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganizationById|
|PasswordFolders|/organizations/{organization_id}/relationships/password_folders/{id}|PATCH|Set-ITGluePasswordFolder||Yes|Parameter set ByOrganizationById; Write|
|PasswordFolders|/organizations/{organization_id}/relationships/password_folders|GET|Get-ITGluePasswordFolder|Invoke-OrganizationInventoryExample|Yes|Parameter set ByOrganization|
|PasswordFolders|/organizations/{organization_id}/relationships/password_folders|POST|New-ITGluePasswordFolder||Yes|Write|
|PasswordFolders|/organizations/{organization_id}/relationships/password_folders|DELETE|Remove-ITGluePasswordFolder||Yes|Write|
|Passwords|/organizations/{organization_id}/relationships/passwords/{id}|GET|Get-ITGluePassword||Yes|Parameter set ByOrganizationById|
|Passwords|/organizations/{organization_id}/relationships/passwords/{id}|PATCH|Set-ITGluePassword||Yes|Parameter set ByOrganizationById; Write|
|Passwords|/organizations/{organization_id}/relationships/passwords/{id}|DELETE|Remove-ITGluePassword||Yes|Parameter set ByOrganizationById; Write|
|Passwords|/organizations/{organization_id}/relationships/passwords|GET|Get-ITGluePassword||Yes|Parameter set ByOrganization|
|Passwords|/organizations/{organization_id}/relationships/passwords|POST|New-ITGluePassword||Yes|Parameter set ByOrganization; Write|
|Organizations|/organizations|GET|Get-ITGlueOrganization|Invoke-OrganizationInventoryExample|Yes|Parameter set List|
|Organizations|/organizations|POST|New-ITGlueOrganization||Yes|Write|
|Organizations|/organizations|PATCH|Set-ITGlueOrganization||Yes|Parameter set BulkUpdate; Write|
|Organizations|/organizations|DELETE|Remove-ITGlueOrganization||Yes|Write|
|PasswordCategories|/password_categories/{id}|GET|Get-ITGluePasswordCategory||Yes|Parameter set ById|
|PasswordCategories|/password_categories/{id}|PATCH|Set-ITGluePasswordCategory||Yes|Write|
|PasswordCategories|/password_categories|GET|Get-ITGluePasswordCategory||Yes|Parameter set List|
|PasswordCategories|/password_categories|POST|New-ITGluePasswordCategory||Yes|Write|
|PasswordFolders|/password_folders|PATCH|Set-ITGluePasswordFolder||Yes|Parameter set BulkUpdate; Write|
|Passwords|/passwords/{id}|GET|Get-ITGluePassword||Yes|Parameter set ById|
|Passwords|/passwords/{id}|PATCH|Set-ITGluePassword||Yes|Parameter set ById; Write|
|Passwords|/passwords/{id}|DELETE|Remove-ITGluePassword||Yes|Parameter set ById; Write|
|Passwords|/passwords|GET|Get-ITGluePassword||Yes|Parameter set List|
|Passwords|/passwords|POST|New-ITGluePassword||Yes|Parameter set Create; Write|
|Passwords|/passwords|PATCH|Set-ITGluePassword||Yes|Parameter set BulkUpdate; Write|
|Passwords|/passwords|DELETE|Remove-ITGluePassword||Yes|Parameter set BulkDestroy; Write|
|Platforms|/platforms/{id}|GET|Get-ITGluePlatform||Yes|Parameter set ById|
|Platforms|/platforms|GET|Get-ITGluePlatform||Yes|Parameter set List|
|Regions|/regions/{id}|GET|Get-ITGlueRegion||Yes|Parameter set ById|
|Regions|/regions|GET|Get-ITGlueRegion||Yes|Parameter set List|
|UserMetrics|/user_metrics|GET|Get-ITGlueUserMetric||Yes||
|Users|/users/{id}|GET|Get-ITGlueUser||Yes|Parameter set ById|
|Users|/users/{id}|PATCH|Set-ITGlueUser||Yes|Parameter set ById; Write|
|Users|/users|GET|Get-ITGlueUser||Yes|Parameter set List|
|Users|/users|PATCH|Set-ITGlueUser||Yes|Parameter set BulkUpdate; Write|
|Attachments|/{resource_type}/{resource_id}/relationships/attachments/{id}|GET|Get-ITGlueAttachment||Yes|Parameter set ById|
|Attachments|/{resource_type}/{resource_id}/relationships/attachments/{id}|PATCH|Set-ITGlueAttachment||Yes|Write|
|Attachments|/{resource_type}/{resource_id}/relationships/attachments|GET|Get-ITGlueAttachment||Yes|Parameter set List|
|Attachments|/{resource_type}/{resource_id}/relationships/attachments|POST|New-ITGlueAttachment||Yes|Write|
|Attachments|/{resource_type}/{resource_id}/relationships/attachments|DELETE|Remove-ITGlueAttachment||Yes|Write|
|RelatedItems|/{resource_type}/{resource_id}/relationships/related_items/{id}|PATCH|Set-ITGlueRelatedItem||Yes|Write|
|RelatedItems|/{resource_type}/{resource_id}/relationships/related_items|POST|New-ITGlueRelatedItem||Yes|Write|
|RelatedItems|/{resource_type}/{resource_id}/relationships/related_items|DELETE|Remove-ITGlueRelatedItem||Yes|Write|
|ResourceAccesses|/{resource_type}/{resource_id}/relationships/resource_accesses|POST|New-ITGlueResourceAccess||Yes|Write|
|ResourceAccesses|/{resource_type}/{resource_id}/relationships/resource_accesses|PATCH|Set-ITGlueResourceAccess||Yes|Write|
|ResourceAccesses|/{resource_type}/{resource_id}/relationships/resource_accesses|DELETE|Remove-ITGlueResourceAccess||Yes|Write|
