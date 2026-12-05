# many_groups

Goal: one block with `for_each` creates three department groups. An output prints their IDs.

## New words

- [variable](../../docs/glossary.md#variable)
- [for_each](../../docs/glossary.md#for_each)
- [output](../../docs/glossary.md#output)

## You need

- [first_group](../first_group/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf` from first_group.

## What to build

`variables.tf` gets your first variable of your own, `groups`, at the TODO below the credential variables, with a default that lists one group per department, keyed by the group's name in Okta, with a value that says what the group is for.

`groups.tf` keeps `okta_group.okta_admins` as it is and adds one block at the TODO, `okta_group.managed`, that makes a group per entry.

`each.key` is the entry's key, the group name. `each.value` is its value, the description. Removing or renaming a key deletes that group in Okta; see [what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object).

`outputs.tf` is new: add the `managed_group_ids` output at its TODO, which prints each group's ID.

## Steps

1. **Open the starters.** In `test-tenant/`:

   ```
   cp ../labs/many_groups/groups.tf .
   cp ../labs/many_groups/variables.tf .
   cp ../labs/many_groups/outputs.tf .
   ls
   ```

   Expected result: `ls` lists `groups.tf`, `outputs.tf` and `variables.tf`.

   The `groups.tf` and `variables.tf` copies replace your versions of those files. `outputs.tf` is new. Open the three files in a text editor and write the code at each TODO. Delete each TODO comment once its code is written, then run `terraform fmt`.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/many_groups/answer/groups.tf .
   cp ../labs/many_groups/answer/variables.tf .
   cp ../labs/many_groups/answer/outputs.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The new addresses are `okta_group.managed["dept_engineering"]`, `okta_group.managed["dept_sales"]` and `okta_group.managed["dept_support"]`. okta_admins is not in the plan.

   If you see this instead: `No configuration files`. The terminal is not in `test-tenant/`. See [errors](../../docs/tenant_setup.md#errors).

3. **Create the groups.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `managed_group_ids` with three IDs.

4. **Print the output again.**

   ```
   terraform output managed_group_ids
   ```

   Expected result: the same three keys and IDs.

## Check

In the Admin Console, open **Directory > Groups**. dept_engineering, dept_sales and dept_support are listed next to okta_admins.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- A variable holds data.
- `for_each` makes one resource per entry. Each resource's address ends in its key.
- Adding to a file leaves existing resources untouched.
- An output prints values Terraform learned from Okta.

## At work

- Renaming a map key deletes the group and creates a new one with a new ID, unless you add a `moved` block ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).

## Tested

Tested: 2026-12-02 on a live tenant, with Terraform v1.17.2 and okta/okta v8.0.0.

## Next lab

[users](../users/README.md)
