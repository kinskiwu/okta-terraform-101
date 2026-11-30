resource "okta_group" "lab_admins" {
  name        = "Lab Admins"
  description = "Managed by Terraform"
}

resource "okta_group" "team" {
  for_each = var.team_groups

  name        = each.value
  description = "Managed by Terraform"
}

resource "okta_group" "console_group" {
  name = "Console Group"
}
