# Values Terraform prints after apply. Labs that fill it: Groups; Move and remove; Apps; Department groups; Organize by console menu.

output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_it          = okta_group.departments["dept_it"].id
    dept_engineering = okta_group.departments["dept_engineering"].id
    dept_sales       = okta_group.departments["dept_sales"].id
    dept_growth      = okta_group.departments["dept_growth"].id
  }
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
