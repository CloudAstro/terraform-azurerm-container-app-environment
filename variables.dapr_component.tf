variable "container_app_environment_dapr_component" {
  type = map(object({
    name           = string
    component_type = string
    version        = string
    ignore_errors  = optional(bool, false)
    init_timeout   = optional(string, "5s")
    metadata = optional(list(object({
      name        = string
      secret_name = optional(string)
      value       = optional(string)
    })))
    scopes = optional(list(string))
    secret = optional(set(object({
      name  = string
      value = string
    })))
  }))
  default     = null
  description = <<DESCRIPTION
  * `container_app_environment_dapr_component` - (Optional) A `container_app_environment_dapr_component` block as defined below.
    * `name` - (Required) The name for this Dapr component. Changing this forces a new resource to be created.
    * `container_app_environment_id` - (Required) The ID of the Container App Managed Environment for this Dapr Component. Changing this forces a new resource to be created.
    * `secret_store_component` - (Optional) Name of a Dapr component to retrieve component secrets from.
    * `component_type` - (Required) The Dapr Component Type. For example `state.azure.blobstorage`. Changing this forces a new resource to be created.
    * `version` - (Required) The version of the component.
    * `ignore_errors` - (Optional) Should the Dapr sidecar to continue initialisation if the component fails to load. Defaults to `false`
    * `init_timeout` - (Optional) The timeout for component initialisation as a `ISO8601` formatted string. e.g. `5s`, `2h`, `1m`. Defaults to `5s`.
    * `scopes` - (Optional) A list of scopes to which this component applies.

    ~> **Note:** See the official docs for more information at https://learn.microsoft.com/en-us/azure/container-apps/dapr-overview?tabs=bicep1%2Cyaml#component-scopes

  * `metadata` - (Optional) A `metadata` block as defined below.
    * `name` - (Required) The name of the Metadata configuration item.
    * `secret_name` - (Optional) The name of a secret specified in the `secrets` block that contains the value for this metadata configuration item.
    * `value` - (Optional) The value for this metadata configuration item.
  * `secret` - (Optional) A `secret` block as defined below.
    * `name` - (Required) The Secret name.
    * `value` - (Required) The value for this secret.

  Example Input:
  ```
  container_app_environment_dapr_component = {
    component1 = {
      name                         = "example-dapr-component"
      container_app_environment_id = azurerm_container_app_environment.this.id
      component_type               = "state.azure.blobstorage"
      version                      = "v1"
      ignore_errors                = false
      init_timeout                 = "5s"
      scopes                       = ["app1", "app2"]

      metadata = [
        {
          name  = "accountName"
          value = "myBlobAccount"
        },
        {
          name        = "accountKey"
          secret_name = "blob-storage-key"
        }
      ]

      secret = [
        {
          name  = "blob-storage-key"
          value = "superSecretBlobKey"
        }
      ]
    }
  }
  ```
  DESCRIPTION
  validation {
    condition = var.container_app_environment_dapr_component == null ? true : alltrue([
    for component in var.container_app_environment_dapr_component : component.init_timeout == null || can(regex("^([0-9]+[smhdw])+$", component.init_timeout))])
    error_message = "init_timeout must be a valid ISO8601 duration string (e.g., '5s', '2h', '1m')."
  }

  validation {
    condition = var.container_app_environment_dapr_component == null ? true : alltrue([
      for component in var.container_app_environment_dapr_component :
      component.init_timeout == null || can(regex("^([0-9]+[smhdw])+$", component.init_timeout))
    ])
    error_message = "init_timeout must be a valid ISO8601 duration string (e.g., '5s', '2h', '1m')."
  }
}
