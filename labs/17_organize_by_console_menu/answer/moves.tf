moved {
  from = okta_group.departments
  to   = module.directory.okta_group.departments
}

moved {
  from = okta_group.app_salesforce_users
  to   = module.directory.okta_group.app_salesforce_users
}

moved {
  from = okta_group_rule.dept_engineering_rule
  to   = module.directory.okta_group_rule.dept_engineering_rule
}

moved {
  from = okta_group_schema_property.managed_by_terraform
  to   = module.directory.okta_group_schema_property.managed_by_terraform
}
