# Group attribute: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Write the exercise's blocks into `test-tenant/practice.tf`, below its first line. Edit no other file.
- Do one exercise at a time. To tear it down, delete every line below the first line of `practice.tf`, run `terraform plan` and check it destroys exactly the exercise's count, then run `terraform apply`. One at a time, so the destroy count proves only that exercise goes.
- Each exercise names only its own blocks, `okta_group.practice_users`, the three test users and the root variables `var.org_name` and `var.base_url`, so its answer works after every later lab.
- Every scope is already granted from [Setup](../01_setup/BASICS.md).

## contractor_profile

Ticket: HR onboards contractors through agencies and needs a Contractor user type with an Agency attribute and a required first name.

Build:

- `okta_user_type.contractor` (name `contractor`, display name `Contractor`, description `People who work through an agency`)
- `okta_user_schema_property.contractor_agency` (index `agency`, title `Agency`, type `string`), scoped to the Contractor type with `user_type`
- `okta_user_base_schema_property.contractor_first_name` (index `firstName`, title `First name`, type `string`, required, master `PROFILE_MASTER`), scoped the same way

Provider pages: [`okta_user_type`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_type.md), [`okta_user_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_schema_property.md), [`okta_user_base_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_base_schema_property.md).

Guard: both properties are scoped to the Contractor type through `user_type`, so the default user profile is untouched, and no user has this type.

A base property can only change its permissions, `required` on `firstName` and `lastName`, or a `login` pattern, and its `title` and `type` must match Okta's values. Changing `unique`, `external_name` or `external_namespace` on a custom property deletes and recreates it, which loses its data.

Expected plan: `3 to add`. Check: **Directory > Profile Editor** lists Contractor, and its profile lists Agency.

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

# Scoped to the Contractor user type, so the default user profile is untouched.
resource "okta_user_base_schema_property" "contractor_first_name" {
  index     = "firstName"
  title     = "First name"
  type      = "string"
  required  = true
  master    = "PROFILE_MASTER"
  user_type = okta_user_type.contractor.id
}
```

</details>

Back to [Group attribute](BASICS.md).
