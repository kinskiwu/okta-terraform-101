# TODO: in this output, change dept_support to dept_customer_support on both sides of the =.
output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_engineering = okta_group.dept_engineering.id
    dept_sales       = okta_group.dept_sales.id
    dept_support     = okta_group.dept_support.id
  }
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
