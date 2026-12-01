resource "azurerm_network_security_group" "dev-payment-nsg" {
  name                = "dev-payment-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.dev-payment-rg.name

  security_rule {
    name                       = "AllowHTTPIn"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTPSIn"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Explicitly deny all other inbound traffic from the internet
#  security_rule {
 #   name                       = "DenyAllOtherInbound"
#  priority                   = 4000
  #  direction                  = "Inbound"
 #   access                     = "Deny"
  #  protocol                   = "*"
  #  source_port_range          = "*"
  #  destination_port_range     = "*"
  #  source_address_prefix      = "Internet"
   # destination_address_prefix = "*"
  #}

  tags = {
    environment = "${var.environment}"
    project     = "payment"
  }
}