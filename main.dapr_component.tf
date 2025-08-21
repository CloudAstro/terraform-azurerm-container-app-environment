resource "azurerm_container_app_environment_dapr_component" "this" {
  for_each = var.container_app_environment_dapr_component == null ? {} : var.container_app_environment_dapr_component

  container_app_environment_id = azurerm_container_app_environment.this.id
  name                         = each.value.name
  component_type               = each.value.component_type
  version                      = each.value.version
  ignore_errors                = each.value.ignore_errors
  init_timeout                 = each.value.init_timeout
  scopes                       = each.value.scopes

  dynamic "metadata" {
    for_each = each.value.metadata != null ? each.value.metadata : []

    content {
      name        = metadata.value.name
      secret_name = metadata.value.secret_name
      value       = metadata.value.value
    }
  }

  dynamic "secret" {
    for_each = each.value.secret != null ? each.value.secret : []

    content {
      name  = secret.value.name
      value = secret.value.value
    }
  }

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
