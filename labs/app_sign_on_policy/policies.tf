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
