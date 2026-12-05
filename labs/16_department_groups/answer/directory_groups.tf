# Directory > Groups. Filled in labs 02, 03, 05, 06, 07, 09, 16 and 17.

# Okta needs the attribute in the group profile before a group can set it, so every group depends_on the schema property.

locals {
  # Okta name and description of each department group.
  departments = {
    dept_it          = "IT department members"
    dept_engineering = "Engineering department members"
    dept_sales       = "Sales department members"
    dept_growth      = "Growth department members"
  }
}

resource "okta_group" "departments" {
  for_each = local.departments

  name                      = each.key
  description               = each.value
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}

resource "okta_group" "practice_users" {
  name                      = "practice_users"
  description               = "Empty group that extra practice objects are scoped to"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}

resource "okta_group" "app_salesforce_users" {
  name                      = "app_salesforce_users"
  description               = "People assigned the Salesforce app"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}
