# Apps: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Write the exercise's blocks into `test-tenant/practice.tf`, below its first line. Edit no other file.
- Do one exercise at a time. To tear it down, delete every line below the first line of `practice.tf`, run `terraform plan` and check it destroys exactly the exercise's count, then run `terraform apply`. One at a time, so the destroy count proves only that exercise goes.
- Each exercise names only its own blocks, `okta_group.practice_users`, the three test users and the root variables `var.org_name` and `var.base_url`, so its answer works after every later lab.
- Every scope is already granted from [Setup](../01_setup/BASICS.md).

Each exercise starts from the provider page's Required list. Write those arguments first, then the optional ones the exercise gives.

## zendesk

Ticket: support wants Zendesk single sign-on through [SAML](../../docs/glossary.md#saml).

Build `okta_app_saml.zendesk` with these values, and `okta_app_group_assignments.zendesk`, which assigns it to `okta_group.practice_users` the way the Salesforce assignment does in the basics:

```hcl
label                    = "Zendesk"
sso_url                  = "https://zendesk.example.com/saml/acs"
recipient                = "https://zendesk.example.com/saml/acs"
destination              = "https://zendesk.example.com/saml/acs"
audience                 = "https://zendesk.example.com/saml/metadata"
subject_name_id_format   = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"
response_signed          = true
signature_algorithm      = "RSA_SHA256"
digest_algorithm         = "SHA256"
authn_context_class_ref  = "urn:oasis:names:tc:SAML:2.0:ac:classes:PasswordProtectedTransport"
```

`subject_name_id_template` is the one value left. `${...}` in a string inserts a Terraform value, as `"${path.module}/okta.pem"` does in `providers.tf`. Zendesk needs Okta's own template `${user.userName}`, which Terraform would read as its own. Try it: write `subject_name_id_template = "${user.userName}"` and run `terraform validate`. Expected result:

```
Error: Reference to undeclared resource
```

with `A managed resource "user" "userName" has not been declared in the root module.` Write `$${user.userName}`: the extra `$` passes `${...}` to Okta unchanged ([strings](https://developer.hashicorp.com/terraform/language/expressions/strings)).

| `okta_app_saml` argument | Required | In the Admin Console |
|---|---|---|
| `label` | yes | App name |
| `sso_url` | yes, for a custom app | Single sign-on URL |
| `recipient`, `destination` | yes, for a custom app | Recipient URL and Destination URL, shown when Use this for Recipient URL and Destination URL is cleared |
| `audience` | yes, for a custom app | Audience URI (SP Entity ID) |
| `subject_name_id_template` | yes, for a custom app | None: the assertion's subject, set only through the API |
| `subject_name_id_format` | yes, for a custom app | Name ID format |
| `signature_algorithm`, `digest_algorithm` | yes, for a custom app | Signature Algorithm and Digest Algorithm, under Show Advanced Settings |
| `authn_context_class_ref` | yes, for a custom app | Authentication context class, under Show Advanced Settings |
| `response_signed` | no | Response, under Show Advanced Settings |

"For a custom app" means no `preconfigured_app` is set.

Provider pages: [`okta_app_saml`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_saml.md), [`okta_app_group_assignments`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_group_assignments.md).

Guard: the service provider URLs are placeholders on `example.com`, so the app signs no one in to Zendesk, and it is assigned only to practice_users.

If `apply` shows this instead: `You do not have permission to access the feature you are requesting`. Your org lacks the `ADVANCED_SSO` feature flag. Email `dev-inquiries@okta.com` to request it ([`okta_app_saml`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_saml.md)). Until then, skip this exercise: delete every line below the first line of `practice.tf`.

Expected plan: `2 to add`. Check: **Applications and Resources > Applications > Zendesk > Sign On** shows SAML 2.0. Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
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
    id = okta_group.practice_users.id
  }
}
```

</details>

## intranet

Ticket: staff want a dashboard link to the intranet. Start with practice_users, so no real user sees it.

Build `okta_app_bookmark.intranet` (label `Intranet`, URL `https://intranet.example.com`) and `okta_app_group_assignment.intranet`, which assigns it to `okta_group.practice_users`. The singular resource assigns one group per resource.

Provider pages: [`okta_app_bookmark`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_bookmark.md), [`okta_app_group_assignment`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_group_assignment.md).

Guard: a link only, assigned to practice_users.

Use `okta_app_group_assignment` or `okta_app_group_assignments` for an app, not both ([At work](BASICS.md#at-work)).

Expected plan: `2 to add`. Check: **Applications and Resources > Applications > Intranet > Assignments** lists practice_users. Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_bookmark" "intranet" {
  label = "Intranet"
  url   = "https://intranet.example.com"
}

resource "okta_app_group_assignment" "intranet" {
  app_id   = okta_app_bookmark.intranet.id
  group_id = okta_group.practice_users.id
}
```

</details>

## workday

Ticket: HR signs in to Workday with a username and password that Okta fills in.

Build `okta_app_swa.workday` (label `Workday`, URL `https://workday.example.com/login`, button `btn-login`, username field `txtbox-username`, password field `txtbox-password`).

Provider page: [`okta_app_swa`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_swa.md).

Guard: the URL is a placeholder, and no one is assigned.

Only `label` is Required. The other four are Optional, but without them the app cannot fill in the sign-in form.

Expected plan: `1 to add`. Check: **Applications and Resources > Applications > Workday > Sign On** shows Secure Web Authentication. Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_swa" "workday" {
  label          = "Workday"
  url            = "https://workday.example.com/login"
  button_field   = "btn-login"
  username_field = "txtbox-username"
  password_field = "txtbox-password"
}
```

</details>

## jenkins

Ticket: the build team signs in to Jenkins with a browser login prompt.

Build `okta_app_basic_auth.jenkins` (label `Jenkins`, URL `https://jenkins.example.com/login`, auth URL `https://jenkins.example.com/auth`).

Provider page: [`okta_app_basic_auth`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_basic_auth.md).

Guard: the URLs are placeholders, and no one is assigned.

Expected plan: `1 to add`. Check: **Applications and Resources > Applications > Jenkins > Sign On** shows Basic Authentication. Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_basic_auth" "jenkins" {
  label    = "Jenkins"
  url      = "https://jenkins.example.com/login"
  auth_url = "https://jenkins.example.com/auth"
}
```

</details>

## adp

Ticket: payroll signs in to ADP with a username, a password and a company code.

Build `okta_app_three_field.adp` (label `ADP`, URL `https://adp.example.com/login`, button selector `btn-login`, username selector `txtbox-username`, password selector `txtbox-password`, extra field selector `txtbox-company` with value `example`).

