resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}

resource "okta_group" "managed" {
  for_each = var.groups

  name        = each.key
  description = each.value
}

resource "okta_group" "app_zoom_users" {
  name = "app_zoom_users"
}

# TODO: an okta_group resource named app_salesforce_users,
#   with name "app_salesforce_users" and description "People assigned the Salesforce app".
