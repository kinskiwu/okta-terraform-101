# app

Goal: an OpenID Connect (OIDC) web app named Salesforce is assigned to a new group, app_salesforce_users. An [output](../../docs/glossary.md#output) prints the ID of a group Terraform does not manage.

## New words

- [data source](../../docs/glossary.md#data-source)

## You need

- [import](../import/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `outputs.tf`, `users.tf`, `group_rules.tf` and `imports.tf`.

## What to build

`groups.tf`: at the end, add `okta_group.app_salesforce_users`, with name `app_salesforce_users` and description `People assigned the Salesforce app`.

`apps.tf` (new): create the app, assign it to app_salesforce_users, and read the built-in Everyone group.

- `okta_app_oauth.salesforce`, with `label = "Salesforce"`, `type = "web"`, `grant_types = ["authorization_code"]`, `response_types = ["code"]`, `redirect_uris = ["http://localhost:8080/authorization-code/callback"]` and `omit_secret = true`.
- `okta_app_group_assignments.salesforce`. Its `app_id` is the id of `okta_app_oauth.salesforce`. One nested `group` block, with `id` set to the id of `okta_group.app_salesforce_users`.
- A `data "okta_group" "everyone"` block that reads the group with `name = "Everyone"` and `type = "BUILT_IN"`.

The app is a generic OIDC web app named Salesforce, so the names look like a real tenant's. It is not the Salesforce integration from the Okta Integration Network, and it signs no one in to Salesforce.

- `type = "web"` is a web app with a back end that can keep a secret.
- Okta recommends the authorization code flow for such apps ([Okta guide](https://developer.okta.com/docs/guides/implement-grant-type/authcode/main/)), so `grant_types = ["authorization_code"]` and `response_types = ["code"]`.
- `redirect_uris` is where Okta sends the user back with the code. A `localhost` address works because the lab runs no real app.

An app's Terraform name mirrors its label, with no suffix: `salesforce`. The assignment block shares the app's name, because it belongs to that app.

Each nested `group {}` block assigns one group. The app is not assigned to Everyone.

Until the next lab, the app uses Okta's shared default app sign-on policy ([which Okta policy applies](../../docs/concepts.md#which-okta-policy-applies)).

A `data` block only reads. Terraform never changes or deletes the Everyone group.

Okta generates a client secret for the app. By default the provider stores it in the [state file](../../docs/glossary.md#state-file) in plain text. `omit_secret = true` keeps it out of state, because this lab never uses the secret ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md)).

| `okta_app_oauth` argument | Required | In the Admin Console |
|---|---|---|
| `label` | yes | App integration name |
| `type` | yes, unless the app comes from the catalog | The application type you pick when you create the app, here Web Application |
| `grant_types` | no | Grant type, on the General tab |
| `response_types` | no | No console field. Set to `code` for the authorization code grant |
| `redirect_uris` | yes, for every type except a service app | Sign-in redirect URIs |
| `omit_secret` | no | No console field. `true` keeps the client secret out of state. Default `false` |

| `okta_app_group_assignments` argument | Required | In the Admin Console |
|---|---|---|
| `app_id` | yes | The app whose Assignments tab this fills |
| `group` | no | One block per group on the Assignments tab |

See [`okta_app_oauth`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md) and [`okta_app_group_assignments`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_group_assignments.md) for every argument.

`outputs.tf`: at the end, add an output named `everyone_group_id`, with description `Okta ID of the built-in Everyone group, read but not managed`. Its value is the id of `data.okta_group.everyone`. It shows that the data source read an object Terraform does not manage. Nothing else uses it.

## Steps

1. **Write the code.** In a text editor, add the group to `test-tenant/groups.tf`, create `apps.tf` in `test-tenant/`, and add the output to `outputs.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ls
   ```

   Expected result: `ls` lists `apps.tf`, `groups.tf` and `outputs.tf`.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/app/answer/groups.tf .
   cp ../labs/app/answer/apps.tf .
   cp ../labs/app/answer/outputs.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The plan reads `data.okta_group.everyone`. It does not list it as a change.

3. **Create the group, the app and its assignment.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `everyone_group_id` with an ID starting `00g`.

   If you see this instead: a 403 error. The service app lacks the Super Administrator role. See [errors](../../docs/tenant_setup.md#errors).

## Check

In the Admin Console, open **Applications > Applications > Salesforce > Assignments**. app_salesforce_users is the only assigned group. Under **Directory > Groups > Everyone**, the ID at the end of the page address matches `everyone_group_id`.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- A reference such as `okta_app_oauth.salesforce.id` connects [resources](../../docs/glossary.md#resource) and sets the order Terraform creates them in.
- `okta_app_group_assignments` assigns groups through nested `group {}` blocks.
- A data source reads an object Terraform does not manage.

## At work

- `okta_app_group_assignments` owns every group assigned to the app. A group someone adds in the console shows in `plan`, and `apply` removes it ([`okta_app_group_assignments`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_group_assignments.md)).

## Next lab

[app_sign_on_policy](../app_sign_on_policy/README.md)
