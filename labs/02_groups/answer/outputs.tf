# Values Terraform prints after apply. Labs that fill it: Groups; Move and remove; Apps; Department groups; Organize by console menu.

output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_it          = okta_group.dept_it.id
    dept_engineering = okta_group.dept_engineering.id
    dept_sales       = okta_group.dept_sales.id
    dept_marketing   = okta_group.dept_marketing.id
  }
}