Provider page: [`okta_app_three_field`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_three_field.md).

Guard: the URL is a placeholder, and no one is assigned.

Seven arguments are Required here, against two for a bookmark. The provider page is the only way to know that. The argument names also differ from workday's (`*_selector` here, `*_field` there); take them from the provider page.

Expected plan: `1 to add`. Try next: change `extra_field_value`, and `plan` shows `1 to change`. Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_three_field" "adp" {
  label                = "ADP"
  url                  = "https://adp.example.com/login"
  button_selector      = "btn-login"
  username_selector    = "txtbox-username"
  password_selector    = "txtbox-password"
  extra_field_selector = "txtbox-company"
  extra_field_value    = "example"
}
```

</details>

## box

Ticket: the design team signs in to Box with credentials Okta replays.

Build `okta_app_auto_login.box` (label `Box`, sign-on URL `https://box.example.com/login`, sign-on redirect URL `https://box.example.com`).

Like workday, Okta signs the user in with a stored username and password, but here the arguments name only the pages, not the form fields.

Provider page: [`okta_app_auto_login`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_auto_login.md).

Guard: the URLs are placeholders, and no one is assigned.

Expected plan: `1 to add`. Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_auto_login" "box" {
  label                = "Box"
  sign_on_url          = "https://box.example.com/login"
  sign_on_redirect_url = "https://box.example.com"
}
```

</details>

## dropbox

Ticket: finance stores its Dropbox password in Okta.

Build `okta_app_secure_password_store.dropbox` (label `Dropbox`, URL `https://dropbox.example.com/login`, username field `txtbox-username`, password field `txtbox-password`).

Provider page: [`okta_app_secure_password_store`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_secure_password_store.md).

