# Import

Do every step.

Goal: a group made by hand in the Admin Console comes under Terraform, and `plan` then shows no changes.

## New words

- [import block](../../docs/glossary.md#import-block)
- [generated config](../../docs/glossary.md#generated-config)

## You need

- [Group attribute](../05_group_attribute/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

`imports.tf` (new) holds an `import` block with the group's ID. The block tells Terraform which existing Okta object a resource block should take over:

```hcl
import {
  to = okta_group.app_zoom_users
  id = "paste-group-id-here"
}
```

`groups.tf` gets a block for that group at the end, tidied from the block Terraform writes in step 3.

## Steps

1. **Create the group by hand.** In the Admin Console, open **Directory > Groups**. Click **Add group**. Name it `app_zoom_users`. Leave the description empty. Click **Save**.

   Expected result: `app_zoom_users` is in the group list.

   Click it. The page URL ends in the group ID, which starts with `00g`.

2. **Write `imports.tf`.** In a text editor, create `imports.tf` in `test-tenant/` with the block from What to build. Replace `paste-group-id-here` with the group ID, and keep the quotes. Then run `terraform fmt`.

   Expected result: `imports.tf` reads `id = "00g..."`, with your group ID inside the quotes.

   Short on time or stuck? Copy the answer instead, then paste the group ID the same way:

   ```
   cp ../labs/06_import/answer/imports.tf .
   ```

3. **Let Terraform write the block for you.** The file name must not exist yet. The quotes keep PowerShell from splitting the argument at the dot.

   ```
   terraform plan "-generate-config-out=generated.tf"
   ```

   Expected result: `Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.`, and a new file, `generated.tf`.

   If you see this instead: `Cannot import non-existent remote object`. The ID in `imports.tf` is wrong. Copy it from the group's URL again.

   For sign-in errors, see [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

4. **Read `generated.tf`.** Open it in a text editor.

   Expected result: one `okta_group` block named `app_zoom_users` with `name = "app_zoom_users"`, plus `description = null` and `custom_profile_attributes = jsonencode({})`.

   `null` means the argument is left out. Its default applies ([types and values](https://developer.hashicorp.com/terraform/language/expressions/types)).

5. **Paste the block into `groups.tf`, and delete `generated.tf`.**

   - Open `groups.tf` in a text editor. At the end, paste the `resource` block from `generated.tf`, without the `# __generated__` comment lines above it.
   - Inside its braces, delete every line except `name = "app_zoom_users"`, so the block reads:

     ```hcl
     resource "okta_group" "app_zoom_users" {
       name = "app_zoom_users"
     }
     ```

     The deleted lines held only empty values, the same as the group has in Okta. Leaving them out changes nothing. Step 6 confirms it.

   - Run `terraform fmt`.
   - Delete `generated.tf`, and list the files:

     ```
     rm generated.tf
     ls
     ```

     Keeping both declares the group twice.

   Expected result: `ls` lists `imports.tf` and no `generated.tf`.

   Short on time or stuck? Copy the answer instead:

   ```
   cp ../labs/06_import/answer/groups.tf .
   ```

   This group gets no Managed by Terraform attribute, because [Move and remove](../07_move_and_remove/BASICS.md) stops managing it.

6. **Preview until only the import is left.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.`, with no line marked `~`.

   If you see this instead: `1 to change`.

   - The `~` line names an argument in the app_zoom_users block that differs from the group in Okta.
   - Change that line in `groups.tf` to the value Okta has, or delete it if the group has none.
   - Run `plan` again.
   - **Without the fix, `apply` changes the group in Okta to match the block.**

7. **Import the group.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 imported, 0 added, 0 changed, 0 destroyed.`

8. **Confirm Terraform and Okta agree.**

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

9. **Delete `imports.tf`.** An import block's job is done once applied.

   ```
   rm imports.tf
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

## Check

In the Admin Console, open **Directory > Groups > app_zoom_users**. The group is unchanged, with the same ID as in step 1. `terraform state list` now includes `okta_group.app_zoom_users`.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- An `import` block brings an existing object under Terraform without recreating it.
- `-generate-config-out` drafts the resource block.
- Run `plan` until it shows only the import, before you `apply`.

## At work

- Use `import` blocks rather than the `terraform import` command, so each import shows in a plan someone can review ([terraform import](https://developer.hashicorp.com/terraform/cli/commands/import)).
- `-generate-config-out` is experimental, so treat its file as a draft ([generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration)). Importing a whole tenant is in [production](../../docs/production.md#adopt-an-existing-tenant).

## Next lab

[Move and remove](../07_move_and_remove/BASICS.md)
