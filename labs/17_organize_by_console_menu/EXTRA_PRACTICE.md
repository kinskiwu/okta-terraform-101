# Organize by console menu: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Each exercise moves one more Admin Console menu into a module, the way the lab moved Directory.
- Each one is a refactor: it changes no object in Okta, so it has no teardown and stays.
- Do them in the order below. Each answer builds on the one before.
- Each follows the lab's steps:
  1. Make the folder.
  2. Move each file whose first line names the menu into the folder, under the same name. Delete its first comment line and the blank line after it.
  3. Write the new files.
  4. Update `main.tf` and the other references.
  5. Write `moves.tf`.
  6. Run `terraform init`.
  7. Run `terraform plan`.
  8. Run `terraform apply`.
  9. Delete `moves.tf`.
- After each, `plan` must show `Plan: 0 to add, 0 to change, 0 to destroy.`
- `practice.tf`, `users.tf` and practice_users stay in the root folder, so every other page's exercise answers still work.

## customizations

Ticket: the branding team wants its own folder to review.

Build a folder `customizations/` with `brands.tf` (the brand, the `okta_themes` data source and the theme, moved from the root folder) and `versions.tf` (okta). The module has no inputs and no outputs. `main.tf` gains `module "customizations"`. `moves.tf` moves `okta_brand.partner_portal` and `okta_theme.partner_portal`; a data source needs no `moved` block.

