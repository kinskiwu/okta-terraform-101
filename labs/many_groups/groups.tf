resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}

# TODO: make the three department groups. Remove the # marks from the blocks below.
# resource "okta_group" "dept_engineering" {
#   name        = "dept_engineering"
#   description = "Engineering department members"
# }
#
# resource "okta_group" "dept_sales" {
#   name        = "dept_sales"
#   description = "Sales department members"
# }
#
# resource "okta_group" "dept_support" {
#   name        = "dept_support"
#   description = "Support department members"
# }
