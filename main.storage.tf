resource "azurerm_container_app_environment_storage" "this" {
  for_each = var.container_app_environment_storage == null ? {} : var.container_app_environment_storage

  name                         = each.value.name
  container_app_environment_id = azurerm_container_app_environment.this.id
  account_name                 = each.value.account_name
  access_key                   = each.value.access_key
  share_name                   = each.value.share_name
  access_mode                  = each.value.access_mode
  nfs_server_url               = each.value.nfs_server_url

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}
