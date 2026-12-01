output "managed_group_ids" {
  description = "Okta ID of each group in the groups variable"
  value       = { for name, group in okta_group.managed : name => group.id }
}

# TODO: an output named everyone_group_id, with description
#   "Okta ID of the built-in Everyone group, read but not managed".
#   Its value is the id of data.okta_group.everyone.
