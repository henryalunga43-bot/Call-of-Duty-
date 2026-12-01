#backend.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "terraform_state_file"             # <-- UPDATE THIS
    storage_account_name = "terraformstatefile243"           # <-- UPDATE THIS
    container_name       = "terraformfile"            # <-- UPDATE if you used a different container name
    key                  = "dev_payments.tfstate" # Name of the state file
  }
}