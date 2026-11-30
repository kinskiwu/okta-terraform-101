output "team_group_ids" {
  description = "Okta ID of each team group"
  value       = { for key, group in okta_group.team : key => group.id }
}
