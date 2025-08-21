resource "azurerm_resource_group" "rg" {
  name     = "rg-container-app-example"
  location = "germanywestcentral"
}

module "container_app_env" {
  source = "../.."

  name                = "example-container-app-env"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}
