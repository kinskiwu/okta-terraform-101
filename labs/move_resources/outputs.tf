# TODO: in this output, change dept_marketing to dept_growth on both sides of the =.
output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_engineering = okta_group.dept_engineering.id
    dept_sales       = okta_group.dept_sales.id
    dept_marketing   = okta_group.dept_marketing.id
  }
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
