variable "name" {
  type        = string
  description = <<DESCRIPTION
  * `name` - (Required) The name of the Container Apps Managed Environment. Changing this forces a new resource to be created.

  Example Input:
  ```
  name = "container-app-environment-name"
  ```
  DESCRIPTION
}

variable "resource_group_name" {
  type        = string
  description = <<DESCRIPTION
  * `resource_group_name` - (Required) The name of the resource group in which the Container App Environment is to be created. Changing this forces a new resource to be created.

  Example Input:
  ```
  resource_group_name = "container-app-environment-rg"
  ```
  DESCRIPTION
}

variable "location" {
  type        = string
  description = <<DESCRIPTION
  * `location` - (Required) Specifies the supported Azure location where the Container App Environment is to exist. Changing this forces a new resource to be created.

  Example Input:
  ```
  location = "westeurope"
  ```
  DESCRIPTION
}

variable "dapr_application_insights_connection_string" {
  type        = string
  default     = null
  description = <<DESCRIPTION
  * `dapr_application_insights_connection_string` - (Optional) Application Insights connection string used by Dapr to export Service to Service communication telemetry. Changing this forces a new resource to be created.

  Example Input:
  ```
  dapr_application_insights_connection_string = "InstrumentationKey=00000000-0000-0000-0000-000000000000;IngestionEndpoint=https://<region>.applicationinsights.azure.com/"
  ```
  DESCRIPTION
  sensitive   = true
}

variable "infrastructure_resource_group_name" {
  type        = string
  default     = null
  description = <<DESCRIPTION
  * `infrastructure_resource_group_name` - (Optional) Name of the platform-managed resource group created for the Managed Environment to host infrastructure resources. Changing this forces a new resource to be created.

  ~> **Note:** Only valid if a `workload_profile` is specified. If `infrastructure_subnet_id` is specified, this resource group will be created in the same subscription as `infrastructure_subnet_id`.

  Example Input:
  ```
  infrastructure_resource_group_name = "rg-platform-managed-infrastructure"
  ```
  DESCRIPTION
}

variable "infrastructure_subnet_id" {
  type        = string
  default     = null
  description = <<DESCRIPTION
  * `infrastructure_subnet_id` - (Optional) The existing Subnet to use for the Container Apps Control Plane. Changing this forces a new resource to be created.

  ~> **Note:** The Subnet must have a `/21` or larger address space.

  Example Input:
  ```
  infrastructure_subnet_id = "/subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-networking/providers/Microsoft.Network/virtualNetworks/vnet-main/subnets/snet-container-apps-control-plane"
  ```
  DESCRIPTION
}

variable "internal_load_balancer_enabled" {
  type        = bool
  default     = null
  description = <<DESCRIPTION
  * `internal_load_balancer_enabled` - (Optional) Should the Container Environment operate in Internal Load Balancing Mode? Defaults to `false`. Changing this forces a new resource to be created.

  ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.

  Example Input:
  ```
  internal_load_balancer_enabled = false
  ```
  DESCRIPTION

  validation {
    condition     = ((var.internal_load_balancer_enabled == true && var.infrastructure_subnet_id != null) || ((var.internal_load_balancer_enabled == false || var.internal_load_balancer_enabled == null) && var.infrastructure_subnet_id == null))
    error_message = "internal_load_balancer_enabled can only be true if infrastructure_subnet_id is specified."
  }
}

variable "zone_redundancy_enabled" {
  type        = bool
  default     = false
  description = <<DESCRIPTION
  * `zone_redundancy_enabled` - (Optional) Should the Container App Environment be created with Zone Redundancy enabled? Defaults to `false`. Changing this forces a new resource to be created.

  ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.

  Example Input:
  ```
  zone_redundancy_enabled = false
  ```
  DESCRIPTION
}

