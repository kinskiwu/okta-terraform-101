resource "okta_group" "managed" {
  for_each = var.groups

  name                      = each.key
  description               = each.value
  custom_profile_attributes = jsonencode({ managedByTerraform = true })

  # Okta needs the attribute in the group profile before a group can set it.
  depends_on = [okta_group_schema_property.managed_by_terraform]
}

resource "okta_group" "app_salesforce_users" {
  name                      = "app_salesforce_users"
  description               = "People assigned the Salesforce app"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })

  # Okta needs the attribute in the group profile before a group can set it.
  depends_on = [okta_group_schema_property.managed_by_terraform]
}

resource "okta_group" "app_zendesk_users" {
  name                      = "app_zendesk_users"
  description               = "People assigned the Zendesk app"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })

  # Okta needs the attribute in the group profile before a group can set it.
  depends_on = [okta_group_schema_property.managed_by_terraform]
}
