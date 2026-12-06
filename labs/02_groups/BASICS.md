# Groups

Start here. This page is the lab: do every step.

Goal: four department groups appear in the Admin Console, and an output prints their IDs.

## New words

- [resource](../../docs/glossary.md#resource)
- [state file](../../docs/glossary.md#state-file)
- [output](../../docs/glossary.md#output)

## You need

- [Setup](../01_setup/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

A group is a named set of users. Okta assigns apps and policies to groups.

`groups.tf`: four department groups, below the file's first line, a comment that lists the labs that fill the file. The first one, dept_it:

```hcl
resource "okta_group" "dept_it" {
  name        = "dept_it"
  description = "IT department members"
}
```

The whole `resource` section is a [block](../../docs/glossary.md#block). Each `name = value` line inside its braces is an [argument](../../docs/glossary.md#argument).

`okta_group` is the resource type. `dept_it` is the name Terraform uses for it. `name` is the name Okta shows. For every group in these labs, the two names are the same. That is this course's convention, not an Okta rule.

| Argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name |
| `description` | no | Description |

See [`okta_group`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group.md) for every argument.

Later, step 7 adds the other three groups, dept_engineering, dept_sales and dept_marketing, and an output in `outputs.tf` that prints each group's ID.

## Steps

1. **Write dept_it.** In a text editor, open `test-tenant/groups.tf`. Below its first line, type the dept_it block from What to build.

   Expected result: `groups.tf` holds its first line, a blank line and the dept_it block.

2. **Format the files.** In `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: no output, or `groups.tf` if `fmt` changed its layout.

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

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.` with `okta_group.dept_it will be created`. [Read a plan before you apply](../../docs/concepts.md#read-a-plan-before-you-apply) explains the symbols.

   With no state yet, this `plan` does not sign in to your tenant, so a clean plan does not yet prove your credentials work. Step 5 does.

5. **Create the group.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

   This is the first time Terraform signs in to your tenant.

   If you see this instead: an error such as `invalid private key`, `invalid_client` or a 403. See [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

6. **List what Terraform manages, and show the group.**

   ```
   terraform state list
   terraform state show okta_group.dept_it
   ```

   Expected result: `state list` prints `okta_group.dept_it`. `state show` prints the group's `id`, `name` and `description`, and two attributes this lab does not set, `custom_profile_attributes` and `skip_users`, which you can ignore. To see that ID in the Admin Console, open **Directory > Groups > dept_it**: the last part of the page URL is the same `id`.

   `apply` wrote `terraform.tfstate`, the state file: Terraform's record of which Okta object each resource is. Without it, Terraform would create the group again. The provider version comes from the [lock file](../../docs/glossary.md#lock-file), as in [Setup](../01_setup/BASICS.md) step 7.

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

   In `outputs.tf`, below its first line, add an output that prints each department group's ID:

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

   `okta_group.dept_engineering.id` reads the ID Okta gave that group. Then run:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed.

   Short on time or stuck? Copy the answers instead, from `test-tenant/`, then run `terraform fmt`. Each copy replaces the whole file, dept_it included:

   ```
   cp ../labs/02_groups/answer/groups.tf .
   cp ../labs/02_groups/answer/outputs.tf .
   ```

8. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The new groups are `okta_group.dept_engineering`, `okta_group.dept_sales` and `okta_group.dept_marketing`. dept_it is not in the plan, because state already records it and nothing about it changed: a resource with no change gets no line. `Changes to Outputs:` lists `dept_group_ids`.

9. **Create the groups.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `dept_group_ids` with four IDs.

10. **Print the output again.**

    ```
    terraform output dept_group_ids
    ```

    Expected result: the same four names and IDs, as a map in braces with one line per group, such as `"dept_it" = "00g..."`.

## Check

In the Admin Console, open **Directory > Groups**. dept_it is listed with the description IT department members, next to dept_engineering, dept_sales and dept_marketing.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A resource block describes one Okta object.
- `fmt` and `validate` catch layout and syntax mistakes. `plan` previews the change. `apply` makes it.
- The state file maps each resource to its Okta object.

## At work

- Read every plan for `-` and `-/+` before you type `yes`. A destroy or replacement you did not expect is a reason to stop ([read a plan](../../docs/concepts.md#read-a-plan-before-you-apply)).
- Renaming a block deletes the group and creates a new one with a new ID, unless you add a `moved` block ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).

## Next lab

[Change and delete](../03_change_and_delete/BASICS.md)
