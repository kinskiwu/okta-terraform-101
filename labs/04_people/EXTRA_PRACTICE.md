# People: extra practice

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

## group_memberships

Ticket: the team wants Jordan Lee in practice_users without a rule.

Build `okta_group_memberships.practice_users`, with `group_id` set to practice_users' ID and `users` a list holding Jordan Lee's ID.

Provider page: [`okta_group_memberships`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group_memberships.md).

Guard: it adds a staged test user to an empty group. The teardown empties the group again.

**Manage a group's members with one resource type only: this one or `okta_user_group_memberships`, never both at once.**

Expected plan: `1 to add`.

Check: **Directory > Groups > practice_users > People** lists Jordan Lee.

Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_group_memberships" "practice_users" {
  group_id = okta_group.practice_users.id
  users    = [okta_user.jordan_lee.id]
}
```

</details>

## user_group_memberships

Ticket: Sam Patel needs to join practice_users from the user's side.

Tear down the group_memberships exercise first.

Build `okta_user_group_memberships.sam_patel`, with `user_id` set to Sam Patel's ID and `groups` a list holding practice_users' ID.

Provider page: [`okta_user_group_memberships`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user_group_memberships.md).

Guard: it adds a staged test user to an empty group. The teardown empties the group again.

**Manage a group's members with one resource type only, never both at once.**

Expected plan: `1 to add`.

Check: **Directory > Groups > practice_users > People** lists Sam Patel.

Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_user_group_memberships" "sam_patel" {
  user_id = okta_user.sam_patel.id
  groups  = [okta_group.practice_users.id]
}
```

</details>

## linked_objects

Ticket: HR wants a mentor relationship: Alex Rivera mentors Sam Patel.

Build:

- `okta_link_definition.mentor`:
  - Primary: `mentor`, title `Mentor`, description `Person who guides a newer colleague`.
  - Associated: `mentee`, title `Mentee`, description `Newer colleague a mentor guides`.
- `okta_link_value.alex_rivera_mentor`, with Alex Rivera as the primary user and Sam Patel as the associated user.

Provider pages: [`okta_link_definition`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/link_definition.md), [`okta_link_value`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/link_value.md).

Guard: it links only staged test users.

- The primary side is the mentor, Alex Rivera. The associated side is the mentee, Sam Patel.
- `associated_user_ids` is a list, even for one user.
- A link definition cannot be changed, only replaced.
- Set `primary_name` in the value to a reference to the definition's `primary_name`. Terraform then creates the definition first.

Expected plan: `2 to add`.

Check: **Directory > Profile Editor > User (default)** lists Mentor and Mentee.

Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_link_definition" "mentor" {
  primary_name           = "mentor"
  primary_title          = "Mentor"
  primary_description    = "Person who guides a newer colleague"
  associated_name        = "mentee"
  associated_title       = "Mentee"
  associated_description = "Newer colleague a mentor guides"
}

resource "okta_link_value" "alex_rivera_mentor" {
  primary_name        = okta_link_definition.mentor.primary_name
  primary_user_id     = okta_user.alex_rivera.id
  associated_user_ids = [okta_user.sam_patel.id]
}
```

</details>

Back to [People](BASICS.md).
