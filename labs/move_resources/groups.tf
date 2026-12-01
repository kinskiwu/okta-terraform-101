# TODO: delete this okta_admins block, and add okta_admins to the groups default in variables.tf.
resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}

resource "okta_group" "managed" {
  for_each = var.groups

  name        = each.key
  description = each.value
}

# TODO: delete this app_zoom_users block. The removed block in moves.tf keeps the group in Okta.
resource "okta_group" "app_zoom_users" {
  name = "app_zoom_users"
}

resource "okta_group" "app_salesforce_users" {
  name        = "app_salesforce_users"
  description = "People assigned the Salesforce app"
}