Provider page: [modules](https://developer.hashicorp.com/terraform/language/modules), [moved block](https://developer.hashicorp.com/terraform/language/block/moved).

Guard: a refactor. Apply only when `plan` shows `0 to add, 0 to change, 0 to destroy`.

Expected plan: two `has moved to module.customizations...` lines and `Plan: 0 to add, 0 to change, 0 to destroy.`

<details>
<summary>Answer</summary>

`customizations/brands.tf`: the root `brands.tf` moved here, without its first line and the blank line after it. No other change.

`customizations/versions.tf`:

```hcl
# A module names the providers it uses. Only the root folder signs in.
terraform {
  required_providers {
    okta = {
      source = "okta/okta"
    }
  }
}
```

`main.tf`:

```hcl
# Used only in the optional Organize by console menu lab, which fills it.

module "directory" {
  source = "./directory"
}

module "customizations" {
  source = "./customizations"
}

# Stays in the root folder, so extra practice answers that name it never change.
resource "okta_group" "practice_users" {
  name                      = "practice_users"
  description               = "Empty group that extra practice objects are scoped to"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [module.directory]
}
```

`moves.tf`:

```hcl
moved {
  from = okta_brand.partner_portal
  to   = module.customizations.okta_brand.partner_portal
}

moved {
  from = okta_theme.partner_portal
  to   = module.customizations.okta_theme.partner_portal
}
```

</details>

## applications

Ticket: each app owner wants one file for their app.

Build a folder `applications/` with one file per app, named for the app:

- `salesforce.tf`: the Salesforce app, with its `lifecycle` block, and its group assignment, moved from `apps.tf`. They read two input variables instead of root objects.
- `variables.tf`: `app_salesforce_users_id` and `salesforce_policy_id`, both `string`.
- `versions.tf` (okta).

The Everyone data source is a group, so it moves to `directory/groups.tf`, and `directory/outputs.tf` gains an output `everyone_group_id`. The root `everyone_group_id` output reads `module.directory.everyone_group_id`. `main.tf` gains `module "applications"`, passing `app_salesforce_users_id = module.directory.app_salesforce_users_id` and `salesforce_policy_id = okta_app_signon_policy.salesforce_policy.id`. `moves.tf` moves `okta_app_oauth.salesforce` and `okta_app_group_assignments.salesforce`.

`apps.tf` is the file whose first line names Applications, but it splits instead of moving under its name: its app and assignment go to `applications/salesforce.tf`, and its Everyone data source goes to `directory/groups.tf`. Delete `apps.tf` from the root folder once it is empty. A copy left in the root folder declares each block twice.

Provider page: [modules](https://developer.hashicorp.com/terraform/language/modules), [moved block](https://developer.hashicorp.com/terraform/language/block/moved).

Guard: a refactor. Apply only when `plan` shows `0 to add, 0 to change, 0 to destroy`.

Expected plan: two `has moved to module.applications...` lines and `Plan: 0 to add, 0 to change, 0 to destroy.`

<details>
<summary>Answer</summary>

`apps.tf`: deleted from the root folder.

`applications/salesforce.tf`:

```hcl
resource "okta_app_oauth" "salesforce" {
  label                 = "Salesforce"
  type                  = "web"
  grant_types           = ["authorization_code"]
  response_types        = ["code"]
  redirect_uris         = ["http://localhost:8080/authorization-code/callback"]
  omit_secret           = true
  authentication_policy = var.salesforce_policy_id

  # The Salesforce team adds redirect URIs in the Admin Console, so Terraform ignores them after create.
  lifecycle {
    ignore_changes = [redirect_uris]
  }
}

resource "okta_app_group_assignments" "salesforce" {
  app_id = okta_app_oauth.salesforce.id

  group {
    id = var.app_salesforce_users_id
  }
}
```

`applications/variables.tf`:

```hcl
variable "app_salesforce_users_id" {
  description = "Okta ID of the group assigned the Salesforce app"
  type        = string
}

variable "salesforce_policy_id" {
  description = "Okta ID of the Salesforce app sign-on policy"
  type        = string
}
```

`applications/versions.tf`:

```hcl
# A module names the providers it uses. Only the root folder signs in.
terraform {
  required_providers {
    okta = {
      source = "okta/okta"
    }
  }
}
```

`directory/groups.tf`: at the end, add:

```hcl
data "okta_group" "everyone" {
  name = "Everyone"
  type = "BUILT_IN"
}
```

`directory/outputs.tf`: at the end, add:

```hcl
output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
```

`outputs.tf`:

```hcl
# Values Terraform prints after apply. Labs that fill it: Groups; Move and remove; Apps; Department groups; Organize by console menu.

output "dept_group_ids" {
  description = "Okta ID of each department group"
  value       = module.directory.dept_group_ids
}

output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = module.directory.everyone_group_id
}
```

`main.tf`:

```hcl
# Used only in the optional Organize by console menu lab, which fills it.

module "directory" {
  source = "./directory"
}

module "applications" {
  source = "./applications"

  app_salesforce_users_id = module.directory.app_salesforce_users_id
  salesforce_policy_id    = okta_app_signon_policy.salesforce_policy.id
}

module "customizations" {
  source = "./customizations"
}

# Stays in the root folder, so extra practice answers that name it never change.
resource "okta_group" "practice_users" {
  name                      = "practice_users"
  description               = "Empty group that extra practice objects are scoped to"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [module.directory]
}
```

`moves.tf`:

```hcl
moved {
  from = okta_app_oauth.salesforce
  to   = module.applications.okta_app_oauth.salesforce
}

moved {
  from = okta_app_group_assignments.salesforce
  to   = module.applications.okta_app_group_assignments.salesforce
}
```

</details>

## security

Ticket: the security team wants every Security menu object in one folder.

Build a folder `security/` with:

- `policies.tf`, `networks.tf`, `api.tf` and `identity_providers.tf`: the four root files whose first line names a Security menu, moved here under the same names.
- `versions.tf` (okta and tls).
- `variables.tf`: `dept_group_ids` (`map(string)`), `practice_users_id` (`string`) and `office_cidr` (`string`). The root variable keeps the validation.
- `outputs.tf`: `salesforce_policy_id`.

Inside the module, the policy rules read `var.dept_group_ids` and the authorization server rule reads `var.practice_users_id`. `main.tf` gains `module "security"`, passing `module.directory.dept_group_ids`, `okta_group.practice_users.id` and `var.office_cidr`, and `module "applications"` now reads `module.security.salesforce_policy_id`. `moves.tf` moves 12 objects: the policy, its rules, the zone, the five authorization server objects, the tls key, the tls certificate, the IdP key and the IdP. `prevent_destroy` moves with the server.

Provider page: [modules](https://developer.hashicorp.com/terraform/language/modules), [moved block](https://developer.hashicorp.com/terraform/language/block/moved).

Guard: a refactor. Apply only when `plan` shows `0 to add, 0 to change, 0 to destroy`. Every exercise answer on the other pages still works, because `practice.tf` names only root objects and root variables.

Expected plan: 12 `has moved to module.security...` lines and `Plan: 0 to add, 0 to change, 0 to destroy.` If you see `Error: Instance cannot be destroyed` instead, the `moved` block for `okta_auth_server.expense_api` is missing: `prevent_destroy` stops the plan that would delete the server.

<details>
<summary>Answer</summary>

`security/networks.tf` and `security/identity_providers.tf`: the root `networks.tf` and `identity_providers.tf` moved here, each without its first line and the blank line after it. No other change.

`security/policies.tf`:

```hcl
resource "okta_app_signon_policy" "salesforce_policy" {
  name        = "Salesforce policy"
  description = "Sign-on rules for the Salesforce app"
}

resource "okta_app_signon_policy_rules" "salesforce_policy_rules" {
  policy_id = okta_app_signon_policy.salesforce_policy.id

  rule {
    name            = "Engineering two factor rule"
    priority        = 1
    access          = "ALLOW"
    factor_mode     = "2FA"
    groups_included = [var.dept_group_ids["dept_engineering"]]
  }

  rule {
    name            = "Sales one factor rule"
    priority        = 2
    access          = "ALLOW"
    factor_mode     = "1FA"
    groups_included = [var.dept_group_ids["dept_sales"]]
  }
}
```

`security/api.tf`:

```hcl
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
  group_whitelist      = [var.practice_users_id]
}
```

`security/variables.tf`:

```hcl
variable "dept_group_ids" {
  description = "Okta ID of each department group, keyed by group name"
  type        = map(string)
}

variable "practice_users_id" {
  description = "Okta ID of the practice_users group"
  type        = string
}

# The root variable checks the value, so this one only passes it on.
variable "office_cidr" {
  description = "Office public IP range in CIDR form, for example 203.0.113.0/24"
  type        = string
}
```

`security/outputs.tf`:

```hcl
output "salesforce_policy_id" {
  description = "Okta ID of the Salesforce app sign-on policy"
  value       = okta_app_signon_policy.salesforce_policy.id
}
```

`security/versions.tf`:

```hcl
# A module names the providers it uses. Only the root folder signs in.
terraform {
  required_providers {
    okta = {
      source = "okta/okta"
    }
    tls = {
      source = "hashicorp/tls"
    }
  }
}
```

`main.tf`:

```hcl
# Used only in the optional Organize by console menu lab, which fills it.

module "directory" {
  source = "./directory"
}

module "applications" {
  source = "./applications"

  app_salesforce_users_id = module.directory.app_salesforce_users_id
  salesforce_policy_id    = module.security.salesforce_policy_id
}

module "security" {
  source = "./security"

  dept_group_ids    = module.directory.dept_group_ids
  practice_users_id = okta_group.practice_users.id
  office_cidr       = var.office_cidr
}

module "customizations" {
  source = "./customizations"
}

# Stays in the root folder, so extra practice answers that name it never change.
resource "okta_group" "practice_users" {
  name                      = "practice_users"
  description               = "Empty group that extra practice objects are scoped to"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [module.directory]
}
```

`moves.tf`:

```hcl
moved {
  from = okta_app_signon_policy.salesforce_policy
  to   = module.security.okta_app_signon_policy.salesforce_policy
}

moved {
  from = okta_app_signon_policy_rules.salesforce_policy_rules
  to   = module.security.okta_app_signon_policy_rules.salesforce_policy_rules
}

moved {
  from = okta_network_zone.office_zone
  to   = module.security.okta_network_zone.office_zone
}

moved {
  from = okta_auth_server.expense_api
  to   = module.security.okta_auth_server.expense_api
}

moved {
  from = okta_auth_server_scope.expenses_read
  to   = module.security.okta_auth_server_scope.expenses_read
}

moved {
  from = okta_auth_server_claim.email
  to   = module.security.okta_auth_server_claim.email
}

moved {
  from = okta_auth_server_policy.expense_api_policy
  to   = module.security.okta_auth_server_policy.expense_api_policy
}

moved {
  from = okta_auth_server_policy_rule.practice_users_rule
  to   = module.security.okta_auth_server_policy_rule.practice_users_rule
}

moved {
  from = tls_private_key.partner_saml_idp
  to   = module.security.tls_private_key.partner_saml_idp
}

moved {
  from = tls_self_signed_cert.partner_saml_idp
  to   = module.security.tls_self_signed_cert.partner_saml_idp
}

moved {
  from = okta_idp_saml_key.partner_saml_idp
  to   = module.security.okta_idp_saml_key.partner_saml_idp
}

moved {
  from = okta_idp_saml.partner_saml_idp
  to   = module.security.okta_idp_saml.partner_saml_idp
}
```

</details>

Back to [Organize by console menu](BASICS.md).
