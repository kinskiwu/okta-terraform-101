# Tenant setup

What Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide leaves out or does differently for these labs. Follow that guide from the [setup lab](../labs/setup/README.md), and use this page alongside it.

## Admin role

Assign the service app **Super Administrator**, not Organization Administrator as the guide's example does. Organization Administrator cannot manage app sign-on policies, which the [app_sign_on_policy](../labs/app_sign_on_policy/README.md) lab needs ([admin role comparison](https://help.okta.com/oie/en-us/content/topics/security/administrators-admin-comparison.htm)). [production.md](production.md) covers least-privilege roles.

Granting scopes also needs Super Administrator. The account that created the tenant has it.

## Scopes

Grant exactly these four on the service app's **Okta API Scopes** tab:

- `okta.groups.manage`
- `okta.users.manage`
- `okta.apps.manage`
- `okta.policies.manage`

`test-tenant/providers.tf` requests the same four. Each `.manage` scope includes read access, so no `.read` scope is needed. A scope requested in `providers.tf` but not granted to the app fails every run with `invalid_scope`.

## Private key

Okta shows the private key once, in the dialog where it is generated. Copy it before you close the dialog. A lost key cannot be shown again: generate a new key pair and set the old public key to Inactive.

## terraform.tfvars values

For a tenant at `https://integrator-1234567.okta.com`:

| Variable | Value | Where to find it |
|---|---|---|
| `org_name` | `integrator-1234567` | The tenant URL before the first dot. Leave out `-admin`, which belongs to the Admin Console URL. |
| `base_url` | `okta.com` | The tenant URL after the org name and its dot. |
| `client_id` | the app's client ID | Applications > Applications > your service app > General > Client Credentials. |
| `private_key_id` | the key's ID (KID) | The PUBLIC KEYS table on the same General tab, next to the key you generated. |

## Errors

Match the error text to a row. Before you share an error, see [Before you paste an error anywhere](../README.md#before-you-paste-an-error-anywhere).

| Error contains | Cause | Fix |
|---|---|---|
| `401` or `invalid_client` | Wrong client ID, key ID or private key | Check `client_id` and `private_key_id` in `terraform.tfvars` against the app's General tab, and that `okta.pem` holds the key for that key ID. |
| `invalid_scope` | `providers.tf` requests a scope not granted to the app ([RFC 6749 section 5.2](https://www.rfc-editor.org/rfc/rfc6749#section-5.2)) | Grant the four [scopes](#scopes) on the app's Okta API Scopes tab. |
| `403` | The app lacks the admin role for the object | Assign the app Super Administrator, as in [Admin role](#admin-role). |
| `429` | Okta's [rate limit](https://developer.okta.com/docs/reference/rate-limits/) for that API was reached; most limits count requests per minute | Wait a minute, then run the command again. [production.md](production.md) covers rate limits at scale. |
| `No configuration files` | Terraform ran outside `test-tenant/` | Open the terminal in `test-tenant/`, check with `pwd`, then run the command again. |
