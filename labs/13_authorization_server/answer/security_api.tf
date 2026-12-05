# Security > API, Authorization Servers tab. Lab that fills it: Authorization server.

resource "okta_auth_server" "expense_api" {
  name        = "Expense API"
  description = "Issues tokens for the Expense API"
  audiences   = ["api://expense-api"]

  # Terraform refuses any plan that would delete this server.
  lifecycle {
    prevent_destroy = true
  }
}

resource "okta_auth_server_scope" "expenses_read" {
  auth_server_id = okta_auth_server.expense_api.id
  name           = "expenses.read"
}

resource "okta_auth_server_claim" "email" {
  auth_server_id = okta_auth_server.expense_api.id
  name           = "email"
  claim_type     = "RESOURCE"
  value          = "user.email"
}

resource "okta_auth_server_policy" "expense_api_policy" {
  auth_server_id   = okta_auth_server.expense_api.id
  name             = "Expense API policy"
  description      = "Who can get tokens for the Expense API"
  priority         = 1
  client_whitelist = ["ALL_CLIENTS"]
}

# practice_users has no members, so this rule lets no one get a token.
resource "okta_auth_server_policy_rule" "practice_users_rule" {
  auth_server_id       = okta_auth_server.expense_api.id
  policy_id            = okta_auth_server_policy.expense_api_policy.id
  name                 = "Practice users rule"
  priority             = 1
  grant_type_whitelist = ["authorization_code"]
  group_whitelist      = [okta_group.practice_users.id]
}
