resource "okta_group" "team" {
  for_each = var.team_groups

  name        = each.value
  description = "Managed by Terraform"
}
