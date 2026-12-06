# Move and remove

Start here. This page is the lab: do every step.

Goal: dept_marketing is renamed dept_growth and keeps its ID, and app_zoom_users leaves Terraform and stays in Okta.

## New words

- [resource address](../../docs/glossary.md#resource-address)
- [moved block](../../docs/glossary.md#moved-block)
- [removed block](../../docs/glossary.md#removed-block)

## You need

- [Import](../06_import/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

The marketing team is now called Growth. This lab renames its group and stops managing app_zoom_users, without deleting anything in Okta.

`groups.tf`: change the dept_marketing block so it reads as below. The block name after `"okta_group"`, the `name` and the `description` change; `custom_profile_attributes` and `depends_on` stay. Delete the `app_zoom_users` block.

```hcl
resource "okta_group" "dept_growth" {
  name                      = "dept_growth"
  description               = "Growth department members"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}
```

`outputs.tf`: change `dept_marketing` to `dept_growth` in `dept_group_ids`, on both sides of the `=`.

`moves.tf` (new): a `moved` block from `okta_group.dept_marketing` to `okta_group.dept_growth`, and a `removed` block for `okta_group.app_zoom_users` with `destroy = false` in its `lifecycle` block:

```hcl
moved {
  from = okta_group.dept_marketing
  to   = okta_group.dept_growth
}

removed {
  from = okta_group.app_zoom_users

  lifecycle {
    destroy = false
  }
}
```

- `moved` tells Terraform the old and new addresses are the same group, so it keeps the group and updates its name and description in place ([moved block](https://developer.hashicorp.com/terraform/language/block/moved)).
- `removed` with `destroy = false` stops Terraform tracking app_zoom_users and leaves it in Okta ([removed block](https://developer.hashicorp.com/terraform/language/block/removed)).

## Steps

1. **Note dept_marketing's ID, then write the changes.** In `test-tenant/`, run `terraform output dept_group_ids` and note the ID next to `dept_marketing`. In a text editor, make the changes above in `test-tenant/groups.tf` and `outputs.tf`, and create `moves.tf` in `test-tenant/`. Then run:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/07_move_and_remove/answer/groups.tf .
   cp ../labs/07_move_and_remove/answer/outputs.tf .
   cp ../labs/07_move_and_remove/answer/moves.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result:

   - `okta_group.dept_growth will be updated in-place`, with `(moved from okta_group.dept_marketing)` under it. Its `name` and `description` change.
   - `okta_group.app_zoom_users will no longer be managed by Terraform, but will not be destroyed`
   - `Plan: 0 to add, 1 to change, 0 to destroy.`
   - `Changes to Outputs:`, where `dept_group_ids` gains `dept_growth` and loses `dept_marketing`, with the same ID.
   - `Warning: Some objects will no longer be managed by Terraform`, naming `okta_group.app_zoom_users`. The `removed` block causes it, and it is expected. The group stays in Okta.

   If you see this instead:

   - A `to destroy` count above 0, which would delete a group ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)). A change from step 1 is missing: the `moved` block, the new block name, or the `removed` block for app_zoom_users. Compare your files with `answer/`.
   - `Reference to undeclared resource` in `outputs.tf`. It still names `okta_group.dept_marketing`: change it to `dept_growth`.
   - `Removed resource still exists`. The app_zoom_users block is still in `groups.tf`: delete it.

3. **Apply the change.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.`

4. **Check the new addresses.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.dept_growth` is listed. `okta_group.dept_marketing` and `okta_group.app_zoom_users` are not.

   ```
   terraform output dept_group_ids
   ```

   Expected result: `dept_growth` has the ID you noted for dept_marketing in step 1.

5. **Delete `moves.tf`.** In this one project, both blocks have done their job once applied: state now holds the new address and no longer holds app_zoom_users.

   ```
   rm moves.tf
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

## Check

In the Admin Console, open **Directory > Groups**. dept_growth is listed and dept_marketing is gone. app_zoom_users is still there. Each keeps its old ID, the last part of its page URL: dept_growth has the ID you noted in step 1, and app_zoom_users the one from [Import](../06_import/BASICS.md) step 1.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A resource address is how Terraform names an object. Changing it without `moved` is one of the [changes that delete a real object](../../docs/concepts.md#what-deletes-a-real-object).
- `moved` changes an address and keeps the Okta object and its ID.
- `removed` with `destroy = false` stops tracking an object and leaves it in Okta.

## At work

- In code that several environments share, keep a `moved` block until every environment has applied it ([environments](../../docs/production.md#environments)).

## Next lab

[Drift](../08_drift/BASICS.md)
