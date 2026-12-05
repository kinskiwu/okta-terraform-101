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

resource "okta_group" "dept_marketing" {
  name        = "dept_marketing"
  description = "Marketing department members"
}

resource "okta_group" "app_zoom_users" {
  name = "app_zoom_users"
}

# TODO: an okta_group resource named app_salesforce_users,
#   with name "app_salesforce_users" and description "People assigned the Salesforce app".
