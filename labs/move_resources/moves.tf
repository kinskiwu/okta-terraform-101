moved {
  from = okta_group.lab_admins
  to   = okta_group.team["lab_admins"]
}

removed {
  from = okta_group.console_group

  lifecycle {
    destroy = false
  }
}
