# Move and remove

Do every step.

Goal: dept_marketing is renamed dept_growth and keeps its ID, and app_zoom_users leaves Terraform and stays in Okta.

## New words

- [resource address](../../docs/glossary.md#resource-address)
- [moved block](../../docs/glossary.md#moved-block)
- [removed block](../../docs/glossary.md#removed-block)

## You need

- [Import](../06_import/BASICS.md) done.

## What to build

Marketing is now Growth.

`groups.tf`:

- Change the dept_marketing block to this:
- Delete the `app_zoom_users` block.

```hcl
resource "okta_group" "dept_growth" {
  name                      = "dept_growth"
  description               = "Growth department members"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}
```

`outputs.tf`: in `dept_group_ids`, change `dept_marketing` to `dept_growth` on both sides of the `=`.

`moves.tf` (new): two blocks:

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

## Steps

1. **Note dept_marketing's ID, then write the changes.** In `test-tenant/`:

   - Run `terraform output dept_group_ids`. Note the ID next to `dept_marketing`.
   - In a text editor, make the changes above in `groups.tf` and `outputs.tf`.
   - Create `moves.tf`.

   Then run:

   ```
   terraform fmt
   ```

   Stuck? Copy the answers:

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
   - `Changes to Outputs:`. In `dept_group_ids`, `dept_growth` replaces `dept_marketing` with the same ID.
   - `Warning: Some objects will no longer be managed by Terraform`, naming `okta_group.app_zoom_users`. Expected, from the `removed` block. The group stays in Okta.

   If you see this instead:

   - A `to destroy` count above 0. It would delete a group ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)). Check the `moved` and `removed` blocks.

     **Stop. Do not apply.**

   - `Reference to undeclared resource` in `outputs.tf`. It still names `okta_group.dept_marketing`: change it to `dept_growth`.
   - `Removed resource still exists`. The app_zoom_users block is still in `groups.tf`: delete it.

3. **Apply the change.**

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.`

4. **Check the new addresses.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.dept_growth` is listed. `okta_group.dept_marketing` and `okta_group.app_zoom_users` are not.

   ```
   terraform output dept_group_ids
   ```

   Expected result: `dept_growth` has the ID you noted for dept_marketing in step 1.

5. **Delete `moves.tf`.**

   ```
   rm moves.tf
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

   Both blocks are spent once applied.

## Check

- Open **Directory > Groups**.
- dept_growth is listed. dept_marketing is gone. app_zoom_users is still there.
- app_zoom_users keeps the ID from [Import](../06_import/BASICS.md) step 1, the last part of its page URL.

## What you learned

- Renaming a resource block without `moved` deletes the object ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).
- `moved` changes an address and keeps the Okta object and its ID.
- `removed` with `destroy = false` stops tracking an object and leaves it in Okta.

## At work

- Shared code keeps a `moved` block until every environment has applied it ([environments](../../docs/production.md#environments)).

## Next lab

[Drift](../08_drift/BASICS.md)
