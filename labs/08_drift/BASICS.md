# Drift

Start here. This page is the lab: do every step.

Goal: a console edit to a group Terraform manages shows in `plan`, and `apply` puts it back.

## New words

- [drift](../../docs/glossary.md#drift)

## You need

- [Move and remove](../07_move_and_remove/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

This lab changes no file. [Desired state, not a script](../../docs/concepts.md#desired-state-not-a-script) explains why `apply` undoes a console edit.

## Steps

1. **Edit a managed group in the Admin Console.** Open **Directory > Groups > dept_sales > Profile** and click **Edit**. Change the description to `Edited in the console` and click **Save**.

   Expected result: the dept_sales page shows the new description.

2. **Let Terraform find the difference.** In `test-tenant/`:

   ```
   terraform plan
   ```

   Expected result: `Plan: 0 to add, 1 to change, 0 to destroy.` On `okta_group.dept_sales`, `description` goes from `"Edited in the console"` back to `"Sales department members"`.

   `No changes.` means the edit was not saved. Repeat step 1.

   If you see this instead: `No configuration files`. The terminal is not in `test-tenant/`. See [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

3. **Put it back.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.`

4. **Confirm Terraform and Okta agree.**

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

## Check

In the Admin Console, open **Directory > Groups > dept_sales**. The description reads Sales department members again.

## What you learned

- Drift is a change made in Okta outside Terraform. `plan` shows it.
- `apply` makes Okta match the configuration, undoing console edits.
- **A Terraform-managed object is changed only through Terraform.**

## At work

- If the console edit was right, copy it into the code instead. `plan` then shows no changes.
- When another team owns an argument, `ignore_changes` tells Terraform to leave it alone: see [Console-owned settings](../10_console_owned_settings/BASICS.md).

## Next lab

[Apps](../09_apps/BASICS.md)
