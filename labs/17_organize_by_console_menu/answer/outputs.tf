# Values Terraform prints after apply. Labs that fill it: Groups; Move and remove; Apps; Department groups; Organize by console menu.

output "dept_group_ids" {
  description = "Okta ID of each department group"
  value       = module.directory.dept_group_ids
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
