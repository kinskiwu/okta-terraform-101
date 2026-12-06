# Values you set in terraform.tfvars. You read it in Setup; Network zones adds office_cidr.

variable "org_name" {
  description = "Org name from the tenant URL, without -admin, for example integrator-1234567"
  type        = string
}

variable "base_url" {
  description = "Domain from the tenant URL, for example okta.com"
  type        = string
}

variable "client_id" {
  description = "Client ID of the okta-terraform-101 service app"
  type        = string
}

variable "private_key_id" {
  description = "Key ID (kid) of the service app's public key"
  type        = string
}

variable "office_cidr" {
  description = "Office public IP range in CIDR form, for example 203.0.113.0/24"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.office_cidr))
    error_message = "office_cidr must be an IPv4 range in CIDR form, such as 203.0.113.0/24."
  }
}
