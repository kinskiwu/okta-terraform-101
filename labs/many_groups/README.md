# many_groups

Goal: one block with `for_each` creates three department groups. An output prints their IDs.

## New words

- [variable](../../docs/glossary.md#variable)
- [for_each](../../docs/glossary.md#for_each)
- [output](../../docs/glossary.md#output)

## You need

- [first_group](../first_group/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf` from first_group.

## What changes

`variables.tf` gets your first variable of your own, `groups`, below the credential variables. Its default lists one group per department. Each key is the group's name in Okta, and each value says what the group is for:

```hcl
variable "groups" {
  description = "Groups to create: key is the group name in Okta, value is what the group is for"
  type        = map(string)
  default = {
    dept_engineering = "Engineering department members"
    dept_sales       = "Sales department members"
    dept_support     = "Support department members"
  }
}
```

`groups.tf` keeps `okta_group.okta_admins` as it is and adds one block that makes a group per entry:

```hcl
resource "okta_group" "managed" {
  for_each = var.groups

  name        = each.key
  description = each.value
}
```

`each.key` is the entry's key, the group name. `each.value` is its value, the description. Removing or renaming a key deletes that group in Okta; see [what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object).

`outputs.tf` is new and prints each group's ID:

```hcl
output "managed_group_ids" {
  description = "Okta ID of each group in the groups variable"
  value       = { for name, group in okta_group.managed : name => group.id }
}
```

## Steps

1. **Copy the three files in.** In `test-tenant/`:

   ```
   cp ../labs/many_groups/answer/groups.tf .
   cp ../labs/many_groups/answer/variables.tf .
   cp ../labs/many_groups/answer/outputs.tf .
   ls
   ```

   Expected result: `ls` lists `groups.tf`, `outputs.tf` and `variables.tf`.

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

## What you learned

- A variable holds data.
- `for_each` makes one resource per entry. Each resource's address ends in its key.
- Adding to a file leaves existing resources untouched.
- An output prints values Terraform learned from Okta.

## At work

- Renaming a map key deletes the group and creates a new one with a new ID, unless you add a `moved` block ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[users](../users/README.md)
