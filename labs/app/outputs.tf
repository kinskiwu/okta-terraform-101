output "team_group_ids" {
  description = "Okta ID of each team group"
  value       = { for key, group in okta_group.team : key => group.id }
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
