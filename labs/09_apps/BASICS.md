# Apps

Do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: an OpenID Connect (OIDC) web app named Salesforce is assigned to a new group, app_salesforce_users, and an output prints the ID of a group Terraform does not manage.

## New words

- [data source](../../docs/glossary.md#data-source)
- [block](../../docs/glossary.md#block)
- [terraform console](../../docs/glossary.md#terraform-console)

## You need

- [Drift](../08_drift/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

`groups.tf`: at the end, add `okta_group.app_salesforce_users`, with name `app_salesforce_users`, description `People assigned the Salesforce app`, and the same `custom_profile_attributes` and `depends_on` lines as the other groups.

`apps.tf`: below its first line, create the app, assign it to app_salesforce_users, and read the built-in Everyone group.

- `okta_app_oauth.salesforce`, with `label = "Salesforce"`, `type = "web"`, `grant_types = ["authorization_code"]`, `response_types = ["code"]`, `redirect_uris = ["http://localhost:8080/authorization-code/callback"]` and `omit_secret = true`.
- `okta_app_group_assignments.salesforce`, which assigns the app to app_salesforce_users through a nested block:

  ```hcl
  resource "okta_app_group_assignments" "salesforce" {
    app_id = okta_app_oauth.salesforce.id

    group {
      id = okta_group.app_salesforce_users.id
    }
  }
  ```

- A `data` block that reads the Everyone group:

  ```hcl
  data "okta_group" "everyone" {
    name = "Everyone"
    type = "BUILT_IN"
  }
  ```

- The app is not assigned to Everyone.
- A `data` block only reads. Terraform never changes or deletes the Everyone group.
- `app_id = ...` is an argument. It has `=` and sets one value.
- `group { ... }` is a nested block. It has no `=`, and you repeat it once per group.
- Provider pages list nested blocks under "Nested Schema".
- The app is a generic OIDC web app named Salesforce. It is not the Okta Integration Network's Salesforce integration.
- The app signs no one in to Salesforce.
- `grant_types = ["authorization_code"]` and `response_types = ["code"]` set the authorization code flow. Okta recommends it for web apps ([Okta guide](https://developer.okta.com/docs/guides/implement-grant-type/authcode/main/)).
- `redirect_uris` is where Okta sends the user back with the code. `localhost` works because the lab runs no real app.
- Okta generates a client secret for the app. By default the provider stores it in the [state file](../../docs/glossary.md#state-file) in plain text.
- `omit_secret = true` keeps the secret out of state. This lab never uses the secret.

| `okta_app_oauth` argument | Required | In the Admin Console |
|---|---|---|
| `label` | yes | App integration name |
| `type` | yes, unless the app comes from the catalog | The application type you pick when you create the app, here Web Application |
| `grant_types` | no | Grant type, on the General tab |
| `response_types` | no | No console field. Set to `code` for the authorization code grant |
| `redirect_uris` | yes, for every type except a service app | Sign-in redirect URIs |
| `omit_secret` | no | No console field. Default `false` |

| `okta_app_group_assignments` argument | Required | In the Admin Console |
|---|---|---|
| `app_id` | yes | The app whose Assignments tab this fills |
| `group` | no | One block per group on the Assignments tab |

See [`okta_app_oauth`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md), [`okta_app_group_assignments`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_group_assignments.md) and the [`okta_group` data source](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/data-sources/group.md) for every argument.

`outputs.tf`: at the end, add an output named `everyone_group_id`, with description `Okta ID of the built-in Everyone group, read but not managed`. Its value is the id of `data.okta_group.everyone`.

## Steps

1. **Write the code.** In a text editor, add the group to `test-tenant/groups.tf`. Add the app, assignment and data source to `apps.tf`, and the output to `outputs.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/09_apps/answer/groups.tf .
   cp ../labs/09_apps/answer/apps.tf .
   cp ../labs/09_apps/answer/outputs.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The plan reads `data.okta_group.everyone` but does not count it as a change. Under `Changes to Outputs:`, it adds `everyone_group_id`.

3. **Create the group, the app and its assignment.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `everyone_group_id` with an ID starting `00g`.

   If you see this instead: a 403 error. See [If Terraform can't sign in](../01_setup/BASICS.md#if-terraform-cant-sign-in).

4. **Ask Terraform a question.**

   ```
   terraform console
   ```

   At the `>` prompt:

   1. Type `data.okta_group.everyone.id` and press Enter.
   2. Type `okta_app_oauth.salesforce.label` and press Enter.
   3. Type `exit` to leave.

   Expected result: the Everyone group's ID in quotes, the same value as `everyone_group_id`, then `"Salesforce"`.

   The console evaluates any expression against your files and state.

   The console changes nothing.

   If you see this instead: `Reference to undeclared resource` after `okta_group.everyone.id`, with `Did you mean the data resource data.okta_group.everyone?`. The `data.` prefix is missing; Terraform reads data sources as `data.<type>.<name>`.

## Check

In the Admin Console:

- Open **Applications and Resources > Applications > Salesforce > Assignments**. app_salesforce_users is the only assigned group.
- Open **Directory > Groups > Everyone**. The ID at the end of the page address matches `everyone_group_id`.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A [reference](../../docs/glossary.md#reference) such as `okta_app_oauth.salesforce.id` connects resources and sets the order Terraform creates them in.
- Nested blocks such as `group {}` repeat once per item; arguments take `=`.
- A data source reads an object Terraform does not manage.

## At work

- `okta_app_group_assignments` owns every group assigned to the app. A group someone adds in the console shows in `plan`. Then `apply` removes it ([`okta_app_group_assignments`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_group_assignments.md)). Assign the app in Terraform or in the console, not both ([what belongs in Terraform](../../docs/production.md#what-belongs-in-terraform-at-work)).

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has SAML, bookmark, SWA and other app types, an AWS app from the Okta Integration Network, and a service app. Skip it if you like; the next lab does not need it.

## Next lab

[Console-owned settings](../10_console_owned_settings/BASICS.md)
