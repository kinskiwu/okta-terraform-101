# Console-owned settings

Start here. This page is the lab: do every step.

Goal: an admin adds a redirect URI to Salesforce in the Admin Console, and `plan` shows no changes.

## New words

- [lifecycle block](../../docs/glossary.md#lifecycle-block)
- [drift](../../docs/glossary.md#drift)

## You need

- [Apps](../09_apps/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

The Salesforce team adds its own redirect URIs in the Admin Console. In [Drift](../08_drift/BASICS.md), a console edit to a managed argument showed in `plan`, and `apply` changed it back. Here the console owns one argument on purpose.

`applications_apps.tf`: in `okta_app_oauth.salesforce`, after `omit_secret`, add a blank line and this block:

```hcl
  # The Salesforce team adds redirect URIs in the Admin Console, so Terraform ignores them after create.
  lifecycle {
    ignore_changes = [redirect_uris]
  }
```

The app block then reads:

```hcl
resource "okta_app_oauth" "salesforce" {
  label          = "Salesforce"
  type           = "web"
  grant_types    = ["authorization_code"]
  response_types = ["code"]
  redirect_uris  = ["http://localhost:8080/authorization-code/callback"]
  omit_secret    = true

  # The Salesforce team adds redirect URIs in the Admin Console, so Terraform ignores them after create.
  lifecycle {
    ignore_changes = [redirect_uris]
  }
}
```

`ignore_changes` keeps the value Terraform set at create, and later changes to it, in code or console, are not applied ([lifecycle](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)).

## Steps

1. **Write the code.** In a text editor, add the `lifecycle` block to `test-tenant/applications_apps.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answer instead:

   ```
   cp ../labs/10_console_owned_settings/answer/applications_apps.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.` Adding `lifecycle` changes nothing in Okta.

3. **Add a URI in the console.** In the Admin Console, open **Applications and Resources > Applications > Salesforce > General**. Under **General Settings**, select **Edit**. Under **Sign-in redirect URIs**, add `http://localhost:8080/login/callback`, then select **Save**.

   Expected result: **Sign-in redirect URIs** lists two URIs.

4. **Preview again.**

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

   If you see this instead: `Plan: 0 to add, 1 to change, 0 to destroy.`, with a change that removes the URI. The `lifecycle` block is missing or names another argument. Do not apply; fix the block and run `plan` again.

## Check

In the Admin Console, **Applications and Resources > Applications > Salesforce > General** shows both redirect URIs, and `terraform plan` shows no changes.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- Drift on a managed argument shows in `plan`, as in [Drift](../08_drift/BASICS.md).
- `ignore_changes` hands one argument to the console on purpose.
- Everything else on the app stays under Terraform.

## At work

- List only arguments another team owns; `ignore_changes` also hides your own mistakes on them ([lifecycle block](../../docs/glossary.md#lifecycle-block)).
- A Terraform-managed object is still changed through Terraform for every other argument ([what belongs in Terraform](../../docs/production.md#what-belongs-in-terraform-at-work)).

## Next lab

[Sign-on policies](../11_sign_on_policies/BASICS.md)
