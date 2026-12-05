# Tenant setup

Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide shows how to create the [service app](glossary.md#service-app) that Terraform signs in as. This page lists what the labs need that the guide leaves out or does differently. Use it next to the guide in the [setup lab](../labs/01_setup/README.md).

## Admin role

Assign the service app **Super Administrator**, not the guide's example, Organization Administrator. That role cannot manage app sign-on policies ([admin role comparison](https://help.okta.com/oie/en-us/content/topics/security/administrators-admin-comparison.htm)), which the [app_sign_on_policy](../labs/08_app_sign_on_policy/README.md) lab creates. [production.md](production.md) covers least-privilege roles.

Granting scopes also needs Super Administrator. The account that created the tenant has it.

## Scopes

Grant exactly these five [scopes](glossary.md#scope) on the service app's **Okta API Scopes** tab:

- `okta.groups.manage`
- `okta.users.manage`
- `okta.apps.manage`
- `okta.policies.manage`
- `okta.schemas.manage`, for the custom group attribute in [group_attribute](../labs/12_group_attribute/README.md)

`test-tenant/providers.tf` requests the same five. Each `.manage` scope includes read access, so you need no `.read` scope. If `providers.tf` requests a scope the app was not granted, every run fails with `invalid_scope`.

## Private key

Okta shows the [private key](glossary.md#private-key) only once, in the dialog where you generate it. Copy it before you close the dialog. If you lose it, generate a new key pair and set the old public key to Inactive.

## terraform.tfvars values

Example values for a tenant at `https://integrator-1234567.okta.com`:

| Variable | Value | Where to find it |
|---|---|---|
| `org_name` | `integrator-1234567` | The part of the tenant URL before the first dot. Leave out `-admin`: it is part of the Admin Console URL, not the org name. |
| `base_url` | `okta.com` | The part of the tenant URL after the org name and its dot. |
| `client_id` | the app's client ID | Applications and Resources > Applications > your service app > General > Client Credentials. |
| `private_key_id` | the key's ID (KID) | The **Public Keys** list on the same General tab, next to the key you generated. |

## Errors

Find the row that matches your error. Before you share an error, see [Before you paste an error anywhere](../README.md#before-you-paste-an-error-anywhere).

| Error contains | Cause | Fix |
|---|---|---|
| `401` or `invalid_client` | Wrong client ID, key ID or private key. | Compare `client_id` and `private_key_id` in `terraform.tfvars` with the app's General tab. Check that `okta.pem` holds the key for that key ID. |
| `invalid_scope` | `providers.tf` requests a scope that the app was not granted ([RFC 6749 section 5.2](https://www.rfc-editor.org/rfc/rfc6749#section-5.2)). | Grant the five [scopes](#scopes) on the app's Okta API Scopes tab. |
| `403` | The app does not have an admin role that can change the object. | Assign the app Super Administrator, as in [Admin role](#admin-role). |
| `429` | You reached Okta's [rate limit](https://developer.okta.com/docs/reference/rate-limits/) for that API. Most limits count requests per minute. | Wait one minute, then run the command again. [production.md](production.md#rate-limits) covers rate limits for large configurations. |
| `No configuration files` | Terraform ran outside `test-tenant/`. | Open the terminal in `test-tenant/`. Check the folder with `pwd`, then run the command again. |
