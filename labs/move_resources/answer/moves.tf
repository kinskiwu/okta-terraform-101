moved {
  from = okta_group.dept_marketing
  to   = okta_group.dept_growth
}

removed {
  from = okta_group.app_zoom_users

  lifecycle {
    destroy = false
  }
}
