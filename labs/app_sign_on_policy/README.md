# app_sign_on_policy

Goal: Salesforce uses its own app sign-on policy with two ordered rules. The policy's page shows them in that order.

## New words

- [priority](../../docs/glossary.md#priority)

## You need

- [app](../app/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf` and `apps.tf`.

## What to build

`policies.tf` (new): create the policy and all its rules as one unit.

- `okta_app_signon_policy.salesforce_policy`, with name `Salesforce policy` and description `Sign-on rules for the Salesforce app`.
- `okta_app_signon_policy_rules.salesforce_policy_rules`, with `policy_id` set to `okta_app_signon_policy.salesforce_policy.id` and two `rule` blocks, both `access = "ALLOW"`, in this order:
  - `Engineering two factor rule`: priority 1, `factor_mode = "2FA"`, `groups_included` holding the id of `okta_group.dept_engineering`.
  - `Sales one factor rule`: priority 2, `factor_mode = "1FA"`, `groups_included` holding the id of `okta_group.dept_sales`.

 [Which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies) explains how app sign-on policies relate to the default policy.

- `okta_app_signon_policy_rules` applies every rule in order, as one unit ([Okta guide](https://developer.okta.com/docs/guides/terraform-migrate-consolidated-app-sign-on-policy-rules/main/)).
- Every rule sets an explicit priority.
- Rule names are unique within the policy.
- The policy's built-in Catch-all Rule sits at priority 99 ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rules.md)). It is a system rule, so this lab does not declare it. No rule takes its priority.
- `policies.tf` will hold every policy type later labs add.
- A policy's Terraform name mirrors its Okta name and ends in `_policy`. The rules block ends in `_rules`.

| `okta_app_signon_policy` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Policy name, under Security > Authentication Policies |
| `description` | yes | Description |

| `rule` block argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Rule name, unique within the policy |
| `priority` | no | The rule's place in the list. Set it, so the order is yours |
| `access` | no | Access is: `ALLOW` (the default) or `DENY` |
| `factor_mode` | no | User must authenticate with: `1FA`, `2FA` (the default) or `2FA_If_Possible` |
| `groups_included` | no | Users in these groups |

See [`okta_app_signon_policy`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy.md) and [`okta_app_signon_policy_rules`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rules.md) for every argument.

`apps.tf`: add one line to the Salesforce app block, `authentication_policy = okta_app_signon_policy.salesforce_policy.id`, which attaches the policy to Salesforce only.

## Steps

1. **Write the code.** In a text editor, create `policies.tf` in `test-tenant/`, and add the line to `apps.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ls
   ```

   Expected result: `ls` lists `apps.tf` and `policies.tf`.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/app_sign_on_policy/answer/policies.tf .
   cp ../labs/app_sign_on_policy/answer/apps.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 2 to add, 1 to change, 0 to destroy.` The change is `authentication_policy` on `okta_app_oauth.salesforce`.

3. **Create the policy and attach it.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 2 added, 1 changed, 0 destroyed.`

   If you see this instead: a 403 error. The service app lacks the Super Administrator role. See [errors](../../docs/tenant_setup.md#errors).

`@example.com` users cannot sign in, so this lab is checked in the Admin Console only.

## Check

In the Admin Console, open **Security > Authentication Policies > Salesforce policy**.

- The rules read, top to bottom: Engineering two factor rule, Sales one factor rule, Catch-all Rule.
- **Applications** on the same page lists only Salesforce.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- An app sign-on policy controls sign-in to every app it is attached to. This lab attaches it to Salesforce only.
- Okta checks rules from priority 1 down, so set every priority explicitly.
- The `okta_app_signon_policy_rules` [resource](../../docs/glossary.md#resource) keeps every rule's order in one block.

## At work

- `okta_app_signon_policy` works only on Identity Engine orgs ([`okta_app_signon_policy`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy.md)).
- A new policy at a priority already in use moves existing policies down ([which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies)).

## Next lab

[global_session_policy](../global_session_policy/README.md)
