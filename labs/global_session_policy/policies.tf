resource "okta_app_signon_policy" "lab_web_app" {
  name        = "Lab Web App Policy"
  description = "Sign-on rules for Lab Web App"
}

resource "okta_app_signon_policy_rules" "lab_web_app" {
  policy_id = okta_app_signon_policy.lab_web_app.id

  rule {
    name            = "Engineering two factors"
    priority        = 1
    access          = "ALLOW"
    factor_mode     = "2FA"
    groups_included = [okta_group.team["engineering"].id]
  }

  rule {
    name            = "Sales one factor"
    priority        = 2
    access          = "ALLOW"
    factor_mode     = "1FA"
    groups_included = [okta_group.team["sales"].id]
  }
}

resource "okta_policy_signon" "engineering" {
  name            = "Engineering Sessions"
  description     = "Global session rules for the Engineering team group only"
  status          = "ACTIVE"
  priority        = 1
  groups_included = [okta_group.team["engineering"].id]
}

resource "okta_policy_rule_signon" "engineering_first" {
  policy_id          = okta_policy_signon.engineering.id
  name               = "Engineering off network"
  priority           = 1
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "OFF_NETWORK"
  mfa_required       = true
  mfa_prompt         = "SESSION"
  mfa_lifetime       = 15
  session_lifetime   = 240
}

resource "okta_policy_rule_signon" "engineering_second" {
  policy_id          = okta_policy_signon.engineering.id
  name               = "Engineering anywhere"
  priority           = 2
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "ANYWHERE"
  session_lifetime   = 480

  # Terraform ignores priority when ordering creates, so Okta must get rule 1 first.
  depends_on = [okta_policy_rule_signon.engineering_first]
}
