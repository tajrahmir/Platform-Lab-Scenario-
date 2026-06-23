terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Create a resource group
resource "azurerm_resource_group" "lab" {
  name     = "rg-platform-lab-prod"
  location = "East US"
}

# Create a secure container registry to hold your images
resource "azurerm_container_registry" "acr" {
  name                = "acrlabplatformunique" # Must be globally unique, change this slightly
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  sku                 = "Basic"
  admin_enabled       = true
}

# Define the container instance that runs your application
resource "azurerm_container_group" "aci" {
  name                = "aci-platform-app"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  ip_address_type     = "Public"
  dns_name_label      = "platform-lab-app" # Must be globally unique, change this slightly
  os_type             = "Linux"

  container {
    name   = "webserver"
    image  = "mcr.microsoft.com/azuredocs/aci-helloworld:latest" # Start with a test image
    cpu    = "0.5"
    memory = "1.5"

    ports {
      port     = 80
      protocol = "TCP"
    }
  }
}

output "container_url" {
  value = "http://${azurerm_container_group.aci.fqdn}"
}