variable "log_analytics_workspace_id" {
  type        = string
  default     = null
  description = <<DESCRIPTION
  * `log_analytics_workspace_id` - (Optional) The ID for the Log Analytics Workspace to link this Container Apps Managed Environment to.

  ~> **Note:** required if `logs_destination` is set to `log-analytics`. Cannot be set if `logs_destination` is set to `azure-monitor`.

  Example Input:
  ```
  log_analytics_workspace_id = "/subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/workspace-name"
  ```
  DESCRIPTION

  validation {
    condition     = (var.logs_destination != "log-analytics" || var.log_analytics_workspace_id != null) && (var.logs_destination != "azure-monitor" || var.log_analytics_workspace_id == null)
    error_message = "log_analytics_workspace_id is required if logs_destination is 'log-analytics' and must not be set if logs_destination is 'azure-monitor'."
  }
}

variable "logs_destination" {
  type        = string
  default     = null
  description = <<DESCRIPTION
  * `logs_destination` -(Optional) Where the application logs will be saved for this Container Apps Managed Environment. Possible values include log-analytics and azure-monitor. Omitting this value will result in logs being streamed only.

  Example Input:
  ```
  logs_destination = "log-analytics"
  ```
  DESCRIPTION

  validation {
    condition     = var.logs_destination == null ? true : contains(["log-analytics", "azure-monitor"], var.logs_destination)
    error_message = "Invalid value for logs_destination. Valid options are 'log-analytics' and 'azure-monitor'."
  }
}

variable "workload_profile" {
  type = list(object({
    name                  = string
    workload_profile_type = string
    maximum_count         = number
    minimum_count         = number
  }))
  default     = null
  description = <<DESCRIPTION
  * `workload_profile` - (Optional) A `workload_profile` block as defined below.
    * `name` - (Required) The name of the workload profile.
    * `workload_profile_type` - (Required) Workload profile type for the workloads to run on. Possible values include `Consumption`, `D4`, `D8`, `D16`, `D32`, `E4`, `E8`, `E16` and `E32`.

    ~> **Note:** A `Consumption` type must have a name of `Consumption` and an environment may only have one `Consumption` Workload Profile.

    ~> **Note:** Defining a `Consumption` profile is optional, however, Environments created without an initial Workload Profile cannot have them added at a later time and must be recreated. Similarly, an environment created with Profiles must always have at least one defined Profile, removing all profiles will force a recreation of the resource.

    * `maximum_count` - (Required) The maximum number of instances of workload profile that can be deployed in the Container App Environment.
    * `minimum_count` - (Required) The minimum number of instances of workload profile that can be deployed in the Container App Environment.

  Example Input:
  ```
  workload_profile = [
  {
    name                  = "default-workload"
    workload_profile_type = "D4"
    maximum_count         = 5
    minimum_count         = 1
  }
 ]
  ```
  DESCRIPTION

  validation {
    condition     = var.workload_profile == null ? true : can([for wp in var.workload_profile : regex("^[a-zA-Z][a-zA-Z0-9_-]{0,14}[a-zA-Z0-9]$", wp.name)])
    error_message = "Invalid value for workload_profile_name. It must start with a letter, contain only letters, numbers, underscores, or dashes, and not end with an underscore or dash. Maximum 15 characters."
  }

  validation {
    condition     = var.workload_profile == null ? true : can([for wp in var.workload_profile : index(["Consumption", "D4", "D8", "D16", "D32", "E4", "E8", "E16", "E32"], wp.workload_profile_type) >= 0])
    error_message = "Invalid value for workload_profile_type. Valid options are 'Consumption', 'D4', 'D8', 'D16', 'D32', 'E4', 'E8', 'E16', 'E32'."
  }


  validation {
    condition = var.workload_profile == null ? true : alltrue([
      for wp in var.workload_profile :
      wp.workload_profile_type != "Consumption" || wp.name == "Consumption"
    ])
    error_message = "A Consumption workload profile must have name \"Consumption\"."
  }

  validation {
    condition = var.workload_profile == null ? true : length([
      for wp in var.workload_profile : wp
      if wp.workload_profile_type == "Consumption"
    ]) <= 1
    error_message = "Only one Consumption workload profile is allowed."
  }
}

