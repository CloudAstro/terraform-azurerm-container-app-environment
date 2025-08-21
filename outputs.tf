output "container_app_env" {
  value       = azurerm_container_app_environment.this
  description = <<DESCRIPTION
    * `name` - The name of the Container Apps Managed Environment.
    * `resource_group_name` - The name of the Resource Group where this Container App Environment exists.
    * `location` - The Azure Location where this Container App Environment exists.
    * `dapr_application_insights_connection_string` -  Application Insights connection string used by Dapr to export Service to Service communication telemetry.
    * `infrastructure_resource_group_name` - Name of the platform-managed resource group created for the Managed Environment to host infrastructure resources.
    ~> **Note:** Only valid if a `workload_profile` is specified. If `infrastructure_subnet_id` is specified, this resource group will be created in the same subscription as `infrastructure_subnet_id`.

    * `infrastructure_subnet_id` - The existing Subnet to use for the Container Apps Control Plane.
    ~> **Note:** The Subnet must have a `/21` or larger address space.

    * `internal_load_balancer_enabled` -  Should the Container Environment operate in Internal Load Balancing Mode?
    ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.

    * `zone_redundancy_enabled` - Should the Container App Environment be created with Zone Redundancy enabled?
    ~> **Note:** can only be set to `true` if `infrastructure_subnet_id` is specified.

    * `log_analytics_workspace_id` - The ID for the Log Analytics Workspace to link this Container Apps Managed Environment to.
    ~> **Note:** required if `logs_destination` is set to `log-analytics`. Cannot be set if `logs_destination` is set to `azure-monitor`.
    * `logs_destination` - Where the application logs will be saved for this Container Apps Managed Environment. Possible values include `log-analytics` and `azure-monitor`.

    * `workload_profile` - A `workload_profile` block as defined below.
      * `name` - The name of the workload profile.
      * `workload_profile_type` - Workload profile type for the workloads to run on. Possible values include `Consumption`, `D4`, `D8`, `D16`, `D32`, `E4`, `E8`, `E16` and `E32`.
      ~> **Note:** A `Consumption` type must have a name of `Consumption` and an environment may only have one `Consumption` Workload Profile.

      ~> **Note:** Defining a `Consumption` profile is optional, however, Environments created without an initial Workload Profile cannot have them added at a later time and must be recreated. Similarly, an environment created with Profiles must always have at least one defined Profile, removing all profiles will force a recreation of the resource.

      * `maximum_count` - The maximum number of instances of workload profile that can be deployed in the Container App Environment.
      * `minimum_count` - The minimum number of instances of workload profile that can be deployed in the Container App Environment.

    * `mutual_tls_enabled` - Should mutual transport layer security (mTLS) be enabled? Defaults to `false`.
    ~> **Note:** This feature is in public preview. Enabling mTLS for your applications may increase response latency and reduce maximum throughput in high-load scenarios.
    * `tags` - A map of tags to associate with the network and subnets.

    * `container_app_environment_custom_domain` - A `container_app_environment_custom_domain` block as defined below.
      * `container_app_environment_id` - The ID of the Container Apps Managed Environment.
      * `certificate_blob_base64` - The bundle of Private Key and Certificate for the Custom DNS Suffix as a base64 encoded PFX or PEM.
      * `certificate_password` - The password for the Certificate bundle.
      * `dns_suffix` - Custom DNS Suffix for the Container App Environment.

    * `container_app_environment_certificate` - A `container_app_environment_certificate` block as defined below.
      * `name` -  The name of the Container Apps Environment Certificate.
      * `container_app_environment_id` - The Container App Managed Environment ID to configure this Certificate on.
      * `certificate_blob_base64` - The Certificate Private Key as a base64 encoded PFX or PEM.
      * `certificate_password` - The password for the Certificate.

    * `lock` - A `lock` block as defined below.
      * `kind` - The type of lock. Possible values are `\"CanNotDelete\"` and `\"ReadOnly\"`.
      * `name` - The name of the lock. If not specified, a name will be generated based on the `kind` value.

    * `role_assignments` - A `role_assignments` block as defined below.
      * `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.
      * `principal_id` - ID of the principal to assign the role to.
      * `description` - The description of the role assignment.
      * `skip_service_principal_aad_check` - If set to true, skips the Azure Active Directory check for the service principal in the tenant. Defaults to false.
      * `condition` - The condition which will be used to scope the role assignment.
      * `condition_version` - The version of the condition syntax. Leave as `null` if you are not using a condition, if you are then valid values are '2.0'.
      * `delegated_managed_identity_resource_id` - The delegated Azure Resource Id which contains a Managed Identity. This field is only used in cross-tenant scenario.
      * `principal_type` - The type of the `principal_id`. Possible values are `User`, `Group` and `ServicePrincipal`. It is necessary to explicitly set this attribute when creating role assignments if the principal creating the assignment is constrained by ABAC rules that filters on the PrincipalType attribute.
      ~> Note: only set `skip_service_principal_aad_check` to true if you are assigning a role to a service principal.

    * `timeouts` - A `timeouts` block as defined below.
      * `create` - (Defaults to 30 minutes) Used when creating the Container App.
      * `delete` - (Defaults to 30 minutes) Used when deleting the Container App.
      * `read` - (Defaults to 5 minutes) Used when retrieving the Container App.
      * `update` -(Defaults to 30 minutes) Used when updating the Container App Environment Dapr Component.

  Example output:
  ```
  output "name" {
    value = module.module_name.container_app_env.name
  }
  ```
  DESCRIPTION
}

output "dapr_components" {
  value       = azurerm_container_app_environment_dapr_component.this
  description = <<DESCRIPTION
    * `name` - The name for this Dapr component.
    * `container_app_environment_id` - The ID of the Container App Managed Environment for this Dapr Component.
    * `secret_store_component` - Name of a Dapr component to retrieve component secrets from.
    * `component_type` - The Dapr Component Type. For example `state.azure.blobstorage`.
    * `version` - The version of the component.
    * `ignore_errors` - Should the Dapr sidecar to continue initialisation if the component fails to load. Defaults to `false`
    * `init_timeout` - The timeout for component initialisation as a `ISO8601` formatted string. e.g. `5s`, `2h`, `1m`. Defaults to `5s`.
    * `scopes` - A list of scopes to which this component applies.

    * `metadata` - A `metadata` block as defined below.
      * `name` - The name of the Metadata configuration item.
      * `secret_name` - The name of a secret specified in the `secrets` block that contains the value for this metadata configuration item.
      * `value` - The value for this metadata configuration item.

    * `secret` - A `secret` block as defined below.
      * `name` - The Secret name.
      * `value` - The value for this secret.

  Example output:
  ```
  output "dapr_components" {
    value = module.module_name.dapr_components.name
  }
  ```
  DESCRIPTION
}

output "storage" {
  value       = azurerm_container_app_environment_storage.this
  description = <<DESCRIPTION
    * `name` - The name for this Container App Environment Storage.
    * `container_app_environment_id` - The ID of the Container App Environment to which this storage belongs.
    * `account_name` - The Azure Storage Account in which the Share to be used is located.
    * `access_key` - The Storage Account Access Key.
    * `share_name` - The name of the Azure Storage Share to use.
    * `access_mode` - The access mode to connect this storage to the Container App. Possible values include `ReadOnly` and `ReadWrite`.

  Example output:
  ```
  output "storage" {
    value = module.module_name.storage.name
  }
  ```
  DESCRIPTION
}
