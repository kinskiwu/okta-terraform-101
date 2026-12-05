output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_engineering = okta_group.dept_engineering.id
    dept_sales       = okta_group.dept_sales.id
    dept_marketing   = okta_group.dept_marketing.id
  }
}

# TODO: an output named everyone_group_id, with description
#   "Okta ID of the built-in Everyone group, read but not managed".
#   Its value is the id of data.okta_group.everyone.
