# variables.tf
variable "environment" {
  description = "The deployment environment (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"  # Default value
}

variable "location" {
  type        = string
  default     = "Southeast Asia"
}

# "${var.environment}-payment-rg"
# dev-payment-rg"