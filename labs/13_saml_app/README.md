# SAML app

Goal: a SAML app named Zendesk exists in the Admin Console and is assigned to a new group, app_zendesk_users.

## New words

- [SAML](../../docs/glossary.md#saml)

## You need

- [Group attribute](../12_group_attribute/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `apps.tf`, `policies.tf`, `moves.tf` and `schemas.tf`.

## What to build

This lab builds a custom SAML app with placeholder service provider addresses on `example.com`, as the OIDC app lab used `localhost`. It signs no one in to Zendesk and is not the Okta Integration Network's Zendesk app. At work, the URLs and audience come from the vendor's SAML setup page.

`groups.tf`: at the end, add `okta_group.app_zendesk_users`, with name `app_zendesk_users`, description `People assigned the Zendesk app`, and the same `custom_profile_attributes` and `depends_on` as the other groups.

`apps.tf`: add the SAML app and its group assignment above the `everyone` data source.

- `okta_app_saml.zendesk`, with these arguments:

  ```
  label                    = "Zendesk"
  sso_url                  = "https://zendesk.example.com/saml/acs"
  recipient                = "https://zendesk.example.com/saml/acs"
  destination              = "https://zendesk.example.com/saml/acs"
  audience                 = "https://zendesk.example.com/saml/metadata"
  subject_name_id_template = "$${user.userName}"
  subject_name_id_format   = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"
  response_signed          = true
  signature_algorithm      = "RSA_SHA256"
  digest_algorithm         = "SHA256"
  authn_context_class_ref  = "urn:oasis:names:tc:SAML:2.0:ac:classes:PasswordProtectedTransport"
  ```
- `okta_app_group_assignments.zendesk`, assigning `okta_app_saml.zendesk` to `okta_group.app_zendesk_users`, the same way as the Salesforce assignment.

- `$${user.userName}` reaches Okta as `${user.userName}`, an Okta template for the user's username. The extra `$` stops Terraform from reading it as its own template ([strings](https://developer.hashicorp.com/terraform/language/expressions/strings)).

| `okta_app_saml` argument | Required | In the Admin Console |
|---|---|---|
| `label` | yes | App name |
| `sso_url` | yes, for a custom app | Single sign-on URL |
| `recipient`, `destination` | yes, for a custom app | Recipient URL and Destination URL, shown when Use this for Recipient URL and Destination URL is cleared |
| `audience` | yes, for a custom app | Audience URI (SP Entity ID) |
| `subject_name_id_template` | yes, for a custom app | None: the assertion's subject, set only through the API |
| `subject_name_id_format` | yes, for a custom app | Name ID format |
| `signature_algorithm`, `digest_algorithm` | yes, for a custom app | Signature Algorithm and Digest Algorithm, under Show Advanced Settings |
| `authn_context_class_ref` | yes, for a custom app | Authentication context class, under Show Advanced Settings |
| `response_signed` | no | Response, under Show Advanced Settings |

"For a custom app" means no `preconfigured_app` is set ([`okta_app_saml`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_saml.md)).

## Steps

1. **Write the code.** In a text editor, add the group to `test-tenant/groups.tf` and the app and assignment to `apps.tf`. Then run `terraform fmt`.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/13_saml_app/answer/groups.tf .
   cp ../labs/13_saml_app/answer/apps.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` (the group, the app and its assignment).

3. **Create the app.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.`

   If you see this instead: `You do not have permission to access the feature you are requesting`. Your org lacks the `ADVANCED_SSO` feature flag. Email `dev-inquiries@okta.com` to request it ([`okta_app_saml`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_saml.md)). Until then, delete the `okta_app_saml` block and its assignment block from `apps.tf` and run `terraform apply`. `terraform destroy` then reports 2 fewer than [When you're finished](../../README.md#when-youre-finished) says.

## Check

In the Admin Console, open **Applications and Resources > Applications > Zendesk**.

- **Sign On** shows SAML 2.0.
- **Assignments** lists app_zendesk_users as the only group.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- `okta_app_saml` builds a custom SAML app from the service provider's URLs and audience.
- `$${...}` passes an Okta template through a Terraform string unchanged.

## At work

- For an Okta Integration Network app, set `preconfigured_app` and the app's own settings instead of the SAML fields.
- Give the vendor Okta's side of the setup: the app's `metadata_url` attribute is the address of Okta's SAML metadata.

## Next lab

You have finished the labs. See [When you're finished](../../README.md#when-youre-finished).
