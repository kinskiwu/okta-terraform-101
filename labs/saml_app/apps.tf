resource "okta_app_oauth" "salesforce" {
  label                 = "Salesforce"
  type                  = "web"
  grant_types           = ["authorization_code"]
  response_types        = ["code"]
  redirect_uris         = ["http://localhost:8080/authorization-code/callback"]
  omit_secret           = true
  authentication_policy = okta_app_signon_policy.salesforce_policy.id
}

resource "okta_app_group_assignments" "salesforce" {
  app_id = okta_app_oauth.salesforce.id

  group {
    id = okta_group.app_salesforce_users.id
  }
}

resource "okta_app_saml" "zendesk" {
  label                    = "Zendesk"
  sso_url                  = "https://zendesk.example.com/saml/acs"
  recipient                = "https://zendesk.example.com/saml/acs"
  destination              = "https://zendesk.example.com/saml/acs"
  audience                 = "https://zendesk.example.com/saml/metadata"
  subject_name_id_template = "$${user.userName}"
  subject_name_id_format   = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"
  response_signed          = true
  signature_algorithm      = "RSA_SHA256"
  digest_algorithm         = "SHA256"
  authn_context_class_ref  = "urn:oasis:names:tc:SAML:2.0:ac:classes:PasswordProtectedTransport"
}

resource "okta_app_group_assignments" "zendesk" {
  app_id = okta_app_saml.zendesk.id

  group {
    id = okta_group.app_zendesk_users.id
  }
}

data "okta_group" "everyone" {
  name = "Everyone"
  type = "BUILT_IN"
}
