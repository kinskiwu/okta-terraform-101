resource "okta_app_oauth" "lab_web_app" {
  label                 = "Lab Web App"
  type                  = "web"
  grant_types           = ["authorization_code"]
  response_types        = ["code"]
  redirect_uris         = ["http://localhost:8080/authorization-code/callback"]
  omit_secret           = true
  authentication_policy = okta_app_signon_policy.lab_web_app.id
}

resource "okta_app_group_assignments" "lab_web_app" {
  app_id = okta_app_oauth.lab_web_app.id

  group {
    id = okta_group.team["engineering"].id
  }
}

data "okta_group" "everyone" {
  name = "Everyone"
  type = "BUILT_IN"
}
