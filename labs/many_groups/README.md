# many_groups

Goal: one block with `for_each` creates three team groups. An output prints their IDs.

## New words

- [variable](../../docs/glossary.md#variable)
- [for_each](../../docs/glossary.md#for_each)
- [output](../../docs/glossary.md#output)

## You need

- [first_group](../first_group/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf` from first_group.

## What changes

`variables.tf` gets your first variable of your own, `team_groups`, below the credential variables. Its default lists the teams:

```hcl
variable "team_groups" {
  description = "Team groups to create: key used in Terraform, value is the group name in Okta"
  type        = map(string)
  default = {
    engineering = "Engineering"
    sales       = "Sales"
    support     = "Support"
  }
}
```

`groups.tf` keeps `okta_group.lab_admins` as it is and adds one block that makes a group per entry:

```hcl
resource "okta_group" "team" {
  for_each = var.team_groups

  name        = each.value
  description = "Managed by Terraform"
}
```

`outputs.tf` is new and prints each team group's ID:

```hcl
output "team_group_ids" {
  description = "Okta ID of each team group"
  value       = { for key, group in okta_group.team : key => group.id }
}
```

## Steps

1. **Copy the three files in.** In `test-tenant/`:

   ```
   cp ../labs/many_groups/groups.tf .
   cp ../labs/many_groups/variables.tf .
   cp ../labs/many_groups/outputs.tf .
   ls
   ```

   Expected result: `ls` lists `groups.tf`, `outputs.tf` and `variables.tf`.

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The new addresses are `okta_group.team["engineering"]`, `okta_group.team["sales"]` and `okta_group.team["support"]`. Lab Admins is not in the plan.

   If you see this instead: `No configuration files`. The terminal is not in `test-tenant/`. See [errors](../../docs/tenant_setup.md#errors).

3. **Create the groups.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `team_group_ids` with three IDs.

4. **Print the output again.**

   ```
   terraform output team_group_ids
   ```

   Expected result: the same three keys and IDs.

## Check

In the Admin Console, open **Directory > Groups**. Engineering, Sales and Support are listed next to Lab Admins.

## What you learned

- A variable holds data.
- `for_each` makes one resource per entry. Each resource's address ends in its key.
- Adding to a file leaves existing resources untouched.
- An output prints values Terraform learned from Okta.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[users](../users/README.md)