Guard: the URL is a placeholder, no one is assigned, and no password is stored.

Expected plan: `1 to add`. Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_secure_password_store" "dropbox" {
  label          = "Dropbox"
  url            = "https://dropbox.example.com/login"
  username_field = "txtbox-username"
  password_field = "txtbox-password"
}
```

</details>

## aws

Ticket: cloud engineers want the AWS catalog app.

Build `okta_app_saml.aws` (`preconfigured_app = "amazon_aws"`, label `Amazon Web Services`) and `okta_app_saml_app_settings.aws`, which holds the catalog app's settings for `okta_app_saml.aws`. Its `settings` argument takes these values:

```hcl
settings = jsonencode({
  appFilter          = "okta"
  awsEnvironmentType = "aws.amazon"
  groupFilter        = "aws_(?{{accountid}}\\d+)_(?{{role}}[a-zA-Z0-9+=,.@\\-_]+)"
  joinAllRoles       = false
  loginURL           = "https://console.aws.amazon.com/ec2/home"
  roleValuePattern   = "arn:aws:iam::$${accountid}:saml-provider/OKTA,arn:aws:iam::$${accountid}:role/$${role}"
  sessionDuration    = 3200
  useGroupMapping    = false
})
```

Copy `groupFilter` from here, not from the provider page: its example writes `\\\\d`, which sends Okta a literal backslash. Here `\\d` reaches Okta as `\d`.

Provider pages: [`okta_app_saml`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_saml.md), [`okta_app_saml_app_settings`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_saml_app_settings.md).

Guard: no AWS account is connected, and no one is assigned.

`$${accountid}` and `$${role}` are Okta templates, escaped as in [zendesk](#zendesk). `settings` is JSON, built with `jsonencode`.

Expected plan: `2 to add`. Check: **Applications and Resources > Applications** lists Amazon Web Services. Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_saml" "aws" {
  preconfigured_app = "amazon_aws"
  label             = "Amazon Web Services"
}

resource "okta_app_saml_app_settings" "aws" {
  app_id = okta_app_saml.aws.id
  settings = jsonencode({
    appFilter          = "okta"
    awsEnvironmentType = "aws.amazon"
    groupFilter        = "aws_(?{{accountid}}\\d+)_(?{{role}}[a-zA-Z0-9+=,.@\\-_]+)"
    joinAllRoles       = false
    loginURL           = "https://console.aws.amazon.com/ec2/home"
    roleValuePattern   = "arn:aws:iam::$${accountid}:saml-provider/OKTA,arn:aws:iam::$${accountid}:role/$${role}"
    sessionDuration    = 3200
    useGroupMapping    = false
  })
}
```

</details>

## expense_portal

Ticket: the in-house Expense Portal is a browser app that needs the user's department in its token. Type `browser` is the app the Admin Console calls a Single-Page Application.

Build `okta_app_oauth.expense_portal` (label `Expense Portal`, type `browser`, grant type `authorization_code`, response type `code`, redirect URI `https://expense-portal.example.com/callback`, `token_endpoint_auth_method = "none"`, `pkce_required = true`) and `okta_app_federated_claim.expense_portal_department` (claim name `department`, expression `user.profile.department`).

Provider pages: [`okta_app_oauth`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md), [`okta_app_federated_claim`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_federated_claim.md).

Guard: no one is assigned, and the redirect URI is a placeholder.

Expected plan: `2 to add`. Check: **Applications and Resources > Applications** lists Expense Portal. Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_oauth" "expense_portal" {
  label                      = "Expense Portal"
  type                       = "browser"
  grant_types                = ["authorization_code"]
  response_types             = ["code"]
  redirect_uris              = ["https://expense-portal.example.com/callback"]
  token_endpoint_auth_method = "none"
  pkce_required              = true
}

resource "okta_app_federated_claim" "expense_portal_department" {
  app_id     = okta_app_oauth.expense_portal.id
  name       = "department"
  expression = "user.profile.department"
}
```

</details>

## reporting_service

Ticket: a reporting job reads users through the Okta API, rate-limited to half the org limit.

Build:

- `okta_app_oauth.reporting_service` (label `Reporting service`, type `service`, grant type `client_credentials`, response type `token`, `token_endpoint_auth_method = "client_secret_basic"`, `omit_secret = true`).
- `okta_app_oauth_api_scope.reporting_service`, granting `okta.users.read` on your org, `https://<org_name>.<base_url>`.
- `okta_principal_rate_limits.reporting_service` (principal type `OAUTH_CLIENT`, `default_percentage = 50`).

