resource "azurerm_resource_group" "dev-payment-rg" {
  name     = "${var.environment}-payment-rg"
  location = var.location


  tags = {
    environment = "${var.environment}"
    project     = "payment"
  }
}
