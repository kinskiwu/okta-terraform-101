# move_resources

Goal: Lab Admins moves into the team groups and keeps its ID. Console Group leaves Terraform and stays in Okta.

## New words

- [resource address](../../docs/glossary.md#resource-address)
- [moved block](../../docs/glossary.md#moved-block)
- [removed block](../../docs/glossary.md#removed-block)

## You need

- [global_session_policy](../global_session_policy/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf`, `apps.tf` and `policies.tf`.

## What changes

Both changes alter what Terraform tracks, not what exists in Okta.

A block is a section of code that starts with a name and is wrapped in braces, `{ }`.

`groups.tf` keeps only the team groups block. The `lab_admins` and `console_group` blocks leave:

```hcl
resource "okta_group" "team" {
  for_each = var.team_groups

  name        = each.value
  description = "Managed by Terraform"
}
```

`variables.tf` adds Lab Admins to the `team_groups` default:

```hcl
    lab_admins  = "Lab Admins"
```

`moves.tf` is new:

```hcl
moved {
  from = okta_group.lab_admins
  to   = okta_group.team["lab_admins"]
}

removed {
  from = okta_group.console_group

  lifecycle {
    destroy = false
  }
}
```

- `moved` tells Terraform that the old address and the new address are the same group. Terraform moves its record and keeps the group ([moved block](https://developer.hashicorp.com/terraform/language/block/moved)).
- `removed` with `destroy = false` tells Terraform to stop tracking Console Group and leave it in Okta ([removed block](https://developer.hashicorp.com/terraform/language/block/removed)).

## Steps

1. **Copy the three files in.** In `test-tenant/`:

   ```
   cp ../labs/move_resources/groups.tf .
   cp ../labs/move_resources/variables.tf .
   cp ../labs/move_resources/moves.tf .
   ls
   ```

   Expected result: `ls` lists `groups.tf`, `moves.tf` and `variables.tf`.

2. **Delete `imports.tf`.** Its target, `okta_group.console_group`, is gone from the configuration. An import block without its target is an error.

   ```
   rm imports.tf
   ls
   ```

   Expected result: `ls` no longer lists `imports.tf`.

3. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result:

   - `okta_group.lab_admins has moved to okta_group.team["lab_admins"]`
   - `okta_group.console_group will no longer be managed by Terraform`
   - a summary that starts `Plan: 0 to add, 0 to change, 0 to destroy`

   A plan that shows `to destroy` means a file was not copied. Repeat steps 1 and 2.

   If you see this instead: `No configuration files`. The terminal is not in `test-tenant/`. See [errors](../../docs/tenant_setup.md#errors).

4. **Apply the change.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: a summary that starts `Apply complete! Resources: 0 added, 0 changed, 0 destroyed`.

5. **Check the new addresses.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.team["lab_admins"]` is listed. `okta_group.lab_admins` and `okta_group.console_group` are not.

## Check

In the Admin Console, open **Directory > Groups**. Lab Admins and Console Group are both still there, with the same IDs in their URLs as before.

## What you learned

- A resource address is how Terraform names an object. Changing it without `moved` deletes and recreates the object.
- `moved` renames an address and keeps the Okta object and its ID.
- `removed` with `destroy = false` stops tracking an object and leaves it in Okta.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[drift](../drift/README.md)
