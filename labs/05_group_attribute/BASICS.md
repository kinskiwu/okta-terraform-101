# Group attribute

Do every step.

Goal: every group Terraform manages shows a custom attribute, Managed by Terraform, set to true on its profile.

## New words

- [custom attribute](../../docs/glossary.md#custom-attribute)
- [function](../../docs/glossary.md#function)
- [depends_on](../../docs/glossary.md#depends_on)

## You need

- [People](../04_people/BASICS.md) done.

## What to build

The description says what a group is for. A separate attribute marks which groups Terraform manages.

In `profile_editor.tf`, below the first line, add the attribute to the group profile:

```hcl
resource "okta_group_schema_property" "managed_by_terraform" {
  index       = "managedByTerraform"
  title       = "Managed by Terraform"
  type        = "boolean"
  description = "True when Terraform manages this group"
}
```

| `okta_group_schema_property` argument | Required | In the Admin Console |
|---|---|---|
| `index` | yes | Variable name, the attribute's name in the API and in `custom_profile_attributes` |
| `title` | yes | Display name |
| `type` | yes | Data type: `string`, `boolean`, `number`, `integer`, `array` or `object` |
| `description` | no | Description |

See [`okta_group_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group_schema_property.md) for every argument.

In `groups.tf`, add a comment once, after the first line. Terraform ignores a line that starts with `#`.

Add two lines inside each of the five group blocks, practice_users included. dept_it then reads:

```hcl
# Okta needs the attribute in the group profile before a group can set it, so every group depends_on the schema property.

resource "okta_group" "dept_it" {
  name                      = "dept_it"
  description               = "IT department members"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}
```

- `custom_profile_attributes` takes a JSON string ([`okta_group`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group.md)). `jsonencode` builds it.
- Okta needs the attribute in the group profile before a group can set it, so each group has `depends_on` ([group schema API](https://developer.okta.com/docs/api/openapi/okta-management/management/tags/schema/other/updategroupschema)).

## Steps

1. **Write the changes.** In a text editor, make the edits from [What to build](#what-to-build) in `test-tenant/`. Then run:

   ```
   terraform fmt
   ```

   Stuck? Copy the answers:

   ```
   cp ../labs/05_group_attribute/answer/profile_editor.tf .
   cp ../labs/05_group_attribute/answer/groups.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 5 to change, 0 to destroy.`

   Each group shows `~ custom_profile_attributes`: it already held `jsonencode({})`.

3. **Add the attribute and set it.**

   ```
   terraform apply
   ```

   Expected result: `Apply complete! Resources: 1 added, 5 changed, 0 destroyed.`

   If you see this instead: an error that the attribute does not exist. A group block lacks its `depends_on` line. Add it and run `terraform apply` again.

4. **Confirm Terraform and Okta agree.**

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.`

## Check

- In the Admin Console, open **Directory > Profile Editor > Groups > Okta group**. Managed by Terraform is listed as an attribute.
- Open **Directory > Groups > dept_sales** and its **Profile** tab. Managed by Terraform reads true.

## What you learned

- A custom attribute records who manages a group.
- `jsonencode` builds the JSON that `custom_profile_attributes` takes.
- `depends_on` sets the order when no reference does.

## At work

- A least-privilege custom role needs permission to change the group profile, as well as the `okta.schemas.manage` scope ([production](../../docs/production.md#custom-least-privilege-roles)).
- The attribute is a label, not a lock. Admins can still edit a managed group in the console. [Drift](../08_drift/BASICS.md) shows it.

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has a Contractor user type with its own attributes.

## Next lab

[Import](../06_import/BASICS.md)
