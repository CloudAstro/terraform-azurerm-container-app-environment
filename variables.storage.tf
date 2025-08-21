variable "container_app_environment_storage" {
  type = map(object({
    name           = string
    account_name   = string
    access_key     = string
    share_name     = string
    access_mode    = string
    nfs_server_url = optional(string)
  }))
  default     = null
  description = <<DESCRIPTION
  * `container_app_environment_storage` - (Optional) A `container_app_environment_storage` block as defined below.
    * `name` - (Required) The name for this Container App Environment Storage. Changing this forces a new resource to be created.
    * `container_app_environment_id` - (Required) The ID of the Container App Environment to which this storage belongs. Changing this forces a new resource to be created.
    * `account_name` - (Required) The Azure Storage Account in which the Share to be used is located. Changing this forces a new resource to be created.
    * `access_key` - (Required) The Storage Account Access Key.
    * `share_name` - (Required) The name of the Azure Storage Share to use. Changing this forces a new resource to be created.
    * `access_mode` - (Required) The access mode to connect this storage to the Container App. Possible values include `ReadOnly` and `ReadWrite`. Changing this forces a new resource to be created.
    * `nfs_server_url` -  (Optional) The NFS server to use for the Azure File Share, the format will be yourstorageaccountname.file.core.windows.net. Changing this forces a new resource to be created.

  Example Input:
  ```
  container_app_environment_storage = {
    storage1 = {
      name                         = "mycontainerappstorage"
      container_app_environment_id = azurerm_container_app_environment.this.id
      account_name                 = azurerm_storage_account.example.name
      access_key                   = azurerm_storage_account.example.primary_access_key
      share_name                   = azurerm_storage_share.example.name
      access_mode                  = "ReadOnly"
    }
  }
  ```
  DESCRIPTION
  validation {
    condition = var.container_app_environment_storage == null ? true : alltrue([
      for storage in var.container_app_environment_storage : storage.access_mode == "ReadOnly" || storage.access_mode == "ReadWrite"
    ])
    error_message = "The access_mode must be either 'ReadOnly' or 'ReadWrite'."
  }
}