variable "mutual_tls_enabled" {
  type        = bool
  default     = false
  description = <<DESCRIPTION
  * `mutual_tls_enabled` - (Optional) Should mutual transport layer security (mTLS) be enabled? Defaults to `false`.

  ~> **Note:** This feature is in public preview. Enabling mTLS for your applications may increase response latency and reduce maximum throughput in high-load scenarios.

  Example Input:
  ```
  peer_authentication_enabled = false
  ```
  DESCRIPTION
}

variable "tags" {
  type        = map(string)
  default     = null
  description = <<DESCRIPTION
  * `tags` - (Optional) A map of tags to associate with the network and subnets.

  Example Input:
  ```
  tags = {
    "environment" = "production"
    "department"  = "IT"
  }
  ```
  DESCRIPTION
}

variable "container_app_environment_custom_domain" {
  type = map(object({
    container_app_environment_id = string
    certificate_blob_base64      = string
    certificate_password         = string
    dns_suffix                   = string
  }))
  default     = null
  description = <<DESCRIPTION
  * `container_app_environment_custom_domain` - (Optional) A `container_app_environment_custom_domain` block as defined below.
    * `container_app_environment_id` - (Required) The ID of the Container Apps Managed Environment. Changing this forces a new resource to be created.
    * `certificate_blob_base64` - (Required) The bundle of Private Key and Certificate for the Custom DNS Suffix as a base64 encoded PFX or PEM.
    * `certificate_password` - (Required) The password for the Certificate bundle.
    * `dns_suffix` - (Required) Custom DNS Suffix for the Container App Environment.

  Example Input:
  ```
  container_app_environment_custom_domain = {
    custom_domain_1 = {
      container_app_environment_id = azurerm_container_app_environment.example.id
      certificate_blob_base64      = filebase64("testacc.pfx")
      certificate_password         = "TestAcc"
      dns_suffix                   = "acceptancetest.contoso.com"
    }
  }
  ```
  DESCRIPTION
}

variable "container_app_environment_certificate" {
  type = map(object({
    name                         = string
    container_app_environment_id = string
    certificate_blob_base64      = string
    certificate_password         = string
  }))
  default     = null
  description = <<DESCRIPTION
  * `container_app_environment_certificate` - (Optional) A `container_app_environment_certificate` block as defined below.
    * `name` - (Required) The name of the Container Apps Environment Certificate. Changing this forces a new resource to be created.
    * `container_app_environment_id` - (Required) The Container App Managed Environment ID to configure this Certificate on. Changing this forces a new resource to be created.
    * `certificate_blob_base64` - (Required) The Certificate Private Key as a base64 encoded PFX or PEM. Changing this forces a new resource to be created.
    * `certificate_password` - (Required) The password for the Certificate. Changing this forces a new resource to be created.

  Example Input:
  ```
  container_app_environment_certificate {
    environment_certificate = {
      name                         = "myfriendlyname"
      container_app_environment_id = azurerm_container_app_environment.example.id
      certificate_blob             = filebase64("path/to/certificate_file.pfx")
      certificate_password         = "$3cretSqu1rreL"
    }
  }
  ```
  DESCRIPTION
}

variable "identity" {
  type = object({
    type         = string
    identity_ids = optional(list(string))
  })
  default     = null
  description = <<DESCRIPTION
  * `identity` - (Optional) An `identity` block as detailed below.
    * `system_assigned` - (Required) The type of managed identity to assign. Possible values are `SystemAssigned`, `UserAssigned`, and `SystemAssigned, UserAssigned` (to enable both).
    * `identity_ids` - (Optional) - A list of one or more Resource IDs for User Assigned Managed identities to assign. Required when `type` is set to `UserAssigned` or `SystemAssigned, UserAssigned`.

  Example Inputs:
  ```
  managed_identities = {
    system_assigned            = true
    user_assigned_resource_ids = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/my-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/my-identity"
  }
  ```
  DESCRIPTION
}