Provider pages: [`okta_app_oauth`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md), [`okta_app_oauth_api_scope`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth_api_scope.md), [`okta_principal_rate_limits`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/prinicipal_rate_limits.md).

Guard: `omit_secret = true` keeps the secret out of state and no one holds it, so nothing can call as this app. It gets read-only `okta.users.read`.

`issuer` uses `${var.org_name}` and `${var.base_url}`: Terraform's own `${}` from [zendesk](#zendesk), with no extra `$`.

The provider page lists `default_percentage` under Read-Only, but provider 8.0.0 accepts it as an optional argument.

Expected plan: `3 to add`. Check: **Applications and Resources > Applications > Reporting service > Okta API Scopes** shows `okta.users.read` as granted. Teardown: `3 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_oauth" "reporting_service" {
  label                      = "Reporting service"
  type                       = "service"
  grant_types                = ["client_credentials"]
  response_types             = ["token"]
  token_endpoint_auth_method = "client_secret_basic"
  omit_secret                = true
}

resource "okta_app_oauth_api_scope" "reporting_service" {
  app_id = okta_app_oauth.reporting_service.id
  issuer = "https://${var.org_name}.${var.base_url}"
  scopes = ["okta.users.read"]
}

resource "okta_principal_rate_limits" "reporting_service" {
  principal_id       = okta_app_oauth.reporting_service.id
  principal_type     = "OAUTH_CLIENT"
  default_percentage = 50
}
```

</details>

## bamboohr

Ticket: HR wants Jordan Lee assigned to BambooHR, an employee ID attribute added to the app's user profile, and the app's built-in `userName` attribute made required.

Build:

- `okta_app_swa.bamboohr` (label `BambooHR`, URL `https://bamboohr.example.com/login`, button `btn-login`, username field `txtbox-username`, password field `txtbox-password`).
- `okta_app_user_schema_property.bamboohr_employee_id` (index `employeeId`, title `Employee ID`, type `string`).
- `okta_app_user_base_schema_property.bamboohr_username` (index `userName`, title `Username`, type `string`, `master = "PROFILE_MASTER"`, `required = true`).
- `okta_app_user.bamboohr_jordan_lee`, assigning `okta_user.jordan_lee` with username `jordan.lee@example.com`.

Provider pages: [`okta_app_swa`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_swa.md), [`okta_app_user_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_user_schema_property.md), [`okta_app_user_base_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_user_base_schema_property.md), [`okta_app_user`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_user.md).

Guard: Jordan Lee is a staged test user, and the app is a placeholder.

Okta recommends assigning apps to groups; this exercise assigns one user only to show the resource ([what belongs in Terraform](../../docs/production.md#what-belongs-in-terraform-at-work)).

Expected plan: `4 to add`. Check: **Applications and Resources > Applications > BambooHR > Assignments** lists Jordan Lee. Teardown: `4 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_app_swa" "bamboohr" {
  label          = "BambooHR"
  url            = "https://bamboohr.example.com/login"
  button_field   = "btn-login"
  username_field = "txtbox-username"
  password_field = "txtbox-password"
}

resource "okta_app_user_schema_property" "bamboohr_employee_id" {
  app_id = okta_app_swa.bamboohr.id
  index  = "employeeId"
  title  = "Employee ID"
  type   = "string"
}

resource "okta_app_user_base_schema_property" "bamboohr_username" {
  app_id   = okta_app_swa.bamboohr.id
  index    = "userName"
  title    = "Username"
  type     = "string"
  master   = "PROFILE_MASTER"
  required = true
}

resource "okta_app_user" "bamboohr_jordan_lee" {
  app_id   = okta_app_swa.bamboohr.id
  user_id  = okta_user.jordan_lee.id
  username = "jordan.lee@example.com"
}
```

</details>

Back to [Apps](BASICS.md).
