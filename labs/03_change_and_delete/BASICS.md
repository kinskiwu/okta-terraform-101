# Change and delete

Do every step.

Goal: you change, replace and delete a group and read each plan symbol, and practice_users is ready for extra practice.

## New words

- [destroy](../../docs/glossary.md#destroy)
- [replace](../../docs/glossary.md#replace)

## You need

- [Groups](../02_groups/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

You create practice_users in `groups.tf`, change it and replace it. Then you create and delete a throwaway group in `practice.tf`.

- practice_users is an empty group that every extra practice exercise is scoped to.
- A teardown never deletes it: it lives in `groups.tf`, not `practice.tf`.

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

   Expected result: no output, or the names of the files `fmt` changed, such as `groups.tf`.

2. **Create it (`+`).**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.` The `okta_group.practice_users` line is marked `+`.

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

3. **Change it (`~`).** Add a description, so the block reads:

   ```hcl
   resource "okta_group" "practice_users" {
     name        = "practice_users"
     description = "Empty group that extra practice objects are scoped to"
   }
   ```

   Short on time or stuck? Copy the answer instead:

   ```
   cp ../labs/03_change_and_delete/answer/groups.tf .
   ```

   It replaces the whole `groups.tf`.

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

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.`

   **Note the ID.** In the Admin Console, open **Directory > Groups > practice_users**. The ID is the last part of the page URL. Step 5 compares it with the new one.

4. **Preview a replacement (`-/+`).** Keep the quotes: they stop PowerShell splitting the argument at the dot, and other terminals accept them.

   ```
   terraform plan "-replace=okta_group.practice_users"
   ```

   Expected result: `okta_group.practice_users will be replaced, as requested`, marked `-/+`, and `Plan: 1 to add, 0 to change, 1 to destroy.`

   `-replace` asks for a new object in place of the old one. At work, the same `-/+` appears when you change an argument that forces replacement ([read a plan](../../docs/concepts.md#read-a-plan-before-you-apply)).

5. **Replace it.**

   ```
   terraform apply "-replace=okta_group.practice_users"
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 1 destroyed.`

   Open **Directory > Groups > practice_users** again. The last part of the page URL is a different ID from the one you noted in step 3.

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

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

8. **Delete it (`-`).** In `practice.tf`, delete every line below the first line. Then run:

   ```
   terraform plan
   ```

   Expected result: `okta_group.practice_teardown will be destroyed`, with `(because okta_group.practice_teardown is not in configuration)`, and `Plan: 0 to add, 0 to change, 1 to destroy.`

   Check that the plan destroys exactly one address, `okta_group.practice_teardown`.

   If you see this instead: a destroy of any other address, `okta_group.practice_users` included.

   **Stop. Do not type `yes`.**

   Restore the lines you deleted.

   Deleting a block tells Terraform the object should not exist. This time you expect the destroy.

9. **Apply the teardown.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 0 changed, 1 destroyed.`

   Every extra practice page tears an exercise down this way.

## Check

In the Admin Console, open **Directory > Groups**. practice_users is listed with 0 people and the description Empty group that extra practice objects are scoped to. practice_teardown is gone.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- `~` changes an object in place, and it keeps its ID.
- `-/+` replaces an object: Okta gets a new one with a new ID.
- Deleting a block destroys its object. That is how a `practice.tf` teardown works.

## At work

- Before you type `yes`, find the cause of any destroy or replacement you did not expect ([read a plan](../../docs/concepts.md#read-a-plan-before-you-apply)).
- `-replace` is the tool for an object that is broken in Okta but correct in code ([plan](https://developer.hashicorp.com/terraform/cli/commands/plan)).

## Next lab

[People](../04_people/BASICS.md)
