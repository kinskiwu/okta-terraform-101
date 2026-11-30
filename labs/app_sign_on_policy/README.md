# app_sign_on_policy

Goal: Lab Web App uses its own app sign-on policy with two ordered rules. The policy's page shows them in that order.

## New words

- [priority](../../docs/glossary.md#priority)

## You need

- [app](../app/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf` and `apps.tf`.

## What changes

`policies.tf` is new. It creates the policy and all its rules as one unit:

```hcl
resource "okta_app_signon_policy" "lab_web_app" {
  name        = "Lab Web App Policy"
  description = "Sign-on rules for Lab Web App"
}

resource "okta_app_signon_policy_rules" "lab_web_app" {
  policy_id = okta_app_signon_policy.lab_web_app.id

  rule {
    name            = "Engineering two factors"
    priority        = 1
    access          = "ALLOW"
    factor_mode     = "2FA"
    groups_included = [okta_group.team["engineering"].id]
  }

  rule {
    name            = "Sales one factor"
    priority        = 2
    access          = "ALLOW"
    factor_mode     = "1FA"
    groups_included = [okta_group.team["sales"].id]
  }
}
```

- `okta_app_signon_policy_rules` applies every rule in order, as one unit. It needs [provider](../../docs/glossary.md#provider) 6.6.0 or later ([Okta guide](https://developer.okta.com/docs/guides/terraform-migrate-consolidated-app-sign-on-policy-rules/main/)).
- Every rule sets an explicit priority, and rule names are unique within the policy.
- The policy's built-in Catch-all Rule sits at priority 99 ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rules.md)). It is a system rule, so it is not declared here and no rule takes its priority.
- `policies.tf` will hold every policy type later labs add.

A block is a section of code that starts with a name and is wrapped in braces, `{ }`.

`apps.tf` gains one line in the app block, which attaches the policy to Lab Web App only:

```hcl
  authentication_policy = okta_app_signon_policy.lab_web_app.id
```

## Steps

1. **Copy the two files in.** In `test-tenant/`:

   ```
   cp ../labs/app_sign_on_policy/policies.tf .
   cp ../labs/app_sign_on_policy/apps.tf .
   ls
   ```

   Expected result: `ls` lists `apps.tf` and `policies.tf`.

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 2 to add, 1 to change, 0 to destroy.` The change is `authentication_policy` on `okta_app_oauth.lab_web_app`.

3. **Create the policy and attach it.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 2 added, 1 changed, 0 destroyed.`

   If you see this instead: a 403 error. The service app lacks the Super Administrator role. See [errors](../../docs/tenant_setup.md#errors).

`@example.com` users cannot sign in, so this lab is checked in the Admin Console only.

## Check

The Admin Console lists app sign-on policies under **Authentication Policies**. In the Admin Console, open **Security > Authentication Policies > Lab Web App Policy**. The rules read, top to bottom: Engineering two factors, Sales one factor, Catch-all Rule. **Applications** on the same page lists only Lab Web App.

## What you learned

- An app sign-on policy controls sign-in to every app it is attached to. This lab attaches it to Lab Web App only.
- Okta checks rules from priority 1 down, so set every priority explicitly.
- The consolidated rules [resource](../../docs/glossary.md#resource) keeps every rule's order in one block.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[global_session_policy](../global_session_policy/README.md)
