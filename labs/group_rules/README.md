# group_rules

Goal: a group rule places users whose department is Engineering into the dept_engineering group.

## New words

- [Okta Expression Language](../../docs/glossary.md#okta-expression-language)
- [escaped quotes](../../docs/glossary.md#escaped-quotes)

## You need

- [users](../users/README.md) done.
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

`expression_value` is an Okta Expression Language condition inside an [HCL](../../docs/glossary.md#hcl) string. The inner quotes around `Engineering` are written `\"` so HCL does not end the string early. `okta_group.dept_engineering.id` is a [reference](../../docs/glossary.md#reference): it reads the ID of the group many_groups created. For other `user.` attributes, see the [Okta Expression Language reference](https://developer.okta.com/docs/reference/okta-expression-language/).

A rule's Terraform name mirrors its Okta name and ends in `_rule`, so it reads apart from the group it fills.

| Argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name, at most 50 characters |
| `group_assignments` | yes | Assign to, the groups the rule adds users to |
| `expression_value` | yes | The rule's condition, written in Okta Expression Language |
| `expression_type` | no | Always `urn:okta:expression:1.0`, the default |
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

   Short on time or stuck? Copy the answer instead: `cp ../labs/group_rules/answer/group_rules.tf .`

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

- Alex Rivera is a member, managed by the rule dept_engineering_rule. The rule adds staged users without activating them.
- Sam Patel and Jordan Lee are not members.

Under **Directory > Groups**, the **Rules** tab lists dept_engineering_rule.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- A group rule assigns users by a profile attribute. When the attribute changes, the membership changes.
- Okta Expression Language goes inside an HCL string, with inner quotes escaped as `\"`.
- One resource can read another's ID by its address.

## At work

- Members stay when a rule changes. Deleting a rule, or changing its target group, leaves existing members in the old group: `remove_assigned_users` defaults to `false`, and a new `group_assignments` replaces the rule ([provider source](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/okta/services/idaas/resource_okta_group_rule.go), [`okta_group_rule`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group_rule.md)). Removing a rule-managed user from the group by hand adds them to the rule's exceptions ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-create-group-rules.htm)).
- An Okta template such as `${user.login}` is written `$${user.login}` inside a Terraform string. Otherwise Terraform reads it as its own template ([strings](https://developer.hashicorp.com/terraform/language/expressions/strings)).

## Next lab

[import](../import/README.md)
