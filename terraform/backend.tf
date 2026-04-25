terraform {
  backend "azurerm" {
    resource_group_name  = "rg-sandbox-terraform-uks-01"
    storage_account_name = "stsndbxghtfstate01"
    container_name       = "tfstate"
    # key is passed via -backend-config in the workflow (derived from repo name)
    use_azuread_auth = true
  }
}
