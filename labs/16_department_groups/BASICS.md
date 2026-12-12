# Department groups

Do every step.

Goal: one block makes all four department groups, and `plan` shows only moves.

## New words

- [for_each](../../docs/glossary.md#for_each)
- [locals](../../docs/glossary.md#locals)
- [moved block](../../docs/glossary.md#moved-block)

## You need

- [Branding](../15_branding/BASICS.md) done.

## What to build

The four department groups differ only in name and description.

- A map holds `key = value` pairs inside `{ }`, like the `dept_group_ids` output.
- A `locals` block names the map. `for_each` makes one group per entry.
- `moved` blocks tell Terraform the old and new addresses are the same groups.

`groups.tf`: replace the four department blocks, `dept_it`, `dept_engineering`, `dept_sales` and `dept_growth`, with this. Put it after the file's comments, above `practice_users`:

```hcl
locals {
  # Okta name and description of each department group.
  departments = {
    dept_it          = "IT department members"
    dept_engineering = "Engineering department members"
    dept_sales       = "Sales department members"
    dept_growth      = "Growth department members"
  }
}

resource "okta_group" "departments" {
  for_each = local.departments

  name                      = each.key
  description               = each.value
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}
```

Why the code looks this way:

- `each.key` is the Okta name, such as `dept_it`. `each.value` is the description.
- `practice_users` and `app_salesforce_users` stay as separate blocks.

`moves.tf` (new): one `moved` block per group. The one for `dept_it` is:

```hcl
moved {
  from = okta_group.dept_it
  to   = okta_group.departments["dept_it"]
}
```

Write the same for `dept_engineering`, `dept_sales` and `dept_growth`.

Change the seven references the table lists.

| File | Old | New |
|---|---|---|
| `group_rules.tf` | `group_assignments = [okta_group.dept_engineering.id]` | `group_assignments = [okta_group.departments["dept_engineering"].id]` |
| `policies.tf`, first rule | `groups_included = [okta_group.dept_engineering.id]` | `groups_included = [okta_group.departments["dept_engineering"].id]` |
| `policies.tf`, second rule | `groups_included = [okta_group.dept_sales.id]` | `groups_included = [okta_group.departments["dept_sales"].id]` |
| `outputs.tf`, `dept_group_ids` | `okta_group.dept_it.id`, and the same for the other three | `okta_group.departments["dept_it"].id`, and the same for the other three |

## Steps

1. **Record the IDs.** Print the groups' IDs. In `test-tenant/`:

   ```
   terraform output dept_group_ids
   ```

   Expected result: a map in braces with one line per department group, such as `"dept_it" = "00g..."`. Keep them in a note.

2. **Write the changes.** Edit `groups.tf`, `group_rules.tf`, `policies.tf` and `outputs.tf` in `test-tenant/`, and create `moves.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Stuck? Copy the answers:

   ```
   cp ../labs/16_department_groups/answer/groups.tf .
   cp ../labs/16_department_groups/answer/group_rules.tf .
   cp ../labs/16_department_groups/answer/policies.tf .
   cp ../labs/16_department_groups/answer/outputs.tf .
   cp ../labs/16_department_groups/answer/moves.tf .
   ```

3. **Check every reference.** `terraform validate` finds a reference to a block that does not exist.

   ```
   terraform validate
   ```

   Expected result: `Success! The configuration is valid.`

   If you see this instead: `Reference to undeclared resource` for an `okta_group.dept_...` address. A reference from the table above still names the old address. Change it and run `validate` again.

4. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: one line per group, such as `okta_group.dept_it has moved to okta_group.departments["dept_it"]`, and `Plan: 0 to add, 0 to change, 0 to destroy.`

   If you see this instead: any `to add` or `to destroy`. `moves.tf` is missing, or a `from` or `to` address in it is wrong. Terraform would delete the four groups and create new ones.

   **Stop. Do not apply.**

   Fix `moves.tf` and run `plan` again.

5. **Record the moves.**

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 0 added, 0 changed, 0 destroyed.`

6. **Delete `moves.tf`.**

   ```
   rm moves.tf
   terraform plan
   ```

   Expected result: `No changes.`

## Check

In the Admin Console, open **Directory > Groups**. It still lists the four department groups.

Run `terraform output dept_group_ids`. It prints the same four IDs you kept in step 1.

## What you learned

- One `for_each` block replaces four blocks that differ only in name and description.
- A `moved` block per old address keeps each group's ID.
- Delete `moves.tf` after one apply.

## At work

- Add a department by adding one line to the map ([for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each)).
- Removing a key destroys that group. Read the plan ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has one exercise that imports two console-made groups with one `import` block.

## Next lab

See [When you're done](../../README.md#when-youre-done).
