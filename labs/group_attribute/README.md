# group_attribute

Goal: every group Terraform manages shows a custom attribute, Managed by Terraform, set to true on its profile.

## New words

- [custom attribute](../../docs/glossary.md#custom-attribute)

## You need

- [drift](../drift/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf`, `outputs.tf`, `users.tf`, `group_rules.tf`, `apps.tf`, `policies.tf` and `moves.tf`.
- The service app has the `okta.schemas.manage` scope from setup, as [tenant setup](../../docs/tenant_setup.md#scopes) lists.

## What to build

A group's description says what the group is for. To mark which groups Terraform manages, this lab adds a separate attribute to the Okta group profile, so the console shows it on every group's profile.

`schemas.tf` (new): add the attribute to the group profile.

| `okta_group_schema_property` argument | Required | In the Admin Console |
|---|---|---|
| `index` | yes | Variable name, the attribute's name in the API and in `custom_profile_attributes` |
| `title` | yes | Display name |
| `type` | yes | Data type: `string`, `boolean`, `number`, `integer`, `array` or `object` |
| `description` | no | Description |

See [`okta_group_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group_schema_property.md) for every argument.

`groups.tf`: set the attribute inside both group blocks, `managed` and app_salesforce_users.

- `custom_profile_attributes` takes JSON ([`okta_group`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group.md)). `jsonencode` turns the Terraform map into that JSON.
- Okta accepts a custom attribute on a group only after it exists in the group profile ([Okta API](https://developer.okta.com/docs/api/openapi/okta-management/management/tags/group/other/listgroups)). No reference links the group blocks to the schema block, so `depends_on` sets the order.

## Steps

1. **Open the starters.** In `test-tenant/`, copy them in, open each file in a text editor and write the code at each TODO. The copy of `groups.tf` replaces your version of that file. `schemas.tf` is new.

   ```
   cp ../labs/group_attribute/schemas.tf .
   cp ../labs/group_attribute/groups.tf .
   ```

   Short on time or stuck? Copy the answers instead:

   ```bash
   cp ../labs/group_attribute/answer/schemas.tf .
   cp ../labs/group_attribute/answer/groups.tf .
   ```

   Delete each TODO comment once its code is written, then run `terraform fmt`.

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 5 to change, 0 to destroy.` The new object is the schema property. The five groups change in place: each gains `custom_profile_attributes`.

   If you see this instead: `invalid_scope`. The service app was not granted `okta.schemas.manage`. Grant it as in [tenant setup](../../docs/tenant_setup.md#scopes), then run `plan` again.

3. **Add the attribute and set it.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 5 changed, 0 destroyed.`


4. **Confirm Terraform and Okta agree.**

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

## Check

- In the Admin Console, open **Directory > Profile Editor > Groups > Okta group**. Managed by Terraform is listed as an attribute.
- Open **Directory > Groups > dept_sales** and its **Profile** tab. Managed by Terraform reads true.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A custom attribute on the group profile can carry facts about a group, such as who manages it, and leaves the description for the group's purpose.
- `custom_profile_attributes` sets custom attributes as JSON, built with `jsonencode`.
- `depends_on` orders blocks that Okta needs in a set order but no reference links.

## At work

- Changing the group profile needs the `okta.schemas.manage` scope. A least-privilege custom role needs the matching permission too ([production](../../docs/production.md#custom-least-privilege-roles)).
- The attribute is a label, not a lock. Admins can still edit a managed group in the console; [drift](../drift/README.md) shows it.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[saml_app](../saml_app/README.md)
