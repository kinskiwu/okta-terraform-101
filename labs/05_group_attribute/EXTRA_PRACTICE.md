# Group attribute: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Write the exercise's blocks into `test-tenant/practice.tf`, below its first line. Edit no other file.
- Do one exercise at a time, so the destroy count proves only that exercise goes.
- To tear an exercise down:
  1. Delete every line below the first line of `practice.tf`.
  2. Run `terraform plan`. Check it destroys exactly the exercise's count.
  3. Run `terraform apply`.
- Each exercise names only its own blocks, `okta_group.practice_users`, the three test users and the root variables `var.org_name` and `var.base_url`. That keeps its answer working after every later lab.
- Every scope is already granted from [Setup](../01_setup/BASICS.md).

## contractor_profile

Ticket: HR onboards contractors through agencies and needs a Contractor user type with an Agency attribute and a required first name.

Build:

- `okta_user_type.contractor` (name `contractor`, display name `Contractor`, description `People who work through an agency`)
- `okta_user_schema_property.contractor_agency` (index `agency`, title `Agency`, type `string`), scoped to the Contractor type: `user_type` takes the type's ID, `okta_user_type.contractor.id`
- `okta_user_base_schema_property.contractor_first_name` (index `firstName`, title `First name`, type `string`, `required = true`, `master = "PROFILE_MASTER"`), scoped the same way:
  - `master` says which source owns the value. `PROFILE_MASTER` means the Okta profile.
  - `firstName` already exists in every user profile. The base property takes over Okta's existing one for the Contractor type.
  - Terraform can change only its permissions, `required` on `firstName` and `lastName`, or a `login` pattern. Set `title` and `type` to Okta's current values ([`okta_user_base_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_base_schema_property.md)).

Provider pages: [`okta_user_type`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_type.md), [`okta_user_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_schema_property.md), [`okta_user_base_schema_property`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_base_schema_property.md).

Guard: both properties are scoped to the Contractor type through `user_type`. The default user profile is untouched. No user has this type.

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
