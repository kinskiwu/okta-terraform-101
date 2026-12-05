# TODO: in every block below, add custom_profile_attributes = jsonencode({ managedByTerraform = true })
#   and depends_on = [okta_group_schema_property.managed_by_terraform].

resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}

resource "okta_group" "dept_engineering" {
  name        = "dept_engineering"
  description = "Engineering department members"
}

resource "okta_group" "dept_sales" {
  name        = "dept_sales"
  description = "Sales department members"
}

resource "okta_group" "dept_customer_support" {
  name        = "dept_customer_support"
  description = "Customer Support department members"
}

resource "okta_group" "app_salesforce_users" {
  name        = "app_salesforce_users"
  description = "People assigned the Salesforce app"
}
