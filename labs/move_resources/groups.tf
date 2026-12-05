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

# TODO: rename this group to dept_customer_support. Change the block name and name to
#   dept_customer_support, and the description to "Customer Support department members".
resource "okta_group" "dept_support" {
  name        = "dept_support"
  description = "Support department members"
}

# TODO: delete this app_zoom_users block. The removed block in moves.tf keeps the group in Okta.
resource "okta_group" "app_zoom_users" {
  name = "app_zoom_users"
}

resource "okta_group" "app_salesforce_users" {
  name        = "app_salesforce_users"
  description = "People assigned the Salesforce app"
}
