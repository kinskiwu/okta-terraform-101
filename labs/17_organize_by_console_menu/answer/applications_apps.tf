# Applications and Resources > Applications. Labs that fill it: Apps; Console-owned settings; Sign-on policies; Organize by console menu.

resource "okta_app_oauth" "salesforce" {
  label                 = "Salesforce"
  type                  = "web"
  grant_types           = ["authorization_code"]
  response_types        = ["code"]
  redirect_uris         = ["http://localhost:8080/authorization-code/callback"]
  omit_secret           = true
  authentication_policy = okta_app_signon_policy.salesforce_policy.id

  # The Salesforce team adds redirect URIs in the Admin Console, so Terraform ignores them after create.
  lifecycle {
    ignore_changes = [redirect_uris]
  }
}

resource "okta_app_group_assignments" "salesforce" {
  app_id = okta_app_oauth.salesforce.id

  group {
    id = module.directory.app_salesforce_users_id
  }
}

data "okta_group" "everyone" {
  name = "Everyone"
  type = "BUILT_IN"
}
