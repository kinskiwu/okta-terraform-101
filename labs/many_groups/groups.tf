resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}

# TODO: make one group per entry in var.groups. Remove the # marks from the block below.
# resource "okta_group" "managed" {
#   for_each = var.groups
#
#   name        = each.key
#   description = each.value
# }
