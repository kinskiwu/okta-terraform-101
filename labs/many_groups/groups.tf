resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}

resource "okta_group" "managed" {
  for_each = var.groups

  name        = each.key
  description = each.value
}
