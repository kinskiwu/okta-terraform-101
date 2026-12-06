# Sign-on policies: extra practice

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

## practice_policy_rule

Ticket: security wants one app sign-on rule as its own resource, as older projects write rules.

Build `okta_app_signon_policy.practice_policy` (name `Practice policy`, description `Sign-on rules for practice_users only, used by no app`) and `okta_app_signon_policy_rule.practice_two_factor_rule` in it (name `Practice two factor rule`, `status = "INACTIVE"`, `priority = 1`, `access = "ALLOW"`, `factor_mode = "2FA"`, `groups_included` holding the id of `okta_group.practice_users`).

Provider pages: [`okta_app_signon_policy`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy.md), [`okta_app_signon_policy_rule`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rule.md).

Guard: no app uses the policy. The rule is inactive and scoped to practice_users, which has no members. It reaches no one.

- To move single rules into the consolidated resource from the basics, release them with `removed` blocks first. That way, no policy's rules are managed by both resource types.
- Set `priority` explicitly: the single-rule resource keeps `priority = 0` in state when it is left out ([migration from `okta_app_signon_policy_rule`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy_rules.md#migration-from-okta_app_signon_policy_rule)).

Expected plan: `2 to add`.

Check: **Security > Authentication Policies > App sign-in policies** lists Practice policy, with Practice two factor rule shown as Inactive.

Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
# No app uses this policy, so its rule reaches no one.
resource "okta_app_signon_policy" "practice_policy" {
  name        = "Practice policy"
  description = "Sign-on rules for practice_users only, used by no app"
}

resource "okta_app_signon_policy_rule" "practice_two_factor_rule" {
  policy_id       = okta_app_signon_policy.practice_policy.id
  name            = "Practice two factor rule"
  status          = "INACTIVE"
  priority        = 1
  access          = "ALLOW"
  factor_mode     = "2FA"
  groups_included = [okta_group.practice_users.id]
}
```

</details>

## global_session_policy

> **Lockout warning**
>
> - A global session policy decides how every user it covers signs in to Okta.
> - A mistake that covers your own account can lock you out of the Admin Console.
> - This exercise scopes the policy to practice_users, which has no members. Never change the scope to Everyone or to a group you belong to, and never delete the `groups_included` line.
> - Keep the Admin Console open in this window until step 4 is done, so you still have a session if a new sign-in fails.

Ticket: security wants MFA off network for one group, with shorter sessions.

Build:

- `okta_policy_signon.practice_session_policy`, with name `Practice session policy`, description `Global session rules for practice_users only`, `status = "ACTIVE"`, `priority = 1` and `groups_included` holding the id of `okta_group.practice_users`.
- `okta_policy_rule_signon.practice_off_network_rule` in that policy, with name `Practice off network rule`, `priority = 1`, `status = "ACTIVE"`, `access = "ALLOW"`, `network_connection = "ZONE"`, `network_excludes` holding the id of the `LegacyIpZone` network zone, `mfa_required = true`, `mfa_prompt = "SESSION"`, `mfa_lifetime = 15` and `session_lifetime = 240`.
- `data.okta_network_zone.legacy_ip_zone`, which reads the `LegacyIpZone` IP zone already in your org (**Security > Networks**).
- `okta_policy_rule_signon.practice_anywhere_rule` in that policy, with name `Practice anywhere rule`, `priority = 2`, `status = "ACTIVE"`, `access = "ALLOW"`, `network_connection = "ANYWHERE"`, `session_lifetime = 480`, and `depends_on` the off network rule so it is created second.

[Which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies) explains how the two policy types and their priorities work.

Why the code looks this way:

- The first rule asks for multifactor authentication (MFA) off network, and again once `mfa_lifetime` has passed.
- Okta refuses `network_connection = "OFF_NETWORK"` in an org with more than one network zone: `You cannot use the connection type: OFF_NETWORK when the feature: MULTIPLE_NETWORK_ZONES is enabled.` So the rule says off network another way: any zone except `LegacyIpZone`.
- The second rule covers every other sign-in.
- Terraform ignores `priority` when it orders creates ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)). `depends_on` makes the second rule wait for the first.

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
| `network_excludes` | no | The zones excluded when `network_connection` is `ZONE` |
| `mfa_required`, `mfa_prompt`, `mfa_lifetime` | no | Multifactor authentication (MFA) is, and Users will be prompted for MFA |
| `session_lifetime` | no | Maximum Okta global session lifetime, in minutes. Default `120` |

Provider pages: [`okta_policy_signon`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_signon.md), [`okta_policy_rule_signon`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_rule_signon.md).

Guard: the scope in the lockout warning above.

1. **Write the code.** Add the policy and its two rules to `test-tenant/practice.tf`, below its first line. Then, in `test-tenant/`, run `terraform fmt`.

   Expected result: no output, or the names of the files `fmt` changed.

2. **Check the scope before you apply.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` `groups_included` holds one ID.

   Compare it with the `id` this prints:

   ```
   terraform state show okta_group.practice_users
   ```

   Expected result: the same ID as in `groups_included`.

   If you see this instead: `groups_included` holds a different ID, or more than one.

   **Stop. Do not apply.**

   Fix the block and run `plan` again.

3. **Create the policy and rules.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` The output lists `practice_off_network_rule` finishing before `practice_anywhere_rule` starts.

4. **Confirm you can still sign in.** Keep the Admin Console open, and sign in to it again in a private window.

   Expected result: you reach the Admin Console as before. practice_users has no members. This proves only that the policy did not catch your account.

   If sign-in fails: in `test-tenant/`, delete every line below the first line of `practice.tf`, then run:

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 0 changed, 3 destroyed.`

   This works while you are locked out. The policy governs how a user signs in to Okta ([Okta policies](https://developer.okta.com/docs/concepts/policies/)). Terraform signs in with the client credentials flow, which has no user ([Okta service app guide](https://developer.okta.com/docs/guides/implement-oauth-for-okta-serviceapp/main/)).

Expected plan: `3 to add`.

Check: in **Security > Global Session Policy**:

- Practice session policy is at priority 1, above Default Policy.
- Its rules read, top to bottom: Practice off network rule, Practice anywhere rule, Default Rule.
- **Assigned to groups** shows practice_users only.

Teardown: `3 to destroy`.

<details>
<summary>Answer</summary>

```hcl
data "okta_network_zone" "legacy_ip_zone" {
  name = "LegacyIpZone"
}

resource "okta_policy_signon" "practice_session_policy" {
  name            = "Practice session policy"
  description     = "Global session rules for practice_users only"
  status          = "ACTIVE"
  priority        = 1
  groups_included = [okta_group.practice_users.id]
}

resource "okta_policy_rule_signon" "practice_off_network_rule" {
  policy_id          = okta_policy_signon.practice_session_policy.id
  name               = "Practice off network rule"
  priority           = 1
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "ZONE"
  network_excludes   = [data.okta_network_zone.legacy_ip_zone.id]
  mfa_required       = true
  mfa_prompt         = "SESSION"
  mfa_lifetime       = 15
  session_lifetime   = 240
}

resource "okta_policy_rule_signon" "practice_anywhere_rule" {
  policy_id          = okta_policy_signon.practice_session_policy.id
  name               = "Practice anywhere rule"
  priority           = 2
  status             = "ACTIVE"
  access             = "ALLOW"
  network_connection = "ANYWHERE"
  session_lifetime   = 480

  # Terraform ignores priority when ordering creates, so this creates rule 1 first.
  depends_on = [okta_policy_rule_signon.practice_off_network_rule]
}
```

</details>

## mfa_enrollment_policy

> **Lockout warning**
>
> - An active authenticator enrollment policy can make the users it covers enroll in new factors at their next sign-in.
> - This exercise keeps the policy at `status = "INACTIVE"` and scoped to practice_users. Never make it `ACTIVE`, and never change the scope.

Ticket: security drafts an authenticator enrollment policy before turning it on.

Build:

- `okta_policy_mfa.practice_mfa_policy` (name `Practice MFA policy`, description `Authenticator enrollment rules for practice_users only`, `status = "INACTIVE"`, `is_oie = true`, `groups_included` holding the id of `okta_group.practice_users`), with `okta_password` and `okta_verify` set to `enroll = "REQUIRED"` and `okta_email` set to `enroll = "NOT_ALLOWED"`.
- `okta_policy_rule_mfa.practice_mfa_rule` in that policy (name `Practice MFA rule`, `status = "INACTIVE"`, `enroll = "LOGIN"`).

`is_oie = true` because the policy uses Identity Engine authenticators instead of factors.

`okta_password`, `okta_verify` and `okta_email` take a map, not a nested block. Write them with `=`, as in `okta_password = { enroll = "REQUIRED" }`.

Provider pages: [`okta_policy_mfa`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_mfa.md), [`okta_policy_rule_mfa`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_rule_mfa.md).

Guard: both have `status = "INACTIVE"`. Okta applies them to no one. The policy is scoped to practice_users. This course never activates an MFA policy.

- The org keeps email for recovery only, so it can't be offered for enrollment.
- Okta rejects a policy that leaves no multifactor authenticator enabled.

Expected plan: `2 to add`.

Check: **Security > Authenticators > Enrollment** lists Practice MFA policy, Inactive.

Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
# Inactive, so Okta applies it to no one, and scoped to practice_users, which has no members.
resource "okta_policy_mfa" "practice_mfa_policy" {
  name            = "Practice MFA policy"
  description     = "Authenticator enrollment rules for practice_users only"
  status          = "INACTIVE"
  is_oie          = true
  groups_included = [okta_group.practice_users.id]

  okta_password = {
    enroll = "REQUIRED"
  }

  # The org keeps email for recovery only, so it can't be offered for enrollment.
  okta_email = {
    enroll = "NOT_ALLOWED"
  }

  # Okta rejects a policy that leaves no multifactor authenticator enabled.
  okta_verify = {
    enroll = "REQUIRED"
  }
}

resource "okta_policy_rule_mfa" "practice_mfa_rule" {
  policy_id = okta_policy_mfa.practice_mfa_policy.id
  name      = "Practice MFA rule"
  status    = "INACTIVE"
  enroll    = "LOGIN"
}
```

</details>

## profile_enrollment

Ticket: the Signup Portal must never let strangers register.

This exercise has two phases and its own teardown.

Provider pages: [`okta_policy_profile_enrollment`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_profile_enrollment.md), [`okta_policy_profile_enrollment_apps`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_profile_enrollment_apps.md), [`okta_ui_schema`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/ui_schema.md), [`okta_policy_rule_profile_enrollment`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_rule_profile_enrollment.md).

Guard: `unknown_user_action = "DENY"` stops self-registration. Until phase 2, the rule keeps Okta's default. The app has no users, and its redirect URI is a placeholder.

Keep `access = "ALLOW"`: Okta refuses `DENY` there once the policy exists. `unknown_user_action = "DENY"` is the setting that turns sign-up off. Deleting the rule resource deletes the rule in Okta, so the teardown uses a `removed` block.

### Phase 1: the app, the policy and the form

Build:

- `okta_app_oauth.signup_portal` (label `Signup Portal`, type `browser`, grant type `authorization_code`, response type `code`, redirect URI `https://signup-portal.example.com/callback`, `token_endpoint_auth_method = "none"`, `pkce_required = true`).
- `okta_policy_profile_enrollment.signup_portal_policy` (name `Signup Portal policy`).
- `okta_policy_profile_enrollment_apps.signup_portal_policy`, which puts `okta_app_oauth.signup_portal` on that policy.
- `okta_ui_schema.signup_form`, a form labeled `Signup form` with button `Submit` and one `First name` field for `#/properties/firstName`.

Expected plan: `4 to add`.

Apply it before phase 2. Run `terraform apply`. Type `yes` when asked. Expected result: `Apply complete! Resources: 4 added, 0 changed, 0 destroyed.`

**Do phase 2 right away. Until then, the policy's Catch-all Rule lets anyone who opens Signup Portal register.**

<details>
<summary>Answer, phase 1</summary>

```hcl
resource "okta_app_oauth" "signup_portal" {
  label                      = "Signup Portal"
  type                       = "browser"
  grant_types                = ["authorization_code"]
  response_types             = ["code"]
  redirect_uris              = ["https://signup-portal.example.com/callback"]
  token_endpoint_auth_method = "none"
  pkce_required              = true
}

resource "okta_policy_profile_enrollment" "signup_portal_policy" {
  name = "Signup Portal policy"
}

resource "okta_policy_profile_enrollment_apps" "signup_portal_policy" {
  policy_id = okta_policy_profile_enrollment.signup_portal_policy.id
  apps      = [okta_app_oauth.signup_portal.id]
}

resource "okta_ui_schema" "signup_form" {
  ui_schema {
    type         = "Group"
    label        = "Signup form"
    button_label = "Submit"

    elements {
      type  = "Control"
      label = "First name"
      scope = "#/properties/firstName"
    }
  }
}
```

</details>

### Phase 2: adopt the Catch-all Rule

Adopt the Catch-all Rule with an import block, as in [Import](../06_import/BASICS.md). Okta created it with the policy and allows only one rule. Without an import block, Terraform tries to create a second rule, and Okta refuses it.

1. **Find the policy ID.** Run `terraform console`, type `okta_policy_profile_enrollment.signup_portal_policy.id`, then `exit`.

   Expected result: the policy ID in quotes.

2. **Find the rule ID.** In the browser where you are signed in to the Admin Console, open `https://<org_name>-admin.<base_url>/api/v1/policies/<policy_id>/rules`, with your own org name, base URL and the policy ID. The address uses the Admin Console domain, with `-admin`. Copy the `id` of the rule named Catch-all Rule.

   Expected result: a JSON list with one rule, named Catch-all Rule. Its `profileAttributes` lists `firstName`, `lastName` and `email`, and its `unknownUserAction` is `REGISTER`.

   If you see this instead: a sign-in page, or JSON with an `errorCode`. Check the org name, base URL and policy ID in the address. If it still fails, stop here and use the phase 1 case in [Teardown](#teardown).

3. **Write the code.** Below the phase 1 blocks, copy the `import` block and the `okta_policy_rule_profile_enrollment.signup_portal_catch_all_rule` resource from the answer. The resource's settings must match the rule Okta made. In the import `id`, replace `paste-rule-id-here` with the rule ID from step 2. The policy ID part fills itself in. Check the resource sets `unknown_user_action = "DENY"`.

4. **Preview the import.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to import, 0 to add, 1 to change, 0 to destroy.` The one change is `unknown_user_action`, from `"REGISTER"` to `"DENY"`, which turns sign-up off.

   If you see this instead: a change to a `profile_attributes` block. The resource's attributes differ from the rule's. Compare them with the JSON from step 2.

5. **Apply.** Run `terraform apply`. Type `yes` when asked. Expected result: `Apply complete! Resources: 1 imported, 0 added, 1 changed, 0 destroyed.`

Try next (optional): set `ui_schema_id = okta_ui_schema.signup_form.id` inside `profile_enrollment`, and run `plan`: `1 to change`.

**Do not apply it.**

The teardown assumes the rule has no form. Remove the line again before the teardown.

<details>
<summary>Answer, phase 2: add below the phase 1 blocks</summary>

```hcl
# Phase 2: Okta creates the Catch-all Rule with the policy and refuses a second one, so Terraform adopts it.
import {
  to = okta_policy_rule_profile_enrollment.signup_portal_catch_all_rule
  id = "${okta_policy_profile_enrollment.signup_portal_policy.id}/paste-rule-id-here"
}

# DENY stops self-registration. Every other setting keeps the value Okta gave the rule.
resource "okta_policy_rule_profile_enrollment" "signup_portal_catch_all_rule" {
  policy_id = okta_policy_profile_enrollment.signup_portal_policy.id
  type      = "PROFILE_ENROLLMENT"
  name      = "Catch-all Rule"
  status    = "ACTIVE"
  priority  = 99
  system    = true

  actions {
    profile_enrollment {
      access                       = "ALLOW"
      unknown_user_action          = "DENY"
      allowed_identifiers          = ["login"]
      progressive_profiling_action = "ENABLED"

      activation_requirements {
        email_verification = true
      }

      profile_attributes {
        name     = "firstName"
        label    = "First name"
        required = true
      }

      profile_attributes {
        name     = "lastName"
        label    = "Last name"
        required = true
      }

      profile_attributes {
        name     = "email"
        label    = "Primary email"
        required = true
      }
    }
  }
}
```

</details>

### Teardown

If you stopped after phase 1, no rule is in state. Use the usual teardown: delete every line below the first line of `practice.tf`, and `plan` shows `4 to destroy`.

After phase 2, this teardown differs from the other exercises. Deleting the policy deletes its rule in Okta. Terraform must stop managing the rule rather than destroy it.

1. Replace every line below the first line of `practice.tf` with only:

   ```hcl
   removed {
     from = okta_policy_rule_profile_enrollment.signup_portal_catch_all_rule

     lifecycle {
       destroy = false
     }
   }
   ```

2. Run `terraform plan`. Expected result: `okta_policy_rule_profile_enrollment.signup_portal_catch_all_rule will no longer be managed by Terraform` and `Plan: 0 to add, 0 to change, 4 to destroy.`
3. Run `terraform apply`. Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 0 changed, 4 destroyed.`
4. Delete the `removed` block too, and run `terraform plan`. Expected result: `No changes.`

Back to [Sign-on policies](BASICS.md).
