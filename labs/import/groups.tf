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

# TODO: paste the okta_group "app_zoom_users" block from generated.tf here.
#   Keep only name = "app_zoom_users" and delete every line set to null.
