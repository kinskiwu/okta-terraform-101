# Values Terraform prints after apply. Filled in labs 02, 07, 09, 16 and 17.

output "dept_group_ids" {
  description = "Okta ID of each department group"
  value       = module.directory.dept_group_ids
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
