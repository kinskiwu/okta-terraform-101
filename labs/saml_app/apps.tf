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

# TODO: okta_app_saml.zendesk, label "Zendesk":
#   sso_url, recipient and destination "https://zendesk.example.com/saml/acs",
#   audience "https://zendesk.example.com/saml/metadata",
#   subject_name_id_template "$${user.userName}",
#   subject_name_id_format "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress",
#   response_signed true, signature_algorithm "RSA_SHA256", digest_algorithm "SHA256",
#   authn_context_class_ref "urn:oasis:names:tc:SAML:2.0:ac:classes:PasswordProtectedTransport".
# TODO: okta_app_group_assignments.zendesk, assigning okta_app_saml.zendesk to okta_group.app_zendesk_users.

data "okta_group" "everyone" {
  name = "Everyone"
  type = "BUILT_IN"
}
