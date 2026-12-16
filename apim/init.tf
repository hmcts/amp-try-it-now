terraform {
  required_version = ">= 1.16.1, < 2.0.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.81.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "3.6.3"
    }
  }
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}
