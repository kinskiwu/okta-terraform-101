# Global session policy

Goal: a global session policy for dept_engineering sits at priority 1, and `depends_on` creates its two rules in order.

> **Lockout warning**
>
> - A global session policy decides how every user it covers signs in to Okta.
> - A mistake that covers your own account can lock you out of the Admin Console.
> - This lab scopes the policy to dept_engineering, which holds only staged test users. Never change the scope to Everyone or to a group you belong to.

## New words

- [depends_on](../../docs/glossary.md#depends_on)

## You need

- [App sign-on policy](../08_app_sign_on_policy/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf`, `apps.tf` and `policies.tf`.

## What to build

`policies.tf`: add a global session policy and its two rules below the app sign-on policy.

- `okta_policy_signon.engineering_session_policy`, with name `Engineering session policy`, description `Global session rules for dept_engineering only`, `status = "ACTIVE"`, `priority = 1` and `groups_included` holding the id of `okta_group.dept_engineering`.
- `okta_policy_rule_signon.engineering_off_network_rule` in that policy, with name `Engineering off network rule`, `priority = 1`, `status = "ACTIVE"`, `access = "ALLOW"`, `network_connection = "OFF_NETWORK"`, `mfa_required = true`, `mfa_prompt = "SESSION"`, `mfa_lifetime = 15` and `session_lifetime = 240`.
- `okta_policy_rule_signon.engineering_anywhere_rule` in that policy, with name `Engineering anywhere rule`, `priority = 2`, `status = "ACTIVE"`, `access = "ALLOW"`, `network_connection = "ANYWHERE"`, `session_lifetime = 480`, and `depends_on` the off network rule so it is created second.

[Which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies) explains how the two policy types and their priorities work.

The first rule asks for multifactor authentication (MFA) off network, and again once `mfa_lifetime` has passed. The second rule covers every other sign-in. Terraform ignores `priority` when it orders creates ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)), so `depends_on` makes the second rule wait for the first. It takes a list of resource addresses, with no `.id`:

```
depends_on = [okta_policy_rule_signon.engineering_off_network_rule]
```

| `okta_policy_signon` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Policy name |
| `description` | no | Policy description |
| `status` | no | `ACTIVE` (the default) or `INACTIVE` |
| `priority` | no | Place in the list. Without it, Okta puts the policy last |
| `groups_included` | no | Assign to Groups |

| `okta_policy_rule_signon` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Rule name |
| `policy_id` | no | The policy the rule belongs to |
| `priority`, `status`, `access` | no | Rule order, status, and THEN Access is (`ALLOW` by default) |
| `network_connection` | no | IF User's IP is. `ANYWHERE` by default |
| `mfa_required`, `mfa_prompt`, `mfa_lifetime` | no | Multifactor authentication (MFA) is, and Users will be prompted for MFA |
| `session_lifetime` | no | Maximum Okta global session lifetime, in minutes. Default `120` |

See [`okta_policy_signon`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_signon.md) and [`okta_policy_rule_signon`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_rule_signon.md) for every argument.

## Steps

1. **Write the code.** In a text editor, add the policy and its two rules to `test-tenant/policies.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Short on time or stuck? Copy the answer instead: `cp ../labs/09_global_session_policy/answer/policies.tf .`

2. **Check the scope before you apply.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` `groups_included` holds one ID, the one `terraform output dept_group_ids` shows for `dept_engineering`.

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

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 0 changed, 3 destroyed.` `terraform destroy` at the end then reports 3 fewer than [When you're finished](../../README.md#when-youre-finished) says.

   This works while you are locked out. The policy governs how a user signs in to Okta ([Okta policies](https://developer.okta.com/docs/concepts/policies/)), and Terraform signs in with the client credentials flow, which has no user ([Okta service app guide](https://developer.okta.com/docs/guides/implement-oauth-for-okta-serviceapp/main/)).

## Check

In the Admin Console, open **Security > Global Session Policy**.

- Engineering session policy is at priority 1, above Default Policy.
- Its rules read, top to bottom: Engineering off network rule, Engineering anywhere rule, Default Rule.
- **Assigned to groups** shows dept_engineering only.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- A global session policy covers every sign-in to Okta for its groups, so scope it to a test group.
- `depends_on` sets creation order when no reference does.
- Terraform can remove a policy that blocks you, because its own sign-in is not a user sign-in.

## At work

- App sign-on rules sit in one consolidated block to stop priority drift ([Okta guide](https://developer.okta.com/docs/guides/terraform-migrate-consolidated-app-sign-on-policy-rules/main/)). Global session rules are separate resources, so `depends_on` sets their order.
- Set `priority` on every policy and rule. Okta still shifts other policies when a priority is taken, and the next `plan` shows the change ([which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies)).

## Next lab

[Move and remove resources](../10_move_resources/README.md)
