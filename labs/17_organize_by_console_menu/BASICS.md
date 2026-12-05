# Organize by console menu

Start here. This lab is optional. This page is the lab: do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: the Directory groups, group rule and group attribute move into a `directory/` folder, a module, and `plan` shows only moves.

## New words

- [module](../../docs/glossary.md#module)
- [output](../../docs/glossary.md#output)

## You need

- [Department groups](../16_department_groups/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

A module is a folder of `.tf` files that the root folder, `test-tenant/`, calls with a `module` block. Blocks outside the module read its values only through its outputs, as `module.directory.<output>`. Moving a block into a module changes its address, so `moved` blocks carry each object across without touching Okta.

The first line of each file in `test-tenant/` names its Admin Console menu. That line tells you the folder: `groups.tf`, `group_rules.tf` and `profile_editor.tf` name Directory > Groups or Directory > Profile Editor, so they move into `directory/` and keep their names.

`users.tf` and practice_users stay in the root folder: extra practice answers name `okta_user.alex_rivera`, `okta_user.sam_patel`, `okta_user.jordan_lee` and `okta_group.practice_users`, so those addresses never change.

| Folder | Admin Console menu | Files |
|---|---|---|
| `test-tenant/directory/` | Directory > Groups, Directory > Groups > Rules, Directory > Profile Editor | `groups.tf`, `group_rules.tf`, `profile_editor.tf`, `versions.tf`, `outputs.tf` |
| `test-tenant/` | Directory > People, Applications, Security, Customizations | `main.tf` (the module block and practice_users), `users.tf`, `apps.tf`, `policies.tf`, `networks.tf`, `api.tf`, `identity_providers.tf`, `brands.tf`, and `providers.tf`, `variables.tf`, `outputs.tf`, `practice.tf` |

## Steps

1. **Move practice_users within the root folder.** In a text editor, cut the `okta_group.practice_users` block from `test-tenant/groups.tf` and paste it into `main.tf`, below the first line. Then run:

   ```
   terraform plan
   ```

   Expected result: `No changes.` Which file a block sits in does not matter inside one folder.

2. **Make the folder and move three files.** These commands work in Terminal and in PowerShell:

   ```
   mkdir directory
   mv groups.tf directory/groups.tf
   mv group_rules.tf directory/group_rules.tf
   mv profile_editor.tf directory/profile_editor.tf
   ```

   Each file keeps its name; only its folder changes. In each moved file, delete the first comment line and the blank line after it: the folder now names the menu.

3. **Write `directory/versions.tf` and `directory/outputs.tf`.** Create both files in `directory/`.

   `versions.tf`: a module names the providers it uses. Without it, Terraform looks for `hashicorp/okta`, which does not exist.

   ```hcl
   # A module names the providers it uses. Only the root folder signs in.
   terraform {
     required_providers {
       okta = {
         source = "okta/okta"
       }
     }
   }
   ```

   `outputs.tf`: the two values that root blocks still need from the module.

   ```hcl
   output "dept_group_ids" {
     description = "Okta ID of each department group"
     value = {
       dept_it          = okta_group.departments["dept_it"].id
       dept_engineering = okta_group.departments["dept_engineering"].id
       dept_sales       = okta_group.departments["dept_sales"].id
       dept_growth      = okta_group.departments["dept_growth"].id
     }
   }

   output "app_salesforce_users_id" {
     description = "Okta ID of the app_salesforce_users group"
     value       = okta_group.app_salesforce_users.id
   }
   ```

4. **Connect the module.** In the root folder:

   - `main.tf`: above practice_users, add:

     ```hcl
     module "directory" {
       source = "./directory"
     }
     ```

     Change practice_users' `depends_on` to `[module.directory]`. The schema property now sits inside the module, where a root block can't name it, and `depends_on` on a module waits for everything in it.
   - `outputs.tf`: `dept_group_ids` gets `value = module.directory.dept_group_ids`.
   - `apps.tf`: the assignment's group gets `id = module.directory.app_salesforce_users_id`.
   - `policies.tf`: the first rule gets `groups_included = [module.directory.dept_group_ids["dept_engineering"]]`, the second `groups_included = [module.directory.dept_group_ids["dept_sales"]]`.

5. **Write `moves.tf`.** In `test-tenant/`, create `moves.tf` with four `moved` blocks. The first moves all four department groups at once:

   ```hcl
   moved {
     from = okta_group.departments
     to   = module.directory.okta_group.departments
   }
   ```

   Write the same for `okta_group.app_salesforce_users`, `okta_group_rule.dept_engineering_rule` and `okta_group_schema_property.managed_by_terraform`, each to the same address under `module.directory.`.

   Then, in `test-tenant/`:

   ```
   terraform fmt -recursive
   ```

   `-recursive` formats the files in `directory/` too. Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answers instead. Run `mkdir directory` first if you skipped step 2:

   ```
   cp ../labs/17_organize_by_console_menu/answer/directory/*.tf directory/
   cp ../labs/17_organize_by_console_menu/answer/main.tf .
   cp ../labs/17_organize_by_console_menu/answer/outputs.tf .
   cp ../labs/17_organize_by_console_menu/answer/apps.tf .
   cp ../labs/17_organize_by_console_menu/answer/policies.tf .
   cp ../labs/17_organize_by_console_menu/answer/moves.tf .
   ```

   Then, if `groups.tf`, `group_rules.tf` and `profile_editor.tf` are still in the root folder, delete them there. A copy in both folders declares each block twice:

   ```
   rm groups.tf
   rm group_rules.tf
   rm profile_editor.tf
   ```

6. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Error: Module not installed`. Terraform has not recorded the new module yet; the next step does.

7. **Record the module.**

   ```
   terraform init
   ```

   Expected result: `Terraform has been successfully initialized!`

8. **Preview the change again.**

   ```
   terraform plan
   ```

   Expected result: seven `has moved to module.directory...` lines (the four department groups, app_salesforce_users, the rule and the attribute) and `Plan: 0 to add, 0 to change, 0 to destroy.`

   If you see this instead: anything `to destroy`. A `moved` block is missing. Do not apply. Check `moves.tf` against step 5.

9. **Record the moves.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 0 changed, 0 destroyed.`

10. **Delete `moves.tf`.**

    ```
    rm moves.tf
    terraform plan
    ```

    Expected result: `No changes.`

## Check

The Admin Console shows no change. Run `terraform state list`:

- `module.directory.okta_group.departments["dept_it"]` and the other three department groups, `module.directory.okta_group.app_salesforce_users`, `module.directory.okta_group_rule.dept_engineering_rule` and `module.directory.okta_group_schema_property.managed_by_terraform`.
- `okta_group.practice_users` and the three `okta_user` addresses, unchanged.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A module is a folder Terraform calls with a `module` block.
- Objects outside a module read its values only through its outputs.
- `moved` blocks carry objects into a module without touching Okta.

## At work

- Shared modules let several tenants use the same code ([modules](https://developer.hashicorp.com/terraform/language/modules), [Okta: organize your configuration](https://developer.okta.com/docs/guides/terraform-organize-configuration/main/)).
- In code that several environments share, keep a `moved` block until every environment has applied it ([environments](../../docs/production.md#environments)).

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has the same move for Applications, Security and Customizations. Skip it if you like.

## Next lab

You have finished the labs. See [When you're done](../../README.md#when-youre-done).
