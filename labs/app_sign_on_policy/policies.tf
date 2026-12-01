# TODO: okta_app_signon_policy.salesforce_policy, named "Salesforce policy",
#   description "Sign-on rules for the Salesforce app".
# TODO: okta_app_signon_policy_rules.salesforce_policy_rules, with
#   policy_id okta_app_signon_policy.salesforce_policy.id and two rule blocks, both access "ALLOW", in this order:
#   "Engineering two factor rule": priority 1, factor_mode "2FA",
#     groups_included holds the id of okta_group.managed["dept_engineering"].
#   "Sales one factor rule": priority 2, factor_mode "1FA",
#     groups_included holds the id of okta_group.managed["dept_sales"].
