# Values Terraform prints after apply. Filled in labs 02, 07, 09, 16 and 17.

output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_it          = okta_group.dept_it.id
    dept_engineering = okta_group.dept_engineering.id
    dept_sales       = okta_group.dept_sales.id
    dept_growth      = okta_group.dept_growth.id
  }
}
