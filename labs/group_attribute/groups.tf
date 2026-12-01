resource "okta_group" "managed" {
  for_each = var.groups

  name        = each.key
  description = each.value
  # TODO: custom_profile_attributes = jsonencode({ managedByTerraform = true }), and
  #   depends_on okta_group_schema_property.managed_by_terraform.
}

resource "okta_group" "app_salesforce_users" {
  name        = "app_salesforce_users"
  description = "People assigned the Salesforce app"
  # TODO: custom_profile_attributes = jsonencode({ managedByTerraform = true }), and
  #   depends_on okta_group_schema_property.managed_by_terraform.
}
