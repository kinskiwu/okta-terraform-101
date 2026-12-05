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

resource "okta_group" "app_salesforce_users" {
  name        = "app_salesforce_users"
  description = "People assigned the Salesforce app"
}
