resource "okta_app_oauth" "salesforce" {
  label          = "Salesforce"
  type           = "web"
  grant_types    = ["authorization_code"]
  response_types = ["code"]
  redirect_uris  = ["http://localhost:8080/authorization-code/callback"]
  omit_secret    = true
  # TODO: authentication_policy, the id of okta_app_signon_policy.salesforce_policy.
}

resource "okta_app_group_assignments" "salesforce" {
  app_id = okta_app_oauth.salesforce.id

  group {
    id = okta_group.app_salesforce_users.id
  }
}

data "okta_group" "everyone" {
  name = "Everyone"
  type = "BUILT_IN"
}
