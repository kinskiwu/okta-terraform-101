# Sign-on policies

Start here. This page is the lab: do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: Salesforce uses its own app sign-on policy with two ordered rules, and the policy's page shows them in that order.

## New words

- [priority](../../docs/glossary.md#priority)

## You need

- [Console-owned settings](../10_console_owned_settings/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

`policies.tf`: below its first line, create the policy and its rules:

- `okta_app_signon_policy.salesforce_policy`, with name `Salesforce policy` and description `Sign-on rules for the Salesforce app`.
- `okta_app_signon_policy_rules.salesforce_policy_rules`, with `policy_id` set to `okta_app_signon_policy.salesforce_policy.id` and two `rule` blocks, both `access = "ALLOW"`:
  - `Engineering two factor rule`: priority 1, `factor_mode = "2FA"`, `groups_included` holding the id of `okta_group.dept_engineering`.
  - `Sales one factor rule`: priority 2, `factor_mode = "1FA"`, `groups_included` holding the id of `okta_group.dept_sales`.

[Which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies) explains how app sign-on policies relate to the default policy.

- `okta_app_signon_policy_rules` holds every rule of the policy and applies them as one unit ([Okta guide](https://developer.okta.com/docs/guides/terraform-migrate-consolidated-app-sign-on-policy-rules/main/)).
- Okta checks the rule with the lowest priority number first. The `priority` number sets the order, not the order of the `rule` blocks in the file.
- Every rule sets an explicit priority. A rule without one gets whatever number Okta assigns, and Okta can shift it when rules change ([Priority Behavior](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rules.md#priority-behavior)).
- Every policy has a built-in Catch-all Rule at priority 99 ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rules.md)). Okta manages it, so do not declare it or give a rule priority 99. The console's **Priority** column numbers rules by their place in the list, so it shows the Catch-all Rule last, after your rules. In a new policy it allows access with any two factor types ([Okta help](https://help.okta.com/oie/en-us/content/topics/identity-engine/policies/add-app-sign-on-policy-rule.htm)), so a user no rule matches can still sign in.
- A policy's Terraform name mirrors its Okta name and ends in `_policy`. The rules block ends in `_rules`.

| `okta_app_signon_policy` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Policy name |
| `description` | yes | Description |

| `rule` block argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Rule name, unique within the policy |
| `priority` | no | The rule's place in the list |
| `access` | no | Access is: `ALLOW` (the default) or `DENY` |
| `factor_mode` | no | User must authenticate with: `1FA`, `2FA` (the default) or `2FA_If_Possible` |
| `groups_included` | no | User's group membership includes |

See [`okta_app_signon_policy`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy.md) and [`okta_app_signon_policy_rules`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rules.md) for every argument.

`apps.tf`: in the Salesforce app block, after `omit_secret` and before `lifecycle`, add one line, `authentication_policy = okta_app_signon_policy.salesforce_policy.id`. It attaches the policy to Salesforce only ([`okta_app_oauth`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md)). This is safe: only Salesforce uses the policy, and dept_engineering and dept_sales hold only staged users, who cannot sign in.

## Steps

1. **Write the code.** In a text editor, add the policy and rules to `test-tenant/policies.tf`, and the line to `apps.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/11_sign_on_policies/answer/policies.tf .
   cp ../labs/11_sign_on_policies/answer/apps.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 2 to add, 1 to change, 0 to destroy.` The change is `authentication_policy` on `okta_app_oauth.salesforce`, shown as `(known after apply)`: the policy's ID exists only once Okta creates it.

3. **Create the policy and attach it.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 2 added, 1 changed, 0 destroyed.`

   If you see this instead: a 403 error. See [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

## Check

`@example.com` users cannot sign in, so check in the Admin Console only. Open **Security > Authentication Policies > App sign-in policies > Salesforce policy**.

- The sign-in rules read, top to bottom: Engineering two factor rule, Sales one factor rule, Catch-all Rule. A second list, which starts "After device signals are collected, determine how users can identify themselves", holds only its own Catch-all Rule. Okta manages that list, and this lab does not change it.
- The **Applications** tab lists only Salesforce.
- **Applications and Resources > Applications > Salesforce > General** still shows both redirect URIs from [Console-owned settings](../10_console_owned_settings/BASICS.md).

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- An app sign-on policy controls sign-in to every app it is attached to.
- Okta checks rules lowest priority number first, so set every priority explicitly.
- The `okta_app_signon_policy_rules` resource keeps every rule's order in one block.

## At work

- `okta_app_signon_policy` works only on Identity Engine orgs ([`okta_app_signon_policy`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy.md)).
- A new policy at a priority already in use moves existing policies down ([which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies)).

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has a single app sign-on rule, a global session policy, an MFA enrollment policy and a profile enrollment policy, all scoped so they reach no one. Skip it if you like; the next lab does not need it.

## Next lab

[Network zones](../12_network_zones/BASICS.md)
