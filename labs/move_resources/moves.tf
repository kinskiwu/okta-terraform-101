moved {
  from = okta_group.okta_admins
  to   = okta_group.managed["okta_admins"]
}

removed {
  from = okta_group.app_zoom_users

  lifecycle {
    destroy = false
  }
}
