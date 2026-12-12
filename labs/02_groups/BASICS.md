# Groups

Do every step.

Goal: four department groups appear in the Admin Console, and an output prints their IDs.

## New words

- [resource](../../docs/glossary.md#resource)
- [state file](../../docs/glossary.md#state-file)
- [output](../../docs/glossary.md#output)

## You need

- [Setup](../01_setup/BASICS.md) done.

## What to build

A group is a named set of users. Okta assigns apps and policies to groups.

`groups.tf` holds four department groups, below its first-line comment. The first is dept_it:

```hcl
resource "okta_group" "dept_it" {
  name        = "dept_it"
  description = "IT department members"
}
```

The whole `resource` section is a [block](../../docs/glossary.md#block). Each `name = value` line inside its braces is an [argument](../../docs/glossary.md#argument).

`okta_group` is the resource type. `dept_it` is Terraform's name for the group, and `name` is the name Okta shows. For every group in these labs, the two names match by course convention, not an Okta rule.

| Argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name |
| `description` | no | Description |

See [`okta_group`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group.md) for every argument.

## Steps

1. **Write dept_it.** In a text editor, open `test-tenant/groups.tf`. Below its first line, type the dept_it block from What to build.

   Expected result: `groups.tf` holds its first line, a blank line and the dept_it block.

2. **Format the files.** In `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed, such as `groups.tf`.

   If you see this instead: `Invalid multi-line string`, `Unclosed configuration block` or `Invalid character`. A quote or brace is missing or extra. Compare the block with What to build.

3. **Check the configuration.**

   ```
   terraform validate
   ```

   Expected result: `Success! The configuration is valid.`

4. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.` with `okta_group.dept_it will be created`.

   This `plan` does not sign in to your tenant, so a clean plan does not yet prove your credentials work.

5. **Create the group.** Terraform signs in to your tenant for the first time.

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

   If you see this instead: a sign-in error. See [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

6. **List what Terraform manages, and show the group.**

   ```
   terraform state list
   terraform state show okta_group.dept_it
   ```

   Expected result:

   - `state list` prints `okta_group.dept_it`.
   - `state show` prints the group's `id`, `name` and `description`, plus `custom_profile_attributes` and `skip_users`, which this lab does not set.

   `apply` wrote `terraform.tfstate`, the state file: Terraform's record of which Okta object each resource is. Without it, Terraform would create the group again.

7. **Write three more groups and the output.** In `groups.tf`, keep dept_it as it is and add three blocks below it:

   ```hcl
   resource "okta_group" "dept_engineering" {
     name        = "dept_engineering"
     description = "Engineering department members"
   }

   resource "okta_group" "dept_sales" {
     name        = "dept_sales"
     description = "Sales department members"
   }

   resource "okta_group" "dept_marketing" {
     name        = "dept_marketing"
     description = "Marketing department members"
   }
   ```

   In `outputs.tf`, below its first line, add an output that prints each group's ID (`okta_group.dept_engineering.id` is the ID Okta gave that group):

   ```hcl
   output "dept_group_ids" {
     description = "Okta ID of each department group"
     value = {
       dept_it          = okta_group.dept_it.id
       dept_engineering = okta_group.dept_engineering.id
       dept_sales       = okta_group.dept_sales.id
       dept_marketing   = okta_group.dept_marketing.id
     }
   }
   ```

   Then run:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed.

   Stuck? Copy the answers. Run them from `test-tenant/`.

   ```
   cp ../labs/02_groups/answer/groups.tf .
   cp ../labs/02_groups/answer/outputs.tf .
   ```

8. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The new groups are `okta_group.dept_engineering`, `okta_group.dept_sales` and `okta_group.dept_marketing`. `Changes to Outputs:` lists `dept_group_ids`.

   dept_it is not in the plan: nothing about it changed.

9. **Create the groups.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `dept_group_ids` with four IDs.

10. **Print the output again.**

    ```
    terraform output dept_group_ids
    ```

    Expected result: the four IDs from step 9, one `"dept_it" = "00g..."` line per group.

## Check

- In the Admin Console, open **Directory > Groups**. dept_it is listed with the description IT department members, next to dept_engineering, dept_sales and dept_marketing.

## What you learned

- A resource block describes one Okta object.
- `validate` checks the configuration, `plan` previews the change and `apply` makes it.

## At work

- A destroy or replacement you did not expect is a reason to stop ([read a plan](../../docs/concepts.md#read-a-plan-before-you-apply)).

## Next lab

[Change and delete](../03_change_and_delete/BASICS.md)
