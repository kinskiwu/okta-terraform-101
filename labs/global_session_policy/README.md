# global_session_policy

Goal: a global session policy for the dept_engineering group appears at priority 1. Its two rules are created in order through `depends_on`.

> **Lockout warning**
>
> - A global session policy decides how every user it covers signs in to Okta.
> - A mistake that covers your own account can lock you out of the Admin Console.
> - This lab scopes the policy to one department group that holds only staged test users. Never change the scope to Everyone or to a group you belong to.

## New words

- [depends_on](../../docs/glossary.md#depends_on)

## You need

- [app_sign_on_policy](../app_sign_on_policy/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf`, `apps.tf` and `policies.tf`.

## What changes

`policies.tf` keeps the app sign-on policy and adds a global session policy with two rules. [Which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies) explains how the two policy types and their priorities work.

```hcl
resource "okta_policy_signon" "engineering_session_policy" {
  name            = "Engineering session policy"
  description     = "Global session rules for dept_engineering only"
  status          = "ACTIVE"
  priority        = 1
  groups_included = [okta_group.managed["dept_engineering"].id]
}

resource "okta_policy_rule_signon" "engineering_off_network_rule" {
  policy_id          = okta_policy_signon.engineering_session_policy.id
  name               = "Engineering off network rule"
  priority           = 1
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "OFF_NETWORK"
  mfa_required       = true
  mfa_prompt         = "SESSION"
  mfa_lifetime       = 15
  session_lifetime   = 240
}

resource "okta_policy_rule_signon" "engineering_anywhere_rule" {
  policy_id          = okta_policy_signon.engineering_session_policy.id
  name               = "Engineering anywhere rule"
  priority           = 2
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "ANYWHERE"
  session_lifetime   = 480

  # Terraform ignores priority when ordering creates, so this creates rule 1 first.
  depends_on = [okta_policy_rule_signon.engineering_off_network_rule]
}
```

The first rule asks for multifactor authentication (MFA) when `network_connection` is `OFF_NETWORK`, and asks again once `mfa_lifetime` has passed ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_rule_signon.md)). The second rule covers every other sign-in.

Terraform ignores `priority` when it decides what to create first ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)). `depends_on` makes the second rule wait for the first, so Okta receives them in priority order.

The policy's Terraform name ends in `_policy` and each rule's in `_rule`, as in app_sign_on_policy.

| `okta_policy_signon` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Policy name |
| `description` | no | Policy description |
| `status` | no | `ACTIVE` (the default) or `INACTIVE` |
| `priority` | no | The policy's place in the list. Without it, Okta puts the policy last |
| `groups_included` | no | Assign to groups |

| `okta_policy_rule_signon` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Rule name |
| `policy_id` | no | The policy the rule belongs to |
| `priority`, `status`, `access` | no | Rule order, status, and Access is (`ALLOW` by default) |
| `network_connection` | no | AND User's IP is. `ANYWHERE` by default |
| `mfa_required`, `mfa_prompt`, `mfa_lifetime` | no | Whether to ask for MFA, and how often |
| `session_lifetime` | no | Maximum Okta global session lifetime, in minutes. Default `120` |

See [`okta_policy_signon`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_signon.md) and [`okta_policy_rule_signon`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_rule_signon.md) for every argument.

## Steps

1. **Copy the file in.** In `test-tenant/`:

   ```
   cp ../labs/global_session_policy/answer/policies.tf .
   ls
   ```

   Expected result: `ls` lists `policies.tf`.

2. **Check the scope before you apply.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` `groups_included` holds one ID. It matches `dept_engineering` in `terraform output managed_group_ids`.

3. **Create the policy and rules.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` The output lists `engineering_off_network_rule` finishing before `engineering_anywhere_rule` starts.

   If you see this instead: a 403 error. The service app lacks the Super Administrator role. See [errors](../../docs/tenant_setup.md#errors).

4. **Confirm you can still sign in.** Sign out of the Admin Console and sign in again.

   Expected result: you reach the Admin Console as before.

   If sign-in fails: in `test-tenant/`, delete the `okta_policy_signon` block and both `okta_policy_rule_signon` blocks from `policies.tf`, then run:

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 0 changed, 3 destroyed.`

   This works even while you are locked out:

   - A global session policy governs how a user signs in to Okta ([Okta policies](https://developer.okta.com/docs/concepts/policies/)).
   - The service app signs in with the client credentials flow, which has no user ([Okta service app guide](https://developer.okta.com/docs/guides/implement-oauth-for-okta-serviceapp/main/)).
   - So the policy never applies to Terraform's sign-in.

## Check

In the Admin Console, open **Security > Global Session Policy**.

- Engineering session policy is at priority 1, above Default Policy.
- Its rules read, top to bottom: Engineering off network rule, Engineering anywhere rule, Default Rule.
- **Assigned to groups** shows dept_engineering only.

## What you learned

- A global session policy covers every sign-in to Okta for its groups, so scope it to a test group.
- `depends_on` sets creation order when no reference does.
- Terraform can remove a policy that blocks you, because its own sign-in is not a user sign-in.

## At work

- The two labs use two patterns on purpose. Okta's consolidated `okta_app_signon_policy_rules` keeps app sign-on rules in one block to stop priority drift ([Okta guide](https://developer.okta.com/docs/guides/terraform-migrate-consolidated-app-sign-on-policy-rules/main/)). Global session rules are separate resources, so `depends_on` sets their order ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)).
- Set `priority` on every policy and rule, so the order lives in code. Okta still shifts other policies when a priority is taken, and the next `plan` shows the change ([which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies)).

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[move_resources](../move_resources/README.md)
