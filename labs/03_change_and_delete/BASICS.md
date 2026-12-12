# Change and delete

Do every step.

Goal: you change, replace and delete a group and read each plan symbol, and practice_users is ready for extra practice.

## New words

- [destroy](../../docs/glossary.md#destroy)
- [replace](../../docs/glossary.md#replace)

## You need

- [Groups](../02_groups/BASICS.md) done.

## What to build

A teardown never deletes practice_users: it lives in `groups.tf`, not `practice.tf`.

## Steps

1. **Add practice_users, name only.** In `test-tenant/groups.tf`, add this block after dept_marketing:

   ```hcl
   resource "okta_group" "practice_users" {
     name = "practice_users"
   }
   ```

   Then run:

   ```
   terraform fmt
   ```

2. **Create it (`+`).**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.` The `okta_group.practice_users` line is marked `+`.

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

3. **Change it (`~`).** Add a description, so the block reads:

   ```hcl
   resource "okta_group" "practice_users" {
     name        = "practice_users"
     description = "Empty group that extra practice objects are scoped to"
   }
   ```

   Stuck? Copy the answer:

   ```
   cp ../labs/03_change_and_delete/answer/groups.tf .
   ```

   Then run:

   ```
   terraform plan
   ```

   Expected result:

   - `okta_group.practice_users will be updated in-place`
   - `+ description = "Empty group that extra practice objects are scoped to"` inside it
   - `Plan: 0 to add, 1 to change, 0 to destroy.`

   A `+` inside a `~` block adds an argument that had no value. The group is still updated in place.

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.`

   **Note the ID.** In the Admin Console, open **Directory > Groups > practice_users**. The ID is the last part of the page URL. Step 5 compares it with the new one.

4. **Preview a replacement (`-/+`).**

   ```
   terraform plan "-replace=okta_group.practice_users"
   ```

   Expected result: `okta_group.practice_users will be replaced, as requested`, marked `-/+`, and `Plan: 1 to add, 0 to change, 1 to destroy.`

   Keep the quotes: PowerShell needs them. `-replace` asks for a new object in place of the old one.

5. **Replace it.**

   ```
   terraform apply "-replace=okta_group.practice_users"
   ```

   Expected result: `Apply complete! Resources: 1 added, 0 changed, 1 destroyed.`

   Check the ID of practice_users again, as in step 3. It is different.

6. **Check the plan is clean.**

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

7. **Practice the teardown: create a throwaway group.** In `test-tenant/practice.tf`, below its first line, add:

   ```hcl
   resource "okta_group" "practice_teardown" {
     name        = "practice_teardown"
     description = "Throwaway group that the teardown step deletes"
   }
   ```

   Then run:

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.`

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

8. **Delete it (`-`).** In `practice.tf`, delete every line below the first line. Then run:

   ```
   terraform plan
   ```

   Expected result: `okta_group.practice_teardown will be destroyed`, with `(because okta_group.practice_teardown is not in configuration)`, and `Plan: 0 to add, 0 to change, 1 to destroy.`

   If you see this instead: a destroy of any other address, `okta_group.practice_users` included.

   **Stop. Do not type `yes`.**

   Restore the lines you deleted.

9. **Apply the teardown.**

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 0 added, 0 changed, 1 destroyed.`

## Check

In the Admin Console, open **Directory > Groups**. practice_users is listed with 0 people and its description. practice_teardown is gone.

## What you learned

- Read `~`, `-/+` and `-` in a plan before you apply ([read a plan](../../docs/concepts.md#read-a-plan-before-you-apply)).

## At work

- `-replace` is the tool for an object that is broken in Okta but correct in code ([replace](../../docs/glossary.md#replace)).

## Next lab

[People](../04_people/BASICS.md)
