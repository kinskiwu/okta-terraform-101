# Directory > Groups. Labs that fill it: Groups; Change and delete; Group attribute; Import; Move and remove; Apps; Department groups; Organize by console menu.

resource "okta_group" "dept_it" {
  name        = "dept_it"
  description = "IT department members"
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

resource "okta_group" "practice_users" {
  name        = "practice_users"
  description = "Empty group that extra practice objects are scoped to"
}
