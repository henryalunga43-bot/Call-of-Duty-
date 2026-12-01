resource "azurerm_virtual_network" "dev_payment_vnet" {
  name                = "${var.environment}-payment-vnet"
  location            = var.location
  resource_group_name = azurerm_resource_group.dev-payment-rg.name
  address_space       = ["10.0.0.0/16"]

  tags = {
    environment = "${var.environment}"
    project     = "payment"
  }
}

resource "azurerm_subnet" "dev_payment_subnet" {
  name                 = "${var.environment}-payment-subnet"
  resource_group_name  = azurerm_resource_group.dev-payment-rg.name
  virtual_network_name = azurerm_virtual_network.dev_payment_vnet.name
  address_prefixes     = ["10.0.0.0/24"]
}

#This resource links the network security group to the subnet
resource "azurerm_subnet_network_security_group_association" "payment_nsg_assoc" {
  subnet_id                 = azurerm_subnet.dev_payment_subnet.id
  network_security_group_id = azurerm_network_security_group.dev-payment-nsg.id
}