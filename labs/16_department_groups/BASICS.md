# Department groups

Do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: one block makes all four department groups, and `plan` shows only moves.

## New words

- [for_each](../../docs/glossary.md#for_each)
- [locals](../../docs/glossary.md#locals)
- [moved block](../../docs/glossary.md#moved-block)

## You need

- [Branding](../15_branding/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

The four department groups differ only in name and description.

- A map holds `key = value` pairs inside `{ }`, like the `dept_group_ids` output.
- A `locals` block names a map of those two values.
- `for_each` makes one group per map entry.
- `local.departments` is the map, a value in your files.
- `okta_group.departments` is the four groups Terraform makes from it.
- Each group's address becomes `okta_group.departments["<key>"]`.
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

- `each.key` is the map key, such as `dept_it`.
- `each.value` is its description.
- `practice_users` and `app_salesforce_users` stay as they are. `practice_users` keeps its own block because extra practice answers name it.

`moves.tf` (new): one `moved` block per group. The one for `dept_it` is:

```hcl
moved {
  from = okta_group.dept_it
  to   = okta_group.departments["dept_it"]
}
```

Write the same for `dept_engineering`, `dept_sales` and `dept_growth`.

Change the seven references that still name the old addresses, as this table shows. One is in `group_rules.tf`, two are in `policies.tf` and four are in `outputs.tf`.

| File | Old | New |
|---|---|---|
| `group_rules.tf` | `group_assignments = [okta_group.dept_engineering.id]` | `group_assignments = [okta_group.departments["dept_engineering"].id]` |
| `policies.tf`, first rule | `groups_included = [okta_group.dept_engineering.id]` | `groups_included = [okta_group.departments["dept_engineering"].id]` |
| `policies.tf`, second rule | `groups_included = [okta_group.dept_sales.id]` | `groups_included = [okta_group.departments["dept_sales"].id]` |
| `outputs.tf`, `dept_group_ids` | `okta_group.dept_it.id`, and the same for the other three | `okta_group.departments["dept_it"].id`, and the same for the other three |

## Steps

1. **Record the IDs.** Print the groups' IDs first. The Check compares them before and after. In `test-tenant/`:

   ```
   terraform output dept_group_ids
   ```

   Expected result: four lines such as `"dept_it" = "00g..."`, one per department group. Keep them in a note.

2. **Write the changes.** In a text editor, make the changes above. Edit `test-tenant/groups.tf`, `group_rules.tf`, `policies.tf` and `outputs.tf`. Create `moves.tf` in `test-tenant/`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/16_department_groups/answer/groups.tf .
   cp ../labs/16_department_groups/answer/group_rules.tf .
   cp ../labs/16_department_groups/answer/policies.tf .
   cp ../labs/16_department_groups/answer/outputs.tf .
   cp ../labs/16_department_groups/answer/moves.tf .
   ```

3. **Check every reference.** `terraform validate` checks the files for mistakes without contacting Okta. One such mistake is a reference to a block that does not exist.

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

   If you see this instead: any `to add` or `to destroy`. `moves.tf` is missing. Terraform would delete the four groups and create new ones.

   **Do not apply.** Create `moves.tf` and run `plan` again.

5. **Record the moves.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 0 changed, 0 destroyed.`

6. **See the new addresses.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.departments["dept_it"]` and the other three department groups, with no `okta_group.dept_it`.

7. **Delete `moves.tf`.** State now holds the new addresses. The `moved` blocks have done their job.

   ```
   rm moves.tf
   terraform plan
   ```

   Expected result: `No changes.`

## Check

In the Admin Console, open **Directory > Groups**. It still lists the four department groups.

Run `terraform output dept_group_ids`. It prints the same four IDs you kept in step 1. Okta kept every group.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- `for_each` makes one object per map entry, addressed `type.label["key"]`.
- `locals` names a value used inside the configuration.
- `moved` turns an address change into no change in Okta.

## At work

- Add a department by adding one line to the map ([for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each)).
- Removing a key destroys that group; read the plan ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has importing several console-made groups with one block. Skip it if you like. The next lab does not need it.

## Next lab

You have finished the labs. See [When you're done](../../README.md#when-youre-done).
