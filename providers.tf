terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.15.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = "40273d1c-573f-4fb4-8c52-d22d05f82e7a"
  tenant_id       = "abaada66-8b8e-4b1b-8ac5-726d34ddd13c" 
}