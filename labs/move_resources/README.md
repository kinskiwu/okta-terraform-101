# move_resources

Goal: dept_support is renamed dept_customer_support and keeps its ID. app_zoom_users leaves Terraform and stays in Okta.

## New words

- [resource address](../../docs/glossary.md#resource-address)
- [moved block](../../docs/glossary.md#moved-block)
- [removed block](../../docs/glossary.md#removed-block)

## You need

- [global_session_policy](../global_session_policy/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `imports.tf`, `apps.tf` and `policies.tf`.

## What to build

This lab changes what Terraform tracks, and renames one group, without deleting anything in Okta. Teams rename groups and reorganize their code over time, and each Okta object must keep its ID through the change.

The support team is now called Customer Support.

`groups.tf`: rename the dept_support block to `dept_customer_support`, with name `dept_customer_support` and description `Customer Support department members`. Delete the `app_zoom_users` block.

`outputs.tf`: change `dept_support` to `dept_customer_support` in `dept_group_ids`.

`moves.tf` (new): add a `moved` block from `okta_group.dept_support` to `okta_group.dept_customer_support`, and a `removed` block for app_zoom_users.

- `moved` tells Terraform that the old address and the new address are the same group. Terraform moves its record and keeps the group ([moved block](https://developer.hashicorp.com/terraform/language/block/moved)). The new `name` and `description` then update that same group in place.
- `removed` with `destroy = false` tells Terraform to stop tracking app_zoom_users and leave it in Okta ([removed block](https://developer.hashicorp.com/terraform/language/block/removed)).

## Steps

1. **Open the starters.** In `test-tenant/`, copy them in, open each file in a text editor and write the code at each TODO. Delete each TODO comment once its code is written, then run `terraform fmt`. The copies of `groups.tf` and `outputs.tf` replace your versions of those files. `moves.tf` is new.

   ```
   cp ../labs/move_resources/groups.tf .
   cp ../labs/move_resources/outputs.tf .
   cp ../labs/move_resources/moves.tf .
   ```

   Short on time or stuck? Copy the answers instead:

   ```bash
   cp ../labs/move_resources/answer/groups.tf .
   cp ../labs/move_resources/answer/outputs.tf .
   cp ../labs/move_resources/answer/moves.tf .
   ```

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

   - `okta_group.dept_customer_support` will be updated in place, with the note `(moved from okta_group.dept_support)`. Its `name` and `description` change.
   - `okta_group.app_zoom_users will no longer be managed by Terraform`
   - a summary that starts `Plan: 0 to add, 1 to change, 0 to destroy`

   If you see this instead: a plan that shows `to destroy`, which would delete a group ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)). A TODO is unfinished, or a file is missing. Finish the TODO, or copy the missing starter from step 1. Other errors are in [errors](../../docs/tenant_setup.md#errors).

4. **Apply the change.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: a summary that starts `Apply complete! Resources: 0 added, 1 changed, 0 destroyed`.

5. **Check the new addresses.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.dept_customer_support` is listed. `okta_group.dept_support` and `okta_group.app_zoom_users` are not.

## Check

In the Admin Console, open **Directory > Groups**. dept_customer_support is listed where dept_support was, and app_zoom_users is still there. Both have the same IDs at the end of their page addresses as before.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A resource address is how Terraform names an object. Changing it without `moved` deletes and recreates the object.
- `moved` renames an address and keeps the Okta object and its ID. A changed `name` then updates the object in place.
- `removed` with `destroy = false` stops tracking an object and leaves it in Okta.

## At work

- A `moved` block in a module that several environments call stays until every environment has applied it. Removing it early makes an environment that has not applied it delete and recreate the object ([refactoring](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring), [production](../../docs/production.md#environments)).

## Next lab

[drift](../drift/README.md)
