# Group attribute: extra practice

Every exercise follows [How extra practice works](../README.md#how-extra-practice-works).

## contractor_profile

Ticket: HR onboards contractors through agencies and needs a Contractor user type with an Agency attribute and a required first name.

Build:

- `okta_user_type.contractor` (name `contractor`, display name `Contractor`, description `People who work through an agency`)
- `okta_user_schema_property.contractor_agency` (index `agency`, title `Agency`, type `string`), scoped to the Contractor type: `user_type` takes the type's ID, `okta_user_type.contractor.id`
- `okta_user_base_schema_property.contractor_first_name` (index `firstName`, title `First name`, type `string`, `required = true`), scoped the same way:
  - `firstName` already exists in every user profile. The base property takes over Okta's existing one for the Contractor type.
  - Terraform can change only its permissions, `required` on `firstName` and `lastName`, or a `login` pattern. Set `title` and `type` to Okta's current values.

Provider pages: [`okta_user_type`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_type.md), [`okta_user_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_schema_property.md), [`okta_user_base_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_base_schema_property.md).

Guard: no user has the Contractor type.

Expected plan: `3 to add`.

The plan right after `apply` sometimes shows `1 to change` on `contractor_first_name`. That change reaches no user, because no user has the Contractor type. The teardown removes it.

Check: **Directory > Profile Editor** lists Contractor, and its profile lists Agency.

Teardown: `3 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_user_type" "contractor" {
  name         = "contractor"
  display_name = "Contractor"
  description  = "People who work through an agency"
}

resource "okta_user_schema_property" "contractor_agency" {
  index     = "agency"
  title     = "Agency"
  type      = "string"
  user_type = okta_user_type.contractor.id
}

resource "okta_user_base_schema_property" "contractor_first_name" {
  index     = "firstName"
  title     = "First name"
  type      = "string"
  required  = true
  user_type = okta_user_type.contractor.id
}
```

</details>

Back to [Group attribute](BASICS.md).
