# drift

Goal: a console edit to a group Terraform manages shows in `plan`, and `apply` puts it back.

## New words

- [drift](../../docs/glossary.md#drift)

## You need

- [move_resources](../move_resources/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `apps.tf`, `policies.tf` and `moves.tf`.

This lab ships no files. [Desired state, not a script](../../docs/concepts.md#desired-state-not-a-script) explains why `apply` undoes a console edit.

## Steps

1. **Edit a managed group in the Admin Console.** Open **Directory > Groups > dept_sales**. Change the description to `Edited in the console` and save.

   Expected result: the dept_sales page shows the new description.

2. **Let Terraform find the difference.** In `test-tenant/`:

   ```
   terraform plan
   ```

   Expected result: `Plan: 0 to add, 1 to change, 0 to destroy.` The change is on `okta_group.managed["dept_sales"]`. Its `description` goes from `"Edited in the console"` back to `"Sales department members"`.

   `No changes.` means the edit was not saved. Repeat step 1.

   If you see this instead: `No configuration files`. The terminal is not in `test-tenant/`. See [errors](../../docs/tenant_setup.md#errors).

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

- Drift is any difference between Okta and the configuration. `plan` shows it.
- `apply` makes Okta match the configuration, undoing console edits.
- **A Terraform-managed object is changed only through Terraform.**

## At work

- If the console edit was right, copy it into the code instead. `plan` then shows no changes.
- `ignore_changes` in a `lifecycle` block hides exactly the drift this lab teaches you to see ([lifecycle](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)).

## Tested

Tested: Not yet run on a live tenant.

## Next lab

You have finished the labs. See [When you're finished](../../README.md#when-youre-finished).
