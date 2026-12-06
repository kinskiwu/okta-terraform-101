# Identity providers: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Write the exercise's blocks into `test-tenant/practice.tf`, below its first line. Edit no other file.
- Do one exercise at a time, so the destroy count proves only that exercise goes.
- To tear an exercise down:
  1. Delete every line below the first line of `practice.tf`.
  2. Run `terraform plan`. Check it destroys exactly the exercise's count.
  3. Run `terraform apply`.
- Each exercise names only its own blocks, `okta_group.practice_users`, the three test users and the root variables `var.org_name` and `var.base_url`. That keeps its answer working after every later lab.
- Every scope is already granted from [Setup](../01_setup/BASICS.md).
- Use only the placeholder secrets given here. `practice.tf` and the state file keep any secret you write in plain text.

## partner_oidc_idp

Ticket: a partner signs in with its own OIDC provider, and its first name fills the Okta profile.

Build `okta_idp_oidc.partner_oidc_idp` (name `Partner OIDC IdP`, endpoints on `https://oidc-idp.example.com`, scope `openid`, placeholder client ID and secret), `data.okta_user_profile_mapping_source.okta_user`, and `okta_profile_mapping.partner_oidc_idp` from the IdP to the Okta user profile, mapping `firstName`.

Provider page: [`okta_idp_oidc`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/idp_oidc.md), [`okta_profile_mapping`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/profile_mapping.md), data source [`okta_user_profile_mapping_source`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/data-sources/user_profile_mapping_source.md).

Guard: no routing rule points at the IdP, and its URLs and client values are placeholders.

- The endpoints are `authorization_url` (`/authorize`, binding `HTTP-REDIRECT`), `token_url` (`/token`, binding `HTTP-POST`), `jwks_url` (`/keys`, binding `HTTP-REDIRECT`) and `issuer_url` (the host itself).
- Okta needs a `client_secret` of at least 32 characters for the default HS256 request signing.
- In a profile mapping, the IdP's attributes are `appuser.`, not `idpuser.`.
- `plan` warns that `client_secret` has a write-only alternative. Ignore it for a placeholder.

Expected plan: `2 to add`. The data source is read, not counted.

Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_idp_oidc" "partner_oidc_idp" {
  name                  = "Partner OIDC IdP"
  authorization_url     = "https://oidc-idp.example.com/authorize"
  authorization_binding = "HTTP-REDIRECT"
  token_url             = "https://oidc-idp.example.com/token"
  token_binding         = "HTTP-POST"
  jwks_url              = "https://oidc-idp.example.com/keys"
  jwks_binding          = "HTTP-REDIRECT"
  issuer_url            = "https://oidc-idp.example.com"
  scopes                = ["openid"]
  client_id             = "partner-placeholder"
  # Okta requires at least 32 characters for the default HS256 request signing.
  client_secret = "partner-placeholder-secret-000000"
}

data "okta_user_profile_mapping_source" "okta_user" {}

resource "okta_profile_mapping" "partner_oidc_idp" {
  source_id = okta_idp_oidc.partner_oidc_idp.id
  target_id = data.okta_user_profile_mapping_source.okta_user.id

  mappings {
    id = "firstName"
    # An IdP's attributes resolve as appuser, not idpuser, in profile mappings.
    expression = "appuser.firstName"
  }
}
```

</details>

## google_idp

Ticket: contractors will sign in with Google later.

Build `okta_idp_social.google` (name `Google`, type `GOOGLE`, protocol `OIDC`, scopes `openid`, `email` and `profile`, placeholder client ID and secret).

Provider page: [`okta_idp_social`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/idp_social.md).

Guard: the client is a placeholder, and no routing rule points at the IdP.

`plan` warns that `client_secret` has a write-only alternative. Ignore it for a placeholder.

Expected plan: `1 to add`.

Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_idp_social" "google" {
  name          = "Google"
  type          = "GOOGLE"
  protocol_type = "OIDC"
  scopes        = ["openid", "email", "profile"]
  client_id     = "google-placeholder"
  client_secret = "google-placeholder"
}
```

</details>

## fcm_push_provider

Ticket: the mobile team prepares a Firebase push provider.

Build `tls_private_key.fcm_push_provider` and `okta_push_provider.fcm_push_provider` (name `fcm_push_provider`, type `FCM`), with a placeholder service account whose private key comes from the tls key.

Provider page: [`okta_push_provider`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/push_provider.md).

Guard: the project and service account are placeholders, so Okta sends no push notifications through it. The new tls key sits in state in plain text, as in the basics. It signs nothing ([state and secrets](../../docs/production.md#state-and-secrets)).

`service_account_json` takes the fields of a Google service account key file, listed on the provider page. Set `private_key` to the tls key's `private_key_pem_pkcs8`.

Expected plan: `2 to add`.

Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "tls_private_key" "fcm_push_provider" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "okta_push_provider" "fcm_push_provider" {
  name          = "fcm_push_provider"
  provider_type = "FCM"

  configuration {
    fcm_configuration {
      service_account_json {
        type                        = "service_account"
        project_id                  = "push-placeholder"
        private_key_id              = "push-placeholder"
        private_key                 = tls_private_key.fcm_push_provider.private_key_pem_pkcs8
        client_email                = "push-placeholder@push-placeholder.iam.gserviceaccount.com"
        client_id                   = "000000000000000000000"
        auth_uri                    = "https://accounts.google.com/o/oauth2/auth"
        token_uri                   = "https://oauth2.googleapis.com/token"
        auth_provider_x509_cert_url = "https://www.googleapis.com/oauth2/v1/certs"
        client_x509_cert_url        = "https://www.googleapis.com/robot/v1/metadata/x509/push-placeholder%40push-placeholder.iam.gserviceaccount.com"
        file_name                   = "push-placeholder.json"
      }
    }
  }
}
```

</details>

Back to [Identity providers](BASICS.md).
