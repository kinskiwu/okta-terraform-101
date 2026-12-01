resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}

resource "okta_group" "managed" {
  for_each = var.groups

  name        = each.key
  description = each.value
}

# TODO: paste the okta_group "app_zoom_users" block from generated.tf here.
#   Keep only name = "app_zoom_users" and delete every line set to null.
