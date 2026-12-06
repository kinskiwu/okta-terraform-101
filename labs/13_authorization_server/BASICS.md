# Authorization server

Do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: Terraform refuses to delete Expense API, a custom authorization server with a scope, a claim, a policy and a rule.

## New words

- [authorization server](../../docs/glossary.md#authorization-server)
- [lifecycle block](../../docs/glossary.md#lifecycle-block)

## You need

- [Network zones](../12_network_zones/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

An authorization server issues tokens for one API. Its scope, claim, policy and rule are children.

Each child names the server's ID. That reference makes Terraform create the server first.

The `lifecycle` block with `prevent_destroy` makes Terraform refuse any plan that would delete the server.

In `test-tenant/api.tf`, below the first line, add:

```hcl
resource "okta_auth_server" "expense_api" {
  name        = "Expense API"
  description = "Issues tokens for the Expense API"
  audiences   = ["api://expense-api"]

  # Terraform refuses any plan that would delete this server.
  lifecycle {
    prevent_destroy = true
  }
}

resource "okta_auth_server_scope" "expenses_read" {
  auth_server_id = okta_auth_server.expense_api.id
  name           = "expenses.read"
}

resource "okta_auth_server_claim" "email" {
  auth_server_id = okta_auth_server.expense_api.id
  name           = "email"
  claim_type     = "RESOURCE"
  value          = "user.email"
}

resource "okta_auth_server_policy" "expense_api_policy" {
  auth_server_id   = okta_auth_server.expense_api.id
  name             = "Expense API policy"
  description      = "Who can get tokens for the Expense API"
  priority         = 1
  client_whitelist = ["ALL_CLIENTS"]
}

# practice_users has no members, so this rule lets no one get a token.
resource "okta_auth_server_policy_rule" "practice_users_rule" {
  auth_server_id       = okta_auth_server.expense_api.id
  policy_id            = okta_auth_server_policy.expense_api_policy.id
  name                 = "Practice users rule"
  priority             = 1
  grant_type_whitelist = ["authorization_code"]
  group_whitelist      = [okta_group.practice_users.id]
}
```

The required arguments of each resource, from the provider pages:

| Resource | Required arguments |
|---|---|
| [`okta_auth_server`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/auth_server.md) | `name`, `audiences` (Okta supports one value) |
| [`okta_auth_server_scope`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/auth_server_scope.md) | `auth_server_id`, `name` |
| [`okta_auth_server_claim`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/auth_server_claim.md) | `auth_server_id`, `claim_type`, `name`, `value` |
| [`okta_auth_server_policy`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/auth_server_policy.md) | `auth_server_id`, `client_whitelist`, `description`, `name`, `priority` |
| [`okta_auth_server_policy_rule`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/auth_server_policy_rule.md) | `auth_server_id`, `grant_type_whitelist`, `name`, `policy_id`, `priority` |

In the Admin Console, these values show as:

- `claim_type = "RESOURCE"`: **Type** `access` in the **Claims** list.
- `client_whitelist = ["ALL_CLIENTS"]`: **Assigned to clients: All Clients** on the policy.
- `grant_type_whitelist = ["authorization_code"]`: the **Authorization Code** grant type in the rule.

## Steps

1. **Write the code.** In a text editor, add the five blocks to `test-tenant/api.tf`, with the `lifecycle` block. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answer instead:

   ```
   cp ../labs/13_authorization_server/answer/api.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 5 to add, 0 to change, 0 to destroy.`

3. **Create the server.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 5 added, 0 changed, 0 destroyed.`

   The output shows `okta_auth_server.expense_api: Creation complete` before the other four start. References set the order: parent first.

4. **Try to delete everything.** `-destroy` plans to delete every object Terraform manages.

   ```
   terraform plan -destroy
   ```

   Expected result: `Error: Instance cannot be destroyed`, naming `okta_auth_server.expense_api`. Nothing changes.

   Terraform also prints a `Plan:` line with `to destroy` above the error. The error is what matters: it stops the plan.

   If you see this instead: a `Plan:` line and no error. The `lifecycle` block is missing.

   **Do not apply.**

   Add the block to `okta_auth_server.expense_api`, then run the plan again.

5. **Watch the destroy order.**

   - Cut the `okta_auth_server_policy` and `okta_auth_server_policy_rule` blocks out of `api.tf`, with the comment line above the rule.
   - Keep the cut blocks in a note.
   - Run:

     ```
     terraform plan
     ```

     Expected result: `Plan: 0 to add, 0 to change, 2 to destroy.`

     `prevent_destroy` does not stop this, because it guards only the server.

     **If the count is not 2, stop. Do not apply.** Compare `api.tf` with the answer.

   - Run `terraform apply` and type `yes`.

     Expected result: `Apply complete! Resources: 0 added, 0 changed, 2 destroyed.`

     Above it, `okta_auth_server_policy_rule.practice_users_rule: Destruction complete` comes before `okta_auth_server_policy.expense_api_policy: Destroying...`: children go first.

   Deleting the server's own block would delete its guard with it. `prevent_destroy` would not stop that delete either.

6. **Put them back.**

   - Paste the two blocks back into `api.tf`, or copy the answer again.
   - Run `terraform plan`.

     Expected result: `Plan: 2 to add, 0 to change, 0 to destroy.`

   - Run `terraform apply` and type `yes`.

     Expected result: `Apply complete! Resources: 2 added, 0 changed, 0 destroyed.`

   The guard stays for the rest of the course. Every `plan -destroy` fails until you remove it. [When you're done](../../README.md#when-youre-done) removes it first.

## Check

In the Admin Console, **Security > API > Authorization Servers** lists Expense API with the audience `api://expense-api`. Open it:

- **Scopes** lists expenses.read.
- **Claims** lists email.
- **Access Policies** lists Expense API policy, with Practice users rule.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- Terraform creates a parent before its children, and destroys children before the parent.
- `prevent_destroy` makes any plan that deletes the object fail.
- Deleting the whole resource block removes the guard with it. `prevent_destroy` does not stop that delete.

## At work

- Put `prevent_destroy` on objects whose loss breaks sign-in for many apps, such as an authorization server ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).
- Never manage the org's default authorization server in a lab project.

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has a custom admin role and resource set that are never assigned. Skip it if you like. The next lab does not need it.

## Next lab

[Identity providers](../14_identity_providers/BASICS.md)
