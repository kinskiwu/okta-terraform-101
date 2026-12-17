# People

Do every step.

Goal: three staged test users appear under Directory > People, and a group rule puts the Engineering user in dept_engineering.

## New words

- [reference](../../docs/glossary.md#reference)
- [Okta Expression Language](../../docs/glossary.md#okta-expression-language)
- [escaped quotes](../../docs/glossary.md#escaped-quotes)

## You need

- [Change and delete](../03_change_and_delete/BASICS.md) done.

## What to build

`users.tf` holds three staged users. The first one:

```hcl
resource "okta_user" "alex_rivera" {
  first_name = "Alex"
  last_name  = "Rivera"
  login      = "alex.rivera@example.com"
  email      = "alex.rivera@example.com"
  department = "Engineering"
  status     = "STAGED"
}
```

Write the other two the same way:

| Terraform name | Name | Login and email | Department |
|---|---|---|---|
| `sam_patel` | Sam Patel | `sam.patel@example.com` | `Sales` |
| `jordan_lee` | Jordan Lee | `jordan.lee@example.com` | `Marketing` |

`example.com` is a placeholder. A free org accepts only the domain of the email you signed up with. Use that domain, for example `test.alex.rivera@<your-domain>`.

Why the code looks this way:

- Staged users get no activation email: Okta sends it only when a user is activated ([activate users](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-activate-user-account.htm)).

| `okta_user` argument | Required | In the Admin Console |
|---|---|---|
| `first_name`, `last_name` | yes | First name, Last name |
| `login` | yes | Username |
| `email` | yes | Primary email |
| `department` | no | Department |
| `status` | no | Status: `ACTIVE` (the default), `STAGED`, `SUSPENDED` or `DEPROVISIONED` |

See [`okta_user`](https://registry.terraform.io/providers/okta/okta/8.0.0/docs/resources/user) for every argument.

`group_rules.tf` holds the dept_engineering_rule group rule:

```hcl
resource "okta_group_rule" "dept_engineering_rule" {
  name              = "dept_engineering_rule"
  status            = "ACTIVE"
  group_assignments = [okta_group.dept_engineering.id]
  expression_type   = "urn:okta:expression:1.0"
  expression_value  = "String.toLowerCase(user.department) == \"engineering\""
}
```

Why the code looks this way:

- `okta_group.dept_engineering.id` is a [reference](../../docs/glossary.md#reference) to the dept_engineering group's ID.
- `expression_value` holds an Okta Expression Language condition in an [HCL](../../docs/glossary.md#hcl) string. Its inner quotes are escaped as `\"`. For other `user.` attributes, see the [Okta Expression Language reference](https://developer.okta.com/docs/reference/okta-expression-language/).
- `String.toLowerCase` lowercases the department before the match. `Engineering`, `engineering` and `ENGINEERING` all match.

| `okta_group_rule` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name, at most 50 characters |
| `group_assignments` | yes | Then Assign to |
| `expression_value` | yes | The IF condition, in Okta Expression Language |
| `expression_type` | no | Not shown. Default `urn:okta:expression:1.0` |
| `status` | no | `ACTIVE` (the default) or `INACTIVE` |
| `remove_assigned_users` | no | Whether deleting the rule also removes the users it added. Default `false` |

See [`okta_group_rule`](https://registry.terraform.io/providers/okta/okta/8.0.0/docs/resources/group_rule) for every argument.

## Steps

1. **Write the users.** In a text editor, add the three users to `test-tenant/users.tf`.

   Then, in `test-tenant/`, run:

   ```
   terraform fmt
   ```

   Stuck? Copy the answer:

   ```
   cp ../labs/04_people/answer/users.tf .
   ```

2. **Preview the users.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.`

3. **Create the users.**

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.`

   If you see this instead: a `403` error. See [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

   If you see this instead: `In a free org, the email and secondary email domain must match the email domain of the org creator.` In `users.tf`, change `example.com` in each `login` and `email` to the domain of the email you signed up with. Then run `terraform apply` again.

4. **Write the rule.** Add it to `group_rules.tf`.

   Then run:

   ```
   terraform fmt
   ```

   If you see this instead: an error at the `expression_value` line, such as `Missing newline after argument`. A `\"` around `engineering` is missing its backslash. Compare the line with What to build.

   Stuck? Copy the answer:

   ```
   cp ../labs/04_people/answer/group_rules.tf .
   ```

5. **Preview the rule.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.`

6. **Create the rule.**

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

## Check

In the Admin Console:

- **Directory > People** lists Alex Rivera, Sam Patel and Jordan Lee with status Staged. Each profile shows its department.
- **Directory > Groups > dept_engineering > People** lists Alex Rivera, managed by rule dept_engineering_rule, and still staged. Sam Patel and Jordan Lee are not members. If the list is empty, refresh the page after a minute.
- Under **Directory > Groups**, the **Rules** tab lists dept_engineering_rule.

## What you learned

- A reference reads another block's value, and it sets the order in which Terraform creates them.

## At work

- Set `status = "DEPROVISIONED"` and apply before you remove a user block ([deprovision first](../../docs/production.md#deprovision-users-before-you-delete-them)).
- Deleting a rule, or changing its target group, leaves existing members in the group. Changing `group_assignments` deletes and recreates the rule ([provider source](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/okta/services/idaas/resource_okta_group_rule.go)). Removing a rule-managed user from the group by hand adds them to the rule's exceptions ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-create-group-rules.htm)).

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has group memberships and linked objects.

## Next lab

[Group attribute](../05_group_attribute/BASICS.md)
