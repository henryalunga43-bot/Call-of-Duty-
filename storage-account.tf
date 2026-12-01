resource "azurerm_storage_account" "devpaymentstorageaccount" {
  name                     = "${var.environment}-payment-storage"
  resource_group_name      = azurerm_resource_group.dev-payment-rg.name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    environment = "${var.environment}"
    project     = "payment"
  }
}

resource "azurerm_storage_account_static_website" "devpaymentstorageaccount" {
  storage_account_id = azurerm_storage_account.devpaymentstorageaccount.id
  index_document     = "index.html"
  error_404_document = "404.html"
}