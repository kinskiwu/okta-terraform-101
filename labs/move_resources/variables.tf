variable "org_name" {
  description = "Org name from the tenant URL, without -admin, for example integrator-1234567"
  type        = string
}

variable "base_url" {
  description = "Domain from the tenant URL, for example okta.com"
  type        = string
}

variable "client_id" {
  description = "Client ID of the Terraform service app"
  type        = string
}

variable "private_key_id" {
  description = "Key ID (kid) of the service app's public key"
  type        = string
}

variable "team_groups" {
  description = "Team groups to create: key used in Terraform, value is the group name in Okta"
  type        = map(string)
  default = {
    engineering = "Engineering"
    sales       = "Sales"
    support     = "Support"
    lab_admins  = "Lab Admins"
  }
}
