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

`directory_groups.tf`: rename the dept_marketing block to `dept_growth`, with name `dept_growth` and description `Growth department members`. Keep its `custom_profile_attributes` and `depends_on` lines. Delete the `app_zoom_users` block.

`outputs.tf`: change `dept_marketing` to `dept_growth` in `dept_group_ids`, on both sides of the `=`.

`moves.tf` (new): a `moved` block from `okta_group.dept_marketing` to `okta_group.dept_growth`, and a `removed` block for `okta_group.app_zoom_users` with `destroy = false` in its `lifecycle` block:

```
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

1. **Write the changes.** In a text editor, make the changes above in `test-tenant/directory_groups.tf` and `outputs.tf`, and create `moves.tf` in `test-tenant/`. Then run:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/07_move_and_remove/answer/directory_groups.tf .
   cp ../labs/07_move_and_remove/answer/outputs.tf .
   cp ../labs/07_move_and_remove/answer/moves.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result:

   - `okta_group.dept_growth will be updated in place`, with `(moved from okta_group.dept_marketing)` under it. Its `name` and `description` change.
   - `okta_group.app_zoom_users will no longer be managed by Terraform, but will not be destroyed`
   - `Plan: 0 to add, 1 to change, 0 to destroy.`

   If you see this instead: a `to destroy` count above 0, which would delete a group ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)). A change from step 1 is missing: the `moved` block, the new block name, or the `removed` block for app_zoom_users. Compare your files with `answer/`.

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

5. **Delete `moves.tf`.** In this one project, both blocks have done their job once applied.

   ```
   rm moves.tf
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

## Check

In the Admin Console, open **Directory > Groups**. dept_growth is listed and dept_marketing is gone. app_zoom_users is still there. Each keeps its old ID, shown at the end of its page address.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A resource address is how Terraform names an object. Changing it without `moved` deletes and recreates the object.
- `moved` changes an address and keeps the Okta object and its ID.
- `removed` with `destroy = false` stops tracking an object and leaves it in Okta.

## At work

- In code that several environments share, keep a `moved` block until every environment has applied it ([environments](../../docs/production.md#environments)).

## Next lab

[Drift](../08_drift/BASICS.md)
