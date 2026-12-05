# Group rules

Goal: a group rule places users whose department is Engineering into the dept_engineering group.

## New words

- [Okta Expression Language](../../docs/glossary.md#okta-expression-language)
- [escaped quotes](../../docs/glossary.md#escaped-quotes)

## You need

- [Test users](../04_users/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `outputs.tf` and `users.tf`.

## What to build

`group_rules.tf` (new): add the dept_engineering_rule group rule:

```
resource "okta_group_rule" "dept_engineering_rule" {
  name              = "dept_engineering_rule"
  status            = "ACTIVE"
  group_assignments = [okta_group.dept_engineering.id]
  expression_type   = "urn:okta:expression:1.0"
  expression_value  = "user.department == \"Engineering\""
}
```

`expression_value` is an Okta Expression Language condition inside an [HCL](../../docs/glossary.md#hcl) string. The quotes around `Engineering` are written `\"` so they do not end the string. `okta_group.dept_engineering.id` reads the ID of the group from the More groups lab. For other `user.` attributes, see the [Okta Expression Language reference](https://developer.okta.com/docs/reference/okta-expression-language/).

| Argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name, at most 50 characters |
| `group_assignments` | yes | Then Assign to |
| `expression_value` | yes | The IF condition, in Okta Expression Language |
| `expression_type` | no | Not shown. Default `urn:okta:expression:1.0` |
| `status` | no | `ACTIVE` (the default) or `INACTIVE` |
| `remove_assigned_users` | no | Whether deleting the rule also removes the users it added. Default `false` |

See [`okta_group_rule`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group_rule.md) for every argument.

## Steps

1. **Write the code.** In a text editor, create `group_rules.tf` in `test-tenant/` with the rule. Then, in `test-tenant/`:

   ```
   terraform fmt
   ls
   ```

   Expected result: `ls` lists `group_rules.tf`.

   Short on time or stuck? Copy the answer instead: `cp ../labs/05_group_rules/answer/group_rules.tf .`

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.`

3. **Create the rule.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

   If you see this instead: a 403 error. The service app does not have the Super Administrator role. See [errors](../../docs/tenant_setup.md#errors).

## Check

In the Admin Console, open **Directory > Groups > dept_engineering > People**.

- Alex Rivera is a member, managed by rule dept_engineering_rule, and still staged.
- Sam Patel and Jordan Lee are not members.

Under **Directory > Groups**, the **Rules** tab lists dept_engineering_rule.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- A group rule assigns users by a profile attribute. When the attribute changes, the membership changes.
- Okta Expression Language goes inside an HCL string, with inner quotes escaped as `\"`.

## At work

- Deleting a rule, or changing its target group, leaves existing members in the group: `remove_assigned_users` defaults to `false`, and a new `group_assignments` replaces the rule ([provider source](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/okta/services/idaas/resource_okta_group_rule.go)). Removing a rule-managed user from the group by hand adds them to the rule's exceptions ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-create-group-rules.htm)).

## Next lab

[Import a group](../06_import/README.md)
