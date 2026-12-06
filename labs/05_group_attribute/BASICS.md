# Group attribute

Start here. This page is the lab: do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: every group Terraform manages shows a custom attribute, Managed by Terraform, set to true on its profile.

## New words

- [custom attribute](../../docs/glossary.md#custom-attribute)
- [function](../../docs/glossary.md#function)
- [depends_on](../../docs/glossary.md#depends_on)

## You need

- [People](../04_people/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

The description says what a group is for, so a separate attribute on the group profile marks which groups Terraform manages.

`profile_editor.tf`: below the file's first line, add the attribute to the group profile:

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

`groups.tf`: add a comment after the file's first line (a line that starts with `#` is a comment, which Terraform ignores), and two lines inside every group block in `groups.tf`, five blocks in all: the four department groups and practice_users. dept_it then reads:

```hcl
# Okta needs the attribute in the group profile before a group can set it, so every group depends_on the schema property.

resource "okta_group" "dept_it" {
  name                      = "dept_it"
  description               = "IT department members"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [okta_group_schema_property.managed_by_terraform]
}
```

- `custom_profile_attributes` takes JSON ([`okta_group`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group.md)). `jsonencode` is a function, a built-in that turns a value into another form: here it turns `{ managedByTerraform = true }` from HCL into JSON.
- Okta accepts a custom attribute on a group only after it exists in the group profile ([group schema API](https://developer.okta.com/docs/api/openapi/okta-management/management/tags/schema/other/updategroupschema)). No reference links the group blocks to the schema block, so `depends_on` sets the order: each group waits for the attribute it sets.

## Steps

1. **Write the changes.** In a text editor, add the schema property to `test-tenant/profile_editor.tf`, and the comment and the two lines to every block in `groups.tf`. Then run:

   ```
   terraform fmt
   ```

   Expected result: no output, or the names of the files `fmt` changed.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/05_group_attribute/answer/profile_editor.tf .
   cp ../labs/05_group_attribute/answer/groups.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 5 to change, 0 to destroy.` The schema property is added, and each of the five groups is updated in-place. Each shows `~ custom_profile_attributes`, not `+`, because the attribute already held an empty value, `jsonencode({})`.

3. **Add the attribute and set it.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 5 changed, 0 destroyed.`

   If you see this instead: an error that the attribute does not exist in the group profile. A group block is missing its `depends_on` line, so Terraform set the attribute before it created it. Add the line and run `terraform apply` again.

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

- A custom group attribute can record who manages a group, leaving the description for its purpose.
- `jsonencode` is a function that builds the JSON `custom_profile_attributes` takes.
- `depends_on` sets the order when no reference does.

## At work

- A least-privilege custom role needs permission to change the group profile, as well as the `okta.schemas.manage` scope ([production](../../docs/production.md#custom-least-privilege-roles)).
- The attribute is a label, not a lock. Admins can still edit a managed group in the console; [Drift](../08_drift/BASICS.md) shows it.

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has a Contractor user type with its own attributes. Skip it if you like; the next lab does not need it.

## Next lab

[Import](../06_import/BASICS.md)
