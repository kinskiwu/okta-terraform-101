# People

Do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: three staged test users with a department appear under Directory > People, and a group rule puts the Engineering user in dept_engineering.

## New words

- [reference](../../docs/glossary.md#reference)
- [Okta Expression Language](../../docs/glossary.md#okta-expression-language)
- [escaped quotes](../../docs/glossary.md#escaped-quotes)

## You need

- [Change and delete](../03_change_and_delete/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

`users.tf`: three staged users, below the file's first line. The first one:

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

Why the code looks this way:

- `example.com` is reserved for documentation: no email reaches a real person.
- Staged users get no activation email: Okta sends it only when a user is activated ([activate users](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-activate-user-account.htm)).
- Three users stay well inside the Integrator Free Plan's limit of 10 active users ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).

| `okta_user` argument | Required | In the Admin Console |
|---|---|---|
| `first_name`, `last_name` | yes | First name, Last name |
| `login` | yes | Username |
| `email` | yes | Primary email |
| `department` | no | Department |
| `status` | no | Status: `ACTIVE` (the default), `STAGED`, `SUSPENDED` or `DEPROVISIONED` |

See [`okta_user`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user.md) for every argument.

`group_rules.tf`: the dept_engineering_rule group rule, below the file's first line:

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

- `okta_group.dept_engineering.id` is a reference: it reads the ID of the dept_engineering group. Terraform therefore creates the group before the rule.
- `expression_value` is an Okta Expression Language condition inside an [HCL](../../docs/glossary.md#hcl) string. For other `user.` attributes, see the [Okta Expression Language reference](https://developer.okta.com/docs/reference/okta-expression-language/).
- `String.toLowerCase` lowercases the department before the match. `Engineering`, `engineering` and `ENGINEERING` all match.
- The quotes around `engineering` are written `\"` so they do not end the string.

| `okta_group_rule` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name, at most 50 characters |
| `group_assignments` | yes | Then Assign to |
| `expression_value` | yes | The IF condition, in Okta Expression Language |
| `expression_type` | no | Not shown. Default `urn:okta:expression:1.0` |
| `status` | no | `ACTIVE` (the default) or `INACTIVE` |
| `remove_assigned_users` | no | Whether deleting the rule also removes the users it added. Default `false` |

See [`okta_group_rule`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group_rule.md) for every argument.

## Steps

1. **Write the users.** In a text editor, add the three users to `test-tenant/users.tf`.

   Then, in `test-tenant/`, run:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed, such as `users.tf`.

   Short on time or stuck? Copy the answer instead:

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

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.`

   If you see this instead: a `403` error. See [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

4. **Write the rule.** Add the rule to `test-tenant/group_rules.tf`.

   Then run:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed, such as `group_rules.tf`.

   If you see this instead: an error at the `expression_value` line, such as `Missing newline after argument`. A `\"` around `engineering` is missing its backslash. Compare the line with What to build.

   Short on time or stuck? Copy the answer instead:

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

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

## Check

In the Admin Console:

- **Directory > People** lists Alex Rivera, Sam Patel and Jordan Lee with status Staged. Each profile shows its department.
- **Directory > Groups > dept_engineering > People** lists Alex Rivera, managed by rule dept_engineering_rule, and still staged. Sam Patel and Jordan Lee are not members. If the list is empty, refresh the page after a minute.
- Under **Directory > Groups**, the **Rules** tab lists dept_engineering_rule.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- An argument sets one attribute of the Okta object.
- A reference reads another block's value, and it sets the order in which Terraform creates them.
- An Okta expression goes inside an HCL string, with inner quotes escaped as `\"`.

## At work

- Removing an `okta_user` block deactivates and deletes the user in one `apply`. Okta can't undo a deletion. Deprovision a user first ([deprovision first](../../docs/production.md#deprovision-users-before-you-delete-them)).
- Deleting a rule, or changing its target group, leaves existing members in the group. `remove_assigned_users` defaults to `false`. A new `group_assignments` replaces the rule ([provider source](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/okta/services/idaas/resource_okta_group_rule.go)). Removing a rule-managed user from the group by hand adds them to the rule's exceptions ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-create-group-rules.htm)).

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has group memberships and linked objects. Skip it if you like. The next lab does not need it.

## Next lab

[Group attribute](../05_group_attribute/BASICS.md)
