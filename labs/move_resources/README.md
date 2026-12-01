# move_resources

Goal: okta_admins moves into the `okta_group.managed` block and keeps its ID. app_zoom_users leaves Terraform and stays in Okta.

## New words

- [resource address](../../docs/glossary.md#resource-address)
- [moved block](../../docs/glossary.md#moved-block)
- [removed block](../../docs/glossary.md#removed-block)

## You need

- [global_session_policy](../global_session_policy/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf`, `apps.tf` and `policies.tf`.

## What changes

This lab changes what Terraform tracks, not what exists in Okta. Teams reorganize their code over time, and each Okta object must keep its ID through the change.

`groups.tf` keeps the `managed` block and the app_salesforce_users block. The `okta_admins` and `app_zoom_users` blocks leave:

```hcl
resource "okta_group" "managed" {
  for_each = var.groups

  name        = each.key
  description = each.value
}

resource "okta_group" "app_salesforce_users" {
  name        = "app_salesforce_users"
  description = "People assigned the Salesforce app"
}
```

`variables.tf` adds okta_admins to the `groups` default, with the description it already has in Okta:

```hcl
    okta_admins      = "People who administer this Okta org"
```

`moves.tf` is new:

```hcl
moved {
  from = okta_group.okta_admins
  to   = okta_group.managed["okta_admins"]
}

removed {
  from = okta_group.app_zoom_users

  lifecycle {
    destroy = false
  }
}
```

- `moved` tells Terraform that the old address and the new address are the same group. Terraform moves its record and keeps the group ([moved block](https://developer.hashicorp.com/terraform/language/block/moved)).
- `removed` with `destroy = false` tells Terraform to stop tracking app_zoom_users and leave it in Okta ([removed block](https://developer.hashicorp.com/terraform/language/block/removed)).

## Steps

1. **Copy the three files in.** In `test-tenant/`:

   ```
   cp ../labs/move_resources/answer/groups.tf .
   cp ../labs/move_resources/answer/variables.tf .
   cp ../labs/move_resources/answer/moves.tf .
   ls
   ```

   Expected result: `ls` lists `groups.tf`, `moves.tf` and `variables.tf`.

2. **Delete `imports.tf`.** Its target, `okta_group.app_zoom_users`, is gone from the configuration. An import block without its target is an error.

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

   - `okta_group.okta_admins has moved to okta_group.managed["okta_admins"]`
   - `okta_group.app_zoom_users will no longer be managed by Terraform`
   - a summary that starts `Plan: 0 to add, 0 to change, 0 to destroy`

   If you see this instead: a plan that shows `to destroy`, which would delete a group ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)). A file was not copied. Repeat steps 1 and 2. Other errors are in [errors](../../docs/tenant_setup.md#errors).

4. **Apply the change.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: a summary that starts `Apply complete! Resources: 0 added, 0 changed, 0 destroyed`.

5. **Check the new addresses.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.managed["okta_admins"]` is listed. `okta_group.okta_admins` and `okta_group.app_zoom_users` are not.

## Check

In the Admin Console, open **Directory > Groups**. okta_admins and app_zoom_users are both still there, with the same IDs at the end of their page addresses as before.

## What you learned

- A resource address is how Terraform names an object. Changing it without `moved` deletes and recreates the object.
- `moved` renames an address and keeps the Okta object and its ID.
- `removed` with `destroy = false` stops tracking an object and leaves it in Okta.

## At work

- A `moved` block in a module that several folders call stays until every folder has applied it. Removing it early makes a folder that has not applied it delete and recreate the object ([refactoring](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring), [production](../../docs/production.md#keep-moved-blocks-across-folders)).

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[drift](../drift/README.md)
