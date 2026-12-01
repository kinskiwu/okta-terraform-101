output "managed_group_ids" {
  description = "Okta ID of each group in the groups variable"
  value       = { for name, group in okta_group.managed : name => group.id }
}
