# Directory > Groups. Labs that fill it: Groups; Change and delete; Group attribute; Import; Move and remove; Apps; Department groups; Organize by console menu.

# Okta needs the attribute in the group profile before a group can set it, so every group depends_on the schema property.

resource "okta_group" "dept_it" {
  name                      = "dept_it"
  description               = "IT department members"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}

resource "okta_group" "dept_engineering" {
  name                      = "dept_engineering"
  description               = "Engineering department members"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}

resource "okta_group" "dept_sales" {
  name                      = "dept_sales"
  description               = "Sales department members"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}

resource "okta_group" "dept_growth" {
  name                      = "dept_growth"
  description               = "Growth department members"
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
