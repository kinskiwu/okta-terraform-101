output "managed_group_ids" {
  description = "Okta ID of each group in the groups variable"
  value       = { for name, group in okta_group.managed : name => group.id }
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
