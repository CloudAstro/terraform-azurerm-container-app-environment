resource "azurerm_resource_group" "rg" {
  name     = "rg-container-app-example"
  location = "germanywestcentral"
}

resource "azurerm_user_assigned_identity" "this" {
  location            = azurerm_resource_group.rg.location
  name                = "example-user"
  resource_group_name = azurerm_resource_group.rg.name
}

module "vnet" {
  source              = "CloudAstro/virtual-network/azurerm"
  name                = "vnet-env"
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
}

module "subnet" {
  source               = "CloudAstro/subnet/azurerm"
  name                 = "snet-env"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = module.vnet.virtual_network.name
  address_prefixes     = ["10.0.8.0/21"]
  delegation = [{
    name = "delegation-to-container-apps"
    service_delegation = {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action",
      ]
    }
  }]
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

  infrastructure_subnet_id       = module.subnet.subnet.id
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
