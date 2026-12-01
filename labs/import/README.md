# import

Goal: a group made by hand in the Admin Console comes under Terraform, and `plan` then shows no changes.

## New words

- [import block](../../docs/glossary.md#import-block)
- [generated config](../../docs/glossary.md#generated-config)

## You need

- [group_rules](../group_rules/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf` and `group_rules.tf`.

## What to build

`imports.tf` is new: uncomment its `import` block and paste in the group ID. It tells Terraform which existing Okta object a resource address should take over.

`groups.tf` gets a block for that group at the end, tidied from the block Terraform writes for you in step 3.

## Steps

1. **Create the group by hand.** In the Admin Console, open **Directory > Groups** and click **Add group**. Name it `app_zoom_users`, leave the description empty, and save.

   Expected result: the group's page opens. Its URL ends in the group ID, which starts with `00g`.

2. **Open the `imports.tf` starter.** In `test-tenant/`:

   ```
   cp ../labs/import/imports.tf .
   ```

   Open `imports.tf` in a text editor and write the code at the TODO: remove the `#` marks and replace `paste-group-id-here` with the group ID. Keep the quotes.

   Short on time or stuck? Copy the answer instead: `cp ../labs/import/answer/imports.tf .`, then paste the group ID the same way.

   Expected result: `imports.tf` reads `id = "00g..."`, with your group ID inside the quotes.

   Delete each TODO comment once its code is written, then run `terraform fmt`.

3. **Let Terraform write the block for you.** The file name must not exist yet.

   ```
   terraform plan -generate-config-out=generated.tf
   ```

   Expected result: `Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.` and a new file, `generated.tf`.

   If you see this instead: `Cannot import non-existent remote object`. The ID in `imports.tf` is wrong. Copy it from the group's URL again. Other errors are in [errors](../../docs/tenant_setup.md#errors).

4. **Read `generated.tf`.** Open it in a text editor.

   Expected result: `generated.tf` holds one `okta_group` block named `app_zoom_users` with `name = "app_zoom_users"`, plus attributes set to `null`. `null` means the argument is left out, so its default applies ([types and values](https://developer.hashicorp.com/terraform/language/expressions/types)). The tidied block keeps only `name`.

5. **Open the `groups.tf` starter, paste in the block, and delete `generated.tf`.** Keeping both declares the group twice.

   ```
   cp ../labs/import/groups.tf .
   ```

   The copy replaces your version of that file. Open it in a text editor. At the TODO, paste the block from `generated.tf` and delete every line set to `null`. Then:

   ```
   rm generated.tf
   ls
   ```

   Short on time or stuck? Copy the answer instead: `cp ../labs/import/answer/groups.tf .`

   Expected result: `ls` lists `imports.tf` and no `generated.tf`.

   Delete each TODO comment once its code is written, then run `terraform fmt`.

6. **Preview until only the import is left.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.` If the plan also shows a change, the block differs from the group in Okta. Edit `groups.tf` to match, then run `plan` again. If you skip the edit, the next `apply` changes the group in Okta to match the block.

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

These labs do not import policy rules. A rule's ID is not in the Admin Console URL. The URL shows the policy's ID instead.

## Check

In the Admin Console, open **Directory > Groups > app_zoom_users**. The group is unchanged, with the same ID as in `imports.tf`. `terraform state list` now includes `okta_group.app_zoom_users`.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- An `import` block brings an existing object under Terraform without recreating it.
- `-generate-config-out` drafts the resource block. You paste the tidied block into `groups.tf` and delete the draft.
- Run `plan` until it shows only the import, before you `apply`.

## At work

- Use `import` and `removed` blocks rather than the `terraform import` and `terraform state rm` commands. Blocks go through a plan that someone can review ([state rm](https://developer.hashicorp.com/terraform/cli/commands/state/rm)).
- `-generate-config-out` is experimental, so treat its file as a draft ([generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration)). Importing a whole tenant is in [production](../../docs/production.md#adopt-an-existing-tenant).

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[app](../app/README.md)
