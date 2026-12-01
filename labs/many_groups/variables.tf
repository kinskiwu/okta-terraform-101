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

# TODO: add the groups variable. Remove the # marks from the block below.
# variable "groups" {
#   description = "Groups to create: key is the group name in Okta, value is what the group is for"
#   type        = map(string)
#   default = {
#     dept_engineering = "Engineering department members"
#     dept_sales       = "Sales department members"
#     dept_support     = "Support department members"
#   }
# }
