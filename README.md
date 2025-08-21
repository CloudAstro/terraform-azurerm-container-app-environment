<!-- BEGINNING OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
# Azure Container Apps Environment Terraform Module

[![Changelog](https://img.shields.io/badge/changelog-release-green.svg)](CHANGELOG.md) [![Notice](https://img.shields.io/badge/notice-copyright-blue.svg)](NOTICE) [![MIT License](https://img.shields.io/badge/license-MIT-orange.svg)](LICENSE) [![OpenTofu Registry](https://img.shields.io/badge/opentofu-registry-yellow.svg)](https://search.opentofu.org/module/CloudAstro/container-app-environment/azurerm/)

This module manages the creation and configuration of an Azure Container App Environment. It supports network isolation, Azure Virtual Network integration, Dapr components,storage configuration, scaling, and secure communication for containerized applications.

## Features

- **Managed Environment for Container Apps:** Deploy and manage Azure Container Apps with minimal infrastructure overhead.
- **Dapr Component Integration:** Register and manage Dapr components for building stateful and stateless microservices.
- **Networking and Security:** Enable network isolation and Azure Virtual Network integration for secure connectivity and network policies.
- **Storage Configuration:** Manage Azure Storage shares integrated into the environment for persistent storage needs.
- **Scalability and Monitoring:** Support autoscaling of container workloads and integrate with monitoring solutions for enhanced insights.
- **Flexible Configurations:** Configure custom tags, Dapr settings, and other options to tailor the environment to your needs.

## Example Usage

This example provisions an Azure Container App Environment with Dapr enabled, storage configured and custom tags for environment tracking.

```hcl
resource "azurerm_resource_group" "rg" {
  name     = "rg-container-app-example"
  location = "germanywestcentral"
}

resource "azurerm_user_assigned_identity" "this" {
  location            = azurerm_resource_group.rg.location
  name                = "example-user"
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-env"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "this" {
  name                 = "snet-env"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = ["10.0.8.0/21"]

  delegation {
    name = "delegation-to-container-apps"

    service_delegation {
      name = "Microsoft.App/environments"

      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action",
      ]
    }
  }
}

module "container_app_env" {
  source = "../.."

  name                               = "example-container-app-env"
  resource_group_name                = azurerm_resource_group.rg.name
  location                           = azurerm_resource_group.rg.location
  infrastructure_resource_group_name = "rg-infra-shared"
  mutual_tls_enabled                 = true
  tags = {
    environment = "dev"
    owner       = "team-x"
  }

  identity = {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.this.id]
  }

  infrastructure_subnet_id       = azurerm_subnet.this.id
  internal_load_balancer_enabled = true
  zone_redundancy_enabled        = true

  workload_profile = [
    {
      name                  = "custom-profile"
      workload_profile_type = "D4"
      minimum_count         = 1
      maximum_count         = 3
    }
  ]

  container_app_environment_storage = {
    "storage1" = {
      name         = "storage1"
      account_name = "mystorageaccount"
      access_key   = "testAccessKey"
      share_name   = "fileshare1"
      access_mode  = "ReadWrite"
    }
  }

  container_app_environment_dapr_component = {
    "dapr-component1" = {
      name           = "dapr-component1"
      component_type = "state.azure.blobstorage"
      version        = "v1"
      ignore_errors  = false
      init_timeout   = "30s"
      scopes         = ["myapp"]

      metadata = [
        {
          name  = "storageAccountName"
          value = "mystorageaccount"
        }
      ]

      secret = [
        {
          name  = "storageaccountkey"
          value = "Test!SecretKey"
        }
      ]
    }
  }
}
```
<!-- markdownlint-disable MD033 -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.9.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 4.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | >= 4.0.0 |

## Resources

| Name | Type |
|------|------|
| [azurerm_container_app_environment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment) | resource |
| [azurerm_container_app_environment_certificate.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment_certificate) | resource |
| [azurerm_container_app_environment_custom_domain.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment_custom_domain) | resource |
| [azurerm_container_app_environment_dapr_component.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment_dapr_component) | resource |
| [azurerm_container_app_environment_storage.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment_storage) | resource |
| [azurerm_management_lock.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/management_lock) | resource |
| [azurerm_role_assignment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |

<!-- markdownlint-disable MD013 -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_location"></a> [location](#input\_location) | * `location` - (Required) Specifies the supported Azure location where the Container App Environment is to exist. Changing this forces a new resource to be created.<br/><br/>  Example Input:<pre>location = "westeurope"</pre> | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | * `name` - (Required) The name of the Container Apps Managed Environment. Changing this forces a new resource to be created.<br/><br/>  Example Input:<pre>name = "container-app-environment-name"</pre> | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | * `resource_group_name` - (Required) The name of the resource group in which the Container App Environment is to be created. Changing this forces a new resource to be created.<br/><br/>  Example Input:<pre>resource_group_name = "container-app-environment-rg"</pre> | `string` | n/a | yes |
| <a name="input_container_app_environment_certificate"></a> [container\_app\_environment\_certificate](#input\_container\_app\_environment\_certificate) | * `container_app_environment_certificate` - (Optional) A `container_app_environment_certificate` block as defined below.<br/>    * `name` - (Required) The name of the Container Apps Environment Certificate. Changing this forces a new resource to be created.<br/>    * `container_app_environment_id` - (Required) The Container App Managed Environment ID to configure this Certificate on. Changing this forces a new resource to be created.<br/>    * `certificate_blob_base64` - (Required) The Certificate Private Key as a base64 encoded PFX or PEM. Changing this forces a new resource to be created.<br/>    * `certificate_password` - (Required) The password for the Certificate. Changing this forces a new resource to be created.<br/><br/>  Example Input:<pre>container_app_environment_certificate {<br/>    environment_certificate = {<br/>      name                         = "myfriendlyname"<br/>      container_app_environment_id = azurerm_container_app_environment.example.id<br/>      certificate_blob             = filebase64("path/to/certificate_file.pfx")<br/>      certificate_password         = "$3cretSqu1rreL"<br/>    }<br/>  }</pre> | <pre>map(object({<br/>    name                         = string<br/>    container_app_environment_id = string<br/>    certificate_blob_base64      = string<br/>    certificate_password         = string<br/>  }))</pre> | `null` | no |
| <a name="input_container_app_environment_custom_domain"></a> [container\_app\_environment\_custom\_domain](#input\_container\_app\_environment\_custom\_domain) | * `container_app_environment_custom_domain` - (Optional) A `container_app_environment_custom_domain` block as defined below.<br/>    * `container_app_environment_id` - (Required) The ID of the Container Apps Managed Environment. Changing this forces a new resource to be created.<br/>    * `certificate_blob_base64` - (Required) The bundle of Private Key and Certificate for the Custom DNS Suffix as a base64 encoded PFX or PEM.<br/>    * `certificate_password` - (Required) The password for the Certificate bundle.<br/>    * `dns_suffix` - (Required) Custom DNS Suffix for the Container App Environment.<br/><br/>  Example Input:<pre>container_app_environment_custom_domain = {<br/>    custom_domain_1 = {<br/>      container_app_environment_id = azurerm_container_app_environment.example.id<br/>      certificate_blob_base64      = filebase64("testacc.pfx")<br/>      certificate_password         = "TestAcc"<br/>      dns_suffix                   = "acceptancetest.contoso.com"<br/>    }<br/>  }</pre> | <pre>map(object({<br/>    container_app_environment_id = string<br/>    certificate_blob_base64      = string<br/>    certificate_password         = string<br/>    dns_suffix                   = string<br/>  }))</pre> | `null` | no |
| <a name="input_container_app_environment_dapr_component"></a> [container\_app\_environment\_dapr\_component](#input\_container\_app\_environment\_dapr\_component) | * `container_app_environment_dapr_component` - (Optional) A `container_app_environment_dapr_component` block as defined below.<br/>    * `name` - (Required) The name for this Dapr component. Changing this forces a new resource to be created.<br/>    * `container_app_environment_id` - (Required) The ID of the Container App Managed Environment for this Dapr Component. Changing this forces a new resource to be created.<br/>    * `secret_store_component` - (Optional) Name of a Dapr component to retrieve component secrets from.<br/>    * `component_type` - (Required) The Dapr Component Type. For example `state.azure.blobstorage`. Changing this forces a new resource to be created.<br/>    * `version` - (Required) The version of the component.<br/>    * `ignore_errors` - (Optional) Should the Dapr sidecar to continue initialisation if the component fails to load. Defaults to `false`<br/>    * `init_timeout` - (Optional) The timeout for component initialisation as a `ISO8601` formatted string. e.g. `5s`, `2h`, `1m`. Defaults to `5s`.<br/>    * `scopes` - (Optional) A list of scopes to which this component applies.<br/><br/>    ~> **Note:** See the official docs for more information at https://learn.microsoft.com/en-us/azure/container-apps/dapr-overview?tabs=bicep1%2Cyaml#component-scopes<br/><br/>  * `metadata` - (Optional) A `metadata` block as defined below.<br/>    * `name` - (Required) The name of the Metadata configuration item.<br/>    * `secret_name` - (Optional) The name of a secret specified in the `secrets` block that contains the value for this metadata configuration item.<br/>    * `value` - (Optional) The value for this metadata configuration item.<br/>  * `secret` - (Optional) A `secret` block as defined below.<br/>    * `name` - (Required) The Secret name.<br/>    * `value` - (Required) The value for this secret.<br/><br/>  Example Input:<pre>container_app_environment_dapr_component = {<br/>    component1 = {<br/>      name                         = "example-dapr-component"<br/>      container_app_environment_id = azurerm_container_app_environment.this.id<br/>      component_type               = "state.azure.blobstorage"<br/>      version                      = "v1"<br/>      ignore_errors                = false<br/>      init_timeout                 = "5s"<br/>      scopes                       = ["app1", "app2"]<br/><br/>      metadata = [<br/>        {<br/>          name  = "accountName"<br/>          value = "myBlobAccount"<br/>        },<br/>        {<br/>          name        = "accountKey"<br/>          secret_name = "blob-storage-key"<br/>        }<br/>      ]<br/><br/>      secret = [<br/>        {<br/>          name  = "blob-storage-key"<br/>          value = "superSecretBlobKey"<br/>        }<br/>      ]<br/>    }<br/>  }</pre> | <pre>map(object({<br/>    name           = string<br/>    component_type = string<br/>    version        = string<br/>    ignore_errors  = optional(bool, false)<br/>    init_timeout   = optional(string, "5s")<br/>    metadata = optional(list(object({<br/>      name        = string<br/>      secret_name = optional(string)<br/>      value       = optional(string)<br/>    })))<br/>    scopes = optional(list(string))<br/>    secret = optional(set(object({<br/>      name  = string<br/>      value = string<br/>    })))<br/>  }))</pre> | `null` | no |
| <a name="input_container_app_environment_storage"></a> [container\_app\_environment\_storage](#input\_container\_app\_environment\_storage) | * `container_app_environment_storage` - (Optional) A `container_app_environment_storage` block as defined below.<br/>    * `name` - (Required) The name for this Container App Environment Storage. Changing this forces a new resource to be created.<br/>    * `container_app_environment_id` - (Required) The ID of the Container App Environment to which this storage belongs. Changing this forces a new resource to be created.<br/>    * `account_name` - (Required) The Azure Storage Account in which the Share to be used is located. Changing this forces a new resource to be created.<br/>    * `access_key` - (Required) The Storage Account Access Key.<br/>    * `share_name` - (Required) The name of the Azure Storage Share to use. Changing this forces a new resource to be created.<br/>    * `access_mode` - (Required) The access mode to connect this storage to the Container App. Possible values include `ReadOnly` and `ReadWrite`. Changing this forces a new resource to be created.<br/>    * `nfs_server_url` -  (Optional) The NFS server to use for the Azure File Share, the format will be yourstorageaccountname.file.core.windows.net. Changing this forces a new resource to be created.<br/><br/>  Example Input:<pre>container_app_environment_storage = {<br/>    storage1 = {<br/>      name                         = "mycontainerappstorage"<br/>      container_app_environment_id = azurerm_container_app_environment.this.id<br/>      account_name                 = azurerm_storage_account.example.name<br/>      access_key                   = azurerm_storage_account.example.primary_access_key<br/>      share_name                   = azurerm_storage_share.example.name<br/>      access_mode                  = "ReadOnly"<br/>    }<br/>  }</pre> | <pre>map(object({<br/>    name           = string<br/>    account_name   = string<br/>    access_key     = string<br/>    share_name     = string<br/>    access_mode    = string<br/>    nfs_server_url = optional(string)<br/>  }))</pre> | `null` | no |
| <a name="input_dapr_application_insights_connection_string"></a> [dapr\_application\_insights\_connection\_string](#input\_dapr\_application\_insights\_connection\_string) | * `dapr_application_insights_connection_string` - (Optional) Application Insights connection string used by Dapr to export Service to Service communication telemetry. Changing this forces a new resource to be created.<br/><br/>  Example Input:<pre>dapr_application_insights_connection_string = "InstrumentationKey=00000000-0000-0000-0000-000000000000;IngestionEndpoint=https://<region>.applicationinsights.azure.com/"</pre> | `string` | `null` | no |
| <a name="input_identity"></a> [identity](#input\_identity) | * `identity` - (Optional) An `identity` block as detailed below.<br/>    * `system_assigned` - (Required) The type of managed identity to assign. Possible values are `SystemAssigned`, `UserAssigned`, and `SystemAssigned, UserAssigned` (to enable both).<br/>    * `identity_ids` - (Optional) - A list of one or more Resource IDs for User Assigned Managed identities to assign. Required when `type` is set to `UserAssigned` or `SystemAssigned, UserAssigned`.<br/><br/>  Example Inputs:<pre>managed_identities = {<br/>    system_assigned            = true<br/>    user_assigned_resource_ids = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/my-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/my-identity"<br/>  }</pre> | <pre>object({<br/>    type         = string<br/>    identity_ids = optional(list(string))<br/>  })</pre> | `null` | no |
| <a name="input_infrastructure_resource_group_name"></a> [infrastructure\_resource\_group\_name](#input\_infrastructure\_resource\_group\_name) | * `infrastructure_resource_group_name` - (Optional) Name of the platform-managed resource group created for the Managed Environment to host infrastructure resources. Changing this forces a new resource to be created.<br/><br/>  ~> **Note:** Only valid if a `workload_profile` is specified. If `infrastructure_subnet_id` is specified, this resource group will be created in the same subscription as `infrastructure_subnet_id`.<br/><br/>  Example Input:<pre>infrastructure_resource_group_name = "rg-platform-managed-infrastructure"</pre> | `string` | `null` | no |
| <a name="input_infrastructure_subnet_id"></a> [infrastructure\_subnet\_id](#input\_infrastructure\_subnet\_id) | * `infrastructure_subnet_id` - (Optional) The existing Subnet to use for the Container Apps Control Plane. Changing this forces a new resource to be created.<br/><br/>  ~> **Note:** The Subnet must have a `/21` or larger address space.<br/><br/>  Example Input:<pre>infrastructure_subnet_id = "/subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-networking/providers/Microsoft.Network/virtualNetworks/vnet-main/subnets/snet-container-apps-control-plane"</pre> | `string` | `null` | no |
| <a name="input_internal_load_balancer_enabled"></a> [internal\_load\_balancer\_enabled](#input\_internal\_load\_balancer\_enabled) | * `internal_load_balancer_enabled` - (Optional) Should the Container Environment operate in Internal Load Balancing Mode? Defaults to `false`. Changing this forces a new resource to be created.<br/><br/>  ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.<br/><br/>  Example Input:<pre>internal_load_balancer_enabled = false</pre> | `bool` | `null` | no |
| <a name="input_lock"></a> [lock](#input\_lock) | * `lock` - (Optional) A `lock` block as defined below.<br/>    * `kind` - (Required) The type of lock. Possible values are `\"CanNotDelete\"` and `\"ReadOnly\"`.<br/>    * `name` - (Optional) The name of the lock. If not specified, a name will be generated based on the `kind` value. Changing this forces the creation of a new resource.<br/><br/>  Example Input:<pre>lock = {<br/>  kind = "CanNotDelete"<br/>  name = "my-resource-lock"<br/> }</pre> | <pre>object({<br/>    kind = string<br/>    name = optional(string, null)<br/>  })</pre> | `null` | no |
| <a name="input_log_analytics_workspace_id"></a> [log\_analytics\_workspace\_id](#input\_log\_analytics\_workspace\_id) | * `log_analytics_workspace_id` - (Optional) The ID for the Log Analytics Workspace to link this Container Apps Managed Environment to.<br/><br/>  ~> **Note:** required if `logs_destination` is set to `log-analytics`. Cannot be set if `logs_destination` is set to `azure-monitor`.<br/><br/>  Example Input:<pre>log_analytics_workspace_id = "/subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/workspace-name"</pre> | `string` | `null` | no |
| <a name="input_logs_destination"></a> [logs\_destination](#input\_logs\_destination) | * `logs_destination` -(Optional) Where the application logs will be saved for this Container Apps Managed Environment. Possible values include log-analytics and azure-monitor. Omitting this value will result in logs being streamed only.<br/><br/>  Example Input:<pre>logs_destination = "log-analytics"</pre> | `string` | `null` | no |
| <a name="input_mutual_tls_enabled"></a> [mutual\_tls\_enabled](#input\_mutual\_tls\_enabled) | * `mutual_tls_enabled` - (Optional) Should mutual transport layer security (mTLS) be enabled? Defaults to `false`.<br/><br/>  ~> **Note:** This feature is in public preview. Enabling mTLS for your applications may increase response latency and reduce maximum throughput in high-load scenarios.<br/><br/>  Example Input:<pre>peer_authentication_enabled = false</pre> | `bool` | `false` | no |
| <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments) | * `role_assignments` - (Optional) A `role_assignments` block as defined below.<br/>    * `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.<br/>    * `principal_id` - The ID of the principal to assign the role to.<br/>    * `description` - (Optional) The description of the role assignment.<br/>    * `skip_service_principal_aad_check` - (Optional) If set to true, skips the Azure Active Directory check for the service principal in the tenant. Defaults to false.<br/>    * `condition` - (Optional) The condition which will be used to scope the role assignment.<br/>    * `condition_version` - (Optional) The version of the condition syntax. Leave as `null` if you are not using a condition, if you are then valid values are '2.0'.<br/>    * `delegated_managed_identity_resource_id` - (Optional) The delegated Azure Resource Id which contains a Managed Identity. Changing this forces a new resource to be created. This field is only used in cross-tenant scenario.<br/>    * `principal_type` - (Optional) The type of the `principal_id`. Possible values are `User`, `Group` and `ServicePrincipal`. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.<br/><br/>    ~> **Note:** only set `skip_service_principal_aad_check` to true if you are assigning a role to a service principal.<br/><br/>  Example Input:<pre>role_assignments = {<br/>  "assignment1" = {<br/>    role_definition_id_or_name             = "Contributor"<br/>    principal_id                           = "11111111-2222-3333-4444-555555555555"<br/>    description                            = "Granting contributor access"<br/>    skip_service_principal_aad_check       = false<br/>    condition                              = null<br/>    condition_version                      = null<br/>    delegated_managed_identity_resource_id = null<br/>    principal_type                         = "User"<br/>  },<br/>  "assignment2" = {<br/>    role_definition_id_or_name             = "Reader"<br/>    principal_id                           = "66666666-7777-8888-9999-000000000000"<br/>    skip_service_principal_aad_check       = true<br/>    principal_type                         = "ServicePrincipal"<br/>  }<br/> }</pre> | <pre>map(object({<br/>    role_definition_id_or_name             = string<br/>    principal_id                           = string<br/>    description                            = optional(string)<br/>    skip_service_principal_aad_check       = optional(bool, false)<br/>    condition                              = optional(string)<br/>    condition_version                      = optional(string)<br/>    delegated_managed_identity_resource_id = optional(string)<br/>  }))</pre> | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | * `tags` - (Optional) A map of tags to associate with the network and subnets.<br/><br/>  Example Input:<pre>tags = {<br/>    "environment" = "production"<br/>    "department"  = "IT"<br/>  }</pre> | `map(string)` | `null` | no |
| <a name="input_timeouts"></a> [timeouts](#input\_timeouts) | * `timeouts` - (Optional) A `timeouts` block as defined below.<br/>    * `create` - (Defaults to 30 minutes) Used when creating the Container App Environment.<br/>    * `delete` - (Defaults to 30 minutes) Used when deleting the Container App Environment.<br/>    * `read` - (Defaults to 5 minutes) Used when retrieving the Container App Environment.<br/>    * `update` -(Defaults to 30 minutes) Used when updating the Container App Environment.<br/>  Example Input:<pre>timeouts = {<br/>    create = "45m"<br/>    delete = "30m"<br/>    read   = "10m"<br/>    update = "40m"<br/>  }</pre> | <pre>object({<br/>    create = optional(string, "30m")<br/>    delete = optional(string, "30m")<br/>    read   = optional(string, "5m")<br/>    update = optional(string, "30m")<br/>  })</pre> | `null` | no |
| <a name="input_workload_profile"></a> [workload\_profile](#input\_workload\_profile) | * `workload_profile` - (Optional) A `workload_profile` block as defined below.<br/>    * `name` - (Required) The name of the workload profile.<br/>    * `workload_profile_type` - (Required) Workload profile type for the workloads to run on. Possible values include `Consumption`, `D4`, `D8`, `D16`, `D32`, `E4`, `E8`, `E16` and `E32`.<br/><br/>    ~> **Note:** A `Consumption` type must have a name of `Consumption` and an environment may only have one `Consumption` Workload Profile.<br/><br/>    ~> **Note:** Defining a `Consumption` profile is optional, however, Environments created without an initial Workload Profile cannot have them added at a later time and must be recreated. Similarly, an environment created with Profiles must always have at least one defined Profile, removing all profiles will force a recreation of the resource.<br/><br/>    * `maximum_count` - (Required) The maximum number of instances of workload profile that can be deployed in the Container App Environment.<br/>    * `minimum_count` - (Required) The minimum number of instances of workload profile that can be deployed in the Container App Environment.<br/><br/>  Example Input:<pre>workload_profile = [<br/>  {<br/>    name                  = "default-workload"<br/>    workload_profile_type = "D4"<br/>    maximum_count         = 5<br/>    minimum_count         = 1<br/>  }<br/> ]</pre> | <pre>list(object({<br/>    name                  = string<br/>    workload_profile_type = string<br/>    maximum_count         = number<br/>    minimum_count         = number<br/>  }))</pre> | `null` | no |
| <a name="input_zone_redundancy_enabled"></a> [zone\_redundancy\_enabled](#input\_zone\_redundancy\_enabled) | * `zone_redundancy_enabled` - (Optional) Should the Container App Environment be created with Zone Redundancy enabled? Defaults to `false`. Changing this forces a new resource to be created.<br/><br/>  ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.<br/><br/>  Example Input:<pre>zone_redundancy_enabled = false</pre> | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_container_app_env"></a> [container\_app\_env](#output\_container\_app\_env) | * `name` - The name of the Container Apps Managed Environment.<br/>    * `resource_group_name` - The name of the Resource Group where this Container App Environment exists.<br/>    * `location` - The Azure Location where this Container App Environment exists.<br/>    * `dapr_application_insights_connection_string` -  Application Insights connection string used by Dapr to export Service to Service communication telemetry.<br/>    * `infrastructure_resource_group_name` - Name of the platform-managed resource group created for the Managed Environment to host infrastructure resources.<br/>    ~> **Note:** Only valid if a `workload_profile` is specified. If `infrastructure_subnet_id` is specified, this resource group will be created in the same subscription as `infrastructure_subnet_id`.<br/><br/>    * `infrastructure_subnet_id` - The existing Subnet to use for the Container Apps Control Plane.<br/>    ~> **Note:** The Subnet must have a `/21` or larger address space.<br/><br/>    * `internal_load_balancer_enabled` -  Should the Container Environment operate in Internal Load Balancing Mode?<br/>    ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.<br/><br/>    * `zone_redundancy_enabled` - Should the Container App Environment be created with Zone Redundancy enabled?<br/>    ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.<br/><br/>    * `log_analytics_workspace_id` - The ID for the Log Analytics Workspace to link this Container Apps Managed Environment to.<br/>    ~> **Note:** required if `logs_destination` is set to `log-analytics`. Cannot be set if `logs_destination` is set to `azure-monitor`.<br/>    * `logs_destination` - Where the application logs will be saved for this Container Apps Managed Environment. Possible values include `log-analytics` and `azure-monitor`.<br/><br/>    * `workload_profile` - A `workload_profile` block as defined below.<br/>      * `name` - The name of the workload profile.<br/>      * `workload_profile_type` - Workload profile type for the workloads to run on. Possible values include `Consumption`, `D4`, `D8`, `D16`, `D32`, `E4`, `E8`, `E16` and `E32`.<br/>      ~> **Note:** A `Consumption` type must have a name of `Consumption` and an environment may only have one `Consumption` Workload Profile.<br/><br/>      ~> **Note:** Defining a `Consumption` profile is optional, however, Environments created without an initial Workload Profile cannot have them added at a later time and must be recreated. Similarly, an environment created with Profiles must always have at least one defined Profile, removing all profiles will force a recreation of the resource.<br/><br/>      * `maximum_count` - The maximum number of instances of workload profile that can be deployed in the Container App Environment.<br/>      * `minimum_count` - The minimum number of instances of workload profile that can be deployed in the Container App Environment.<br/><br/>    * `mutual_tls_enabled` - Should mutual transport layer security (mTLS) be enabled? Defaults to `false`.<br/>    ~> **Note:** This feature is in public preview. Enabling mTLS for your applications may increase response latency and reduce maximum throughput in high-load scenarios.<br/>    * `tags` - A map of tags to associate with the network and subnets.<br/><br/>    * `container_app_environment_custom_domain` - A `container_app_environment_custom_domain` block as defined below.<br/>      * `container_app_environment_id` - The ID of the Container Apps Managed Environment.<br/>      * `certificate_blob_base64` - The bundle of Private Key and Certificate for the Custom DNS Suffix as a base64 encoded PFX or PEM.<br/>      * `certificate_password` - The password for the Certificate bundle.<br/>      * `dns_suffix` - Custom DNS Suffix for the Container App Environment.<br/><br/>    * `container_app_environment_certificate` - A `container_app_environment_certificate` block as defined below.<br/>      * `name` -  The name of the Container Apps Environment Certificate.<br/>      * `container_app_environment_id` - The Container App Managed Environment ID to configure this Certificate on.<br/>      * `certificate_blob_base64` - The Certificate Private Key as a base64 encoded PFX or PEM.<br/>      * `certificate_password` - The password for the Certificate.<br/><br/>    * `lock` - A `lock` block as defined below.<br/>      * `kind` - The type of lock. Possible values are `\"CanNotDelete\"` and `\"ReadOnly\"`.<br/>      * `name` - The name of the lock. If not specified, a name will be generated based on the `kind` value.<br/><br/>    * `role_assignments` - A `role_assignments` block as defined below.<br/>      * `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.<br/>      * `principal_id` - ID of the principal to assign the role to.<br/>      * `description` - The description of the role assignment.<br/>      * `skip_service_principal_aad_check` - If set to true, skips the Azure Active Directory check for the service principal in the tenant. Defaults to false.<br/>      * `condition` - The condition which will be used to scope the role assignment.<br/>      * `condition_version` - The version of the condition syntax. Leave as `null` if you are not using a condition, if you are then valid values are '2.0'.<br/>      * `delegated_managed_identity_resource_id` - The delegated Azure Resource Id which contains a Managed Identity. This field is only used in cross-tenant scenario.<br/>      * `principal_type` - The type of the `principal_id`. Possible values are `User`, `Group` and `ServicePrincipal`. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.<br/>      ~> Note: only set `skip_service_principal_aad_check` to true if you are assigning a role to a service principal.<br/><br/>    * `timeouts` - A `timeouts` block as defined below.<br/>      * `create` - (Defaults to 30 minutes) Used when creating the Container App.<br/>      * `delete` - (Defaults to 30 minutes) Used when deleting the Container App.<br/>      * `read` - (Defaults to 5 minutes) Used when retrieving the Container App.<br/>      * `update` -(Defaults to 30 minutes) Used when updating the Container App Environment Dapr Component.<br/><br/>  Example output:<pre>output "name" {<br/>    value = module.module_name.container_app_env.name<br/>  }</pre> |
| <a name="output_dapr_components"></a> [dapr\_components](#output\_dapr\_components) | * `name` - The name for this Dapr component.<br/>    * `container_app_environment_id` - The ID of the Container App Managed Environment for this Dapr Component.<br/>    * `secret_store_component` - Name of a Dapr component to retrieve component secrets from.<br/>    * `component_type` - The Dapr Component Type. For example `state.azure.blobstorage`.<br/>    * `version` - The version of the component.<br/>    * `ignore_errors` - Should the Dapr sidecar to continue initialisation if the component fails to load. Defaults to `false`<br/>    * `init_timeout` - The timeout for component initialisation as a `ISO8601` formatted string. e.g. `5s`, `2h`, `1m`. Defaults to `5s`.<br/>    * `scopes` - A list of scopes to which this component applies.<br/><br/>    * `metadata` - A `metadata` block as defined below.<br/>      * `name` - The name of the Metadata configuration item.<br/>      * `secret_name` - The name of a secret specified in the `secrets` block that contains the value for this metadata configuration item.<br/>      * `value` - The value for this metadata configuration item.<br/><br/>    * `secret` - A `secret` block as defined below.<br/>      * `name` - The Secret name.<br/>      * `value` - The value for this secret.<br/><br/>  Example output:<pre>output "dapr_components" {<br/>    value = module.module_name.dapr_components.name<br/>  }</pre> |
| <a name="output_storage"></a> [storage](#output\_storage) | * `name` - The name for this Container App Environment Storage.<br/>    * `container_app_environment_id` - The ID of the Container App Environment to which this storage belongs.<br/>    * `account_name` - The Azure Storage Account in which the Share to be used is located.<br/>    * `access_key` - The Storage Account Access Key.<br/>    * `share_name` - The name of the Azure Storage Share to use.<br/>    * `access_mode` - The access mode to connect this storage to the Container App. Possible values include `ReadOnly` and `ReadWrite`.<br/><br/>  Example output:<pre>output "storage" {<br/>    value = module.module_name.storage.name<br/>  }</pre> |

## Modules

No modules.

## Additional Information
For more details about Azure Container Apps and configuring managed environments, refer to the [Azure Container Apps documentation](https://learn.microsoft.com/en-us/azure/container-apps/). This module is designed to manage an Azure Container App Environment, a managed environment that enables deploying and managing containerized applications and Dapr components without needing direct infrastructure oversight.

## Resources
- [AzureRM Terraform Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment)
- [Azure Container Apps Overview](https://learn.microsoft.com/en-us/azure/container-apps/overview)
- [Dapr for Azure Container Apps](https://learn.microsoft.com/en-us/azure/container-apps/dapr-overview?tabs=bicep1%2Cyaml#component-scopes)

## Notes
- Ensure container\_app\_environment\_id matches the intended resource group and region for consistency.
- Enable vnet\_integration only when virtual network connectivity is required for secure communication.
- Use dapr\_enabled to support microservices with state management, pub/sub, or secure service-to-service communication.
- Regularly monitor and validate environment settings, including networking, storage, and monitoring configurations, for optimal performance and security.
- Apply least privilege principles by restricting network and role assignments to the minimum necessary.
- Organize Dapr components, storage, and network resources efficiently to reduce deployment time and complexity.
- Validate your Terraform configuration to ensure the Container App Environment and related resources are correctly created and integrated.

## License
This module is licensed under the MIT License. See the [LICENSE](./LICENSE) file for more details.
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->