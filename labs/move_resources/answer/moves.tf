moved {
  from = okta_group.dept_support
  to   = okta_group.dept_customer_support
}

removed {
  from = okta_group.app_zoom_users

  lifecycle {
    destroy = false
  }
}
