# app

Goal: an OpenID Connect (OIDC) web app, Lab Web App, is assigned to the Engineering group. An [output](../../docs/glossary.md#output) prints the ID of a group Terraform does not manage.

## New words

- [data source](../../docs/glossary.md#data-source)

## You need

- [import](../import/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf` and `imports.tf`.

## What changes

`apps.tf` is new. It creates the app, assigns it to Engineering, and reads the built-in Everyone group:

```hcl
resource "okta_app_oauth" "lab_web_app" {
  label          = "Lab Web App"
  type           = "web"
  grant_types    = ["authorization_code"]
  response_types = ["code"]
  redirect_uris  = ["http://localhost:8080/authorization-code/callback"]
  omit_secret    = true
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
```

Each nested `group {}` block assigns one group. The app is not assigned to Everyone.

A `data` block only reads. Terraform never changes or deletes the Everyone group.

Okta generates a client secret for the app. By default the provider stores it in the [state file](../../docs/glossary.md#state-file) in plain text. `omit_secret = true` keeps it out of state, because this lab never uses the secret ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md)).

`outputs.tf` gets one output:

```hcl
output "everyone_group_id" {
  description = "Okta ID of the built-in Everyone group, read but not managed"
  value       = data.okta_group.everyone.id
}
```

## Steps

1. **Copy the two files in.** In `test-tenant/`:

   ```
   cp ../labs/app/apps.tf .
   cp ../labs/app/outputs.tf .
   ls
   ```

   Expected result: `ls` lists `apps.tf` and `outputs.tf`.

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 2 to add, 0 to change, 0 to destroy.` The plan reads `data.okta_group.everyone`. It does not list it as a change.

3. **Create the app and its assignment.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 2 added, 0 changed, 0 destroyed.` and `everyone_group_id` with an ID starting `00g`.

   If you see this instead: a 403 error. The service app lacks the Super Administrator role. See [errors](../../docs/tenant_setup.md#errors).

## Check

In the Admin Console, open **Applications > Applications > Lab Web App > Assignments**. Engineering is the only assigned group. Under **Directory > Groups > Everyone**, the ID at the end of the page address matches `everyone_group_id`.

## What you learned

- A reference such as `okta_app_oauth.lab_web_app.id` connects [resources](../../docs/glossary.md#resource) and sets the order Terraform creates them in.
- `okta_app_group_assignments` assigns groups through nested `group {}` blocks.
- A data source reads an object Terraform does not manage.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[app_sign_on_policy](../app_sign_on_policy/README.md)
