# group_rules

Goal: a group rule places users whose department is Engineering into the Engineering group.

## New words

- [Okta Expression Language](../../docs/glossary.md#okta-expression-language)
- [escaped quotes](../../docs/glossary.md#escaped-quotes)
- [reference](../../docs/glossary.md#reference)

## You need

- [users](../users/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf` and `users.tf`.

## What changes

`group_rules.tf` is new:

```hcl
resource "okta_group_rule" "engineering" {
  name              = "Engineering by department"
  status            = "ACTIVE"
  group_assignments = [okta_group.team["engineering"].id]
  expression_type   = "urn:okta:expression:1.0"
  expression_value  = "user.department == \"Engineering\""
}
```

`expression_value` is an Okta Expression Language condition inside an [HCL](../../docs/glossary.md#hcl) string. The inner quotes around `Engineering` are written `\"` so HCL does not end the string early. `okta_group.team["engineering"].id` is a [reference](../../docs/glossary.md#reference): it reads the ID of the group many_groups created.

## Steps

1. **Copy the file in.** In `test-tenant/`:

   ```
   cp ../labs/group_rules/group_rules.tf .
   ls
   ```

   Expected result: `ls` lists `group_rules.tf`.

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

In the Admin Console, open **Directory > Groups > Engineering > People**.

- Alex Rivera is a member, managed by the rule Engineering by department. The rule adds staged users without activating them.
- Sam Patel and Jordan Lee are not members.

## What you learned

- A group rule assigns users by a profile attribute. When the attribute changes, the membership changes.
- Okta Expression Language goes inside an HCL string, with inner quotes escaped as `\"`.
- One resource can read another's ID by its address.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[import](../import/README.md)
