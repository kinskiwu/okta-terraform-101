# Security > Authentication Policies. Labs that fill it: Sign-on policies; Department groups; Organize by console menu.

resource "okta_app_signon_policy" "salesforce_policy" {
  name        = "Salesforce policy"
  description = "Sign-on rules for the Salesforce app"
}

resource "okta_app_signon_policy_rules" "salesforce_policy_rules" {
  policy_id = okta_app_signon_policy.salesforce_policy.id

  rule {
    name            = "Engineering two factor rule"
    priority        = 1
    access          = "ALLOW"
    factor_mode     = "2FA"
    groups_included = [module.directory.dept_group_ids["dept_engineering"]]
  }

  rule {
    name            = "Sales one factor rule"
    priority        = 2
    access          = "ALLOW"
    factor_mode     = "1FA"
    groups_included = [module.directory.dept_group_ids["dept_sales"]]
  }
}
