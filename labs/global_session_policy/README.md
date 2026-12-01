# global_session_policy

Goal: a global session policy for the Engineering group appears at priority 1. Its two rules are created in order through `depends_on`.

> **Lockout warning**
>
> - A global session policy decides how every user it covers signs in to Okta.
> - A mistake that covers your own account can lock you out of the Admin Console.
> - This lab scopes the policy to one team group that holds only staged test users. Never change the scope to Everyone or to a group you belong to.

## New words

- [depends_on](../../docs/glossary.md#depends_on)

## You need

- [app_sign_on_policy](../app_sign_on_policy/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf`, `apps.tf` and `policies.tf`.

## What changes

`policies.tf` keeps the app sign-on policy and adds a global session policy with two rules. Each is a block: a section of code that starts with a name and is wrapped in braces, `{ }`.

```hcl
resource "okta_policy_signon" "engineering" {
  name            = "Engineering Sessions"
  description     = "Global session rules for the Engineering team group only"
  status          = "ACTIVE"
  priority        = 1
  groups_included = [okta_group.team["engineering"].id]
}

resource "okta_policy_rule_signon" "engineering_first" {
  policy_id          = okta_policy_signon.engineering.id
  name               = "Engineering off network"
  priority           = 1
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "OFF_NETWORK"
  mfa_required       = true
  mfa_prompt         = "SESSION"
  mfa_lifetime       = 15
  session_lifetime   = 240
}

resource "okta_policy_rule_signon" "engineering_second" {
  policy_id          = okta_policy_signon.engineering.id
  name               = "Engineering anywhere"
  priority           = 2
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "ANYWHERE"
  session_lifetime   = 480

  depends_on = [okta_policy_rule_signon.engineering_first]
}
```

The first rule asks for multifactor authentication (MFA) when `network_connection` is `OFF_NETWORK`, and asks again once `mfa_lifetime` has passed ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_rule_signon.md)). The second rule covers every other sign-in.

Terraform ignores `priority` when it decides what to create first ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)). `depends_on` makes the second rule wait for the first, so Okta receives them in priority order.

## Steps

1. **Copy the file in.** In `test-tenant/`:

   ```
   cp ../labs/global_session_policy/policies.tf .
   ls
   ```

   Expected result: `ls` lists `policies.tf`.

2. **Check the scope before you apply.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` `groups_included` holds one ID. It matches `engineering` in `terraform output team_group_ids`.

3. **Create the policy and rules.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` The output lists `engineering_first` finishing before `engineering_second` starts.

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

- Engineering Sessions is at priority 1, above Default Policy.
- Its rules read, top to bottom: Engineering off network, Engineering anywhere, Default Rule.
- **Assigned to groups** shows Engineering only.

## What you learned

- A global session policy covers every sign-in to Okta for its groups, so scope it to a test group.
- `depends_on` sets creation order when no reference does.
- Terraform can remove a policy that blocks you, because its own sign-in is not a user sign-in.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[move_resources](../move_resources/README.md)
