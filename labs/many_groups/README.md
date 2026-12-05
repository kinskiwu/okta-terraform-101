# many_groups

Goal: three department groups appear in the Admin Console. An output prints their IDs.

## New words

- [reference](../../docs/glossary.md#reference)
- [output](../../docs/glossary.md#output)

## You need

- [first_group](../first_group/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf` from first_group.

## What to build

`groups.tf` keeps `okta_group.okta_admins` as it is and adds three blocks at the TODO: `okta_group.dept_engineering`, `okta_group.dept_sales` and `okta_group.dept_marketing`. Each block is one group, written the same way as okta_admins.

`outputs.tf` is new: add the `dept_group_ids` output at its TODO, which prints each department group's ID. `okta_group.dept_engineering.id` is a reference: it reads the ID Okta gave that group.

## Steps

1. **Open the starters.** In `test-tenant/`:

   ```
   cp ../labs/many_groups/groups.tf .
   cp ../labs/many_groups/outputs.tf .
   ls
   ```

   Expected result: `ls` lists `groups.tf` and `outputs.tf`.

   The `groups.tf` copy replaces your version of that file. `outputs.tf` is new. Open both files in a text editor and write the code at each TODO. Delete each TODO comment once its code is written, then run `terraform fmt`.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/many_groups/answer/groups.tf .
   cp ../labs/many_groups/answer/outputs.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The new addresses are `okta_group.dept_engineering`, `okta_group.dept_sales` and `okta_group.dept_marketing`. okta_admins is not in the plan.

   If you see this instead: `No configuration files`. The terminal is not in `test-tenant/`. See [errors](../../docs/tenant_setup.md#errors).

3. **Create the groups.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `dept_group_ids` with three IDs.

4. **Print the output again.**

   ```
   terraform output dept_group_ids
   ```

   Expected result: the same three names and IDs.

## Check

In the Admin Console, open **Directory > Groups**. dept_engineering, dept_sales and dept_marketing are listed next to okta_admins.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- Each `resource` block makes one object in Okta.
- Adding to a file leaves existing resources untouched.
- An output prints values Terraform learned from Okta, read through references.

## At work

- Renaming a block, such as `okta_group.dept_sales` to `okta_group.sales`, deletes the group and creates a new one with a new ID, unless you add a `moved` block ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).

## Next lab

[users](../users/README.md)