variable "lock" {
  type = object({
    kind = string
    name = optional(string, null)
  })
  default     = null
  description = <<DESCRIPTION
  * `lock` - (Optional) A `lock` block as defined below.
    * `kind` - (Required) The type of lock. Possible values are `\"CanNotDelete\"` and `\"ReadOnly\"`.
    * `name` - (Optional) The name of the lock. If not specified, a name will be generated based on the `kind` value. Changing this forces the creation of a new resource.

  Example Input:
  ```
  lock = {
  kind = "CanNotDelete"
  name = "my-resource-lock"
 }
  ```
  DESCRIPTION

  validation {
    condition     = var.lock != null ? contains(["CanNotDelete", "ReadOnly"], var.lock.kind) : true
    error_message = "Lock kind must be either `\"CanNotDelete\"` or `\"ReadOnly\"`."
  }
}

variable "role_assignments" {
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    description                            = optional(string)
    skip_service_principal_aad_check       = optional(bool, false)
    condition                              = optional(string)
    condition_version                      = optional(string)
    delegated_managed_identity_resource_id = optional(string)
  }))
  default     = null
  description = <<DESCRIPTION
  * `role_assignments` - (Optional) A `role_assignments` block as defined below.
    * `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.
    * `principal_id` - The ID of the principal to assign the role to.
    * `description` - (Optional) The description of the role assignment.
    * `skip_service_principal_aad_check` - (Optional) If set to true, skips the Azure Active Directory check for the service principal in the tenant. Defaults to false.
    * `condition` - (Optional) The condition which will be used to scope the role assignment.
    * `condition_version` - (Optional) The version of the condition syntax. Leave as `null` if you are not using a condition, if you are then valid values are '2.0'.
    * `delegated_managed_identity_resource_id` - (Optional) The delegated Azure Resource Id which contains a Managed Identity. Changing this forces a new resource to be created. This field is only used in cross-tenant scenario.
    * `principal_type` - (Optional) The type of the `principal_id`. Possible values are `User`, `Group` and `ServicePrincipal`. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.

    ~> **Note:** only set `skip_service_principal_aad_check` to true if you are assigning a role to a service principal.

  Example Input:
  ```
  role_assignments = {
  "assignment1" = {
    role_definition_id_or_name             = "Contributor"
    principal_id                           = "11111111-2222-3333-4444-555555555555"
    description                            = "Granting contributor access"
    skip_service_principal_aad_check       = false
    condition                              = null
    condition_version                      = null
    delegated_managed_identity_resource_id = null
    principal_type                         = "User"
  },
  "assignment2" = {
    role_definition_id_or_name             = "Reader"
    principal_id                           = "66666666-7777-8888-9999-000000000000"
    skip_service_principal_aad_check       = true
    principal_type                         = "ServicePrincipal"
  }
 }
  ```
  DESCRIPTION
}

variable "timeouts" {
  type = object({
    create = optional(string, "30m")
    delete = optional(string, "30m")
    read   = optional(string, "5m")
    update = optional(string, "30m")
  })
  default     = null
  description = <<DESCRIPTION
  * `timeouts` - (Optional) A `timeouts` block as defined below.
    * `create` - (Defaults to 30 minutes) Used when creating the Container App Environment.
    * `delete` - (Defaults to 30 minutes) Used when deleting the Container App Environment.
    * `read` - (Defaults to 5 minutes) Used when retrieving the Container App Environment.
    * `update` -(Defaults to 30 minutes) Used when updating the Container App Environment.
  Example Input:
  ```
  timeouts = {
    create = "45m"
    delete = "30m"
    read   = "10m"
    update = "40m"
  }
  ```
  DESCRIPTION
}
