output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_it          = okta_group.departments["dept_it"].id
    dept_engineering = okta_group.departments["dept_engineering"].id
    dept_sales       = okta_group.departments["dept_sales"].id
    dept_growth      = okta_group.departments["dept_growth"].id
  }
}

output "app_salesforce_users_id" {
  description = "Okta ID of the app_salesforce_users group"
  value       = okta_group.app_salesforce_users.id
}
