# Configure the Terraform runtime requirements.
terraform {  
  required_version = ">= 1.3.0"
  
  required_providers {
    # Azure Resource Manager provider and version
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0" 
    }
  }
}

# Define providers and their config params
provider "azurerm" {
  # Leave the features block empty to accept all defaults
  features {}
}

resource "azurerm_resource_group" "rg" {
  name     = "${var.labelPrefix}-H09-RG"
  location = var.region
}

resource "azurerm_kubernetes_cluster" "aks_cluster" {
  name                = "${var.labelPrefix}-H09-AKS-Cluster"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = "kaga0008h09"

  default_node_pool {
    name        = "default"
    node_count  = 1
    min_count   = 1
    max_count   = 3
    auto_scaling_enabled = true
    vm_size     = "Standard_B2s"
  }

  identity {
    type = "SystemAssigned"
  }

}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.aks_cluster.kube_config[0].client_certificate
  sensitive = true
}

output "kube_config" {
  value = azurerm_kubernetes_cluster.aks_cluster.kube_config_raw

  sensitive = true
}