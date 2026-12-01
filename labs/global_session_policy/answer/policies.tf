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
    groups_included = [okta_group.managed["dept_engineering"].id]
  }

  rule {
    name            = "Sales one factor rule"
    priority        = 2
    access          = "ALLOW"
    factor_mode     = "1FA"
    groups_included = [okta_group.managed["dept_sales"].id]
  }
}

resource "okta_policy_signon" "engineering_session_policy" {
  name            = "Engineering session policy"
  description     = "Global session rules for dept_engineering only"
  status          = "ACTIVE"
  priority        = 1
  groups_included = [okta_group.managed["dept_engineering"].id]
}

resource "okta_policy_rule_signon" "engineering_off_network_rule" {
  policy_id          = okta_policy_signon.engineering_session_policy.id
  name               = "Engineering off network rule"
  priority           = 1
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "OFF_NETWORK"
  mfa_required       = true
  mfa_prompt         = "SESSION"
  mfa_lifetime       = 15
  session_lifetime   = 240
}

resource "okta_policy_rule_signon" "engineering_anywhere_rule" {
  policy_id          = okta_policy_signon.engineering_session_policy.id
  name               = "Engineering anywhere rule"
  priority           = 2
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "ANYWHERE"
  session_lifetime   = 480

  # Terraform ignores priority when ordering creates, so this creates rule 1 first.
  depends_on = [okta_policy_rule_signon.engineering_off_network_rule]
}
