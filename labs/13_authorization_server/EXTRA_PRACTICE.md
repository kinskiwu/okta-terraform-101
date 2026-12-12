# Authorization server: extra practice

Every exercise follows [How extra practice works](../README.md#how-extra-practice-works).

## group_reader_role

Ticket: the help desk wants a role that can read one group.

Build `okta_resource_set.practice_users_set` (label `practice_users_set`, description `Only the practice_users group`, one resource: the practice_users group) and `okta_admin_role_custom.group_reader` (label `group_reader`, description `Can read groups and nothing else`, permission `okta.groups.read`).

Provider page: [`okta_resource_set`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/resource_set.md), [`okta_admin_role_custom`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/admin_role_custom.md).

Guard: the role is never assigned to anyone, so it grants nothing. This course never assigns an admin role.

`resources` takes API URLs, such as `https://<org>.<base_url>/api/v1/groups/<group ID>`. Build the URL with `${}` from `var.org_name`, `var.base_url` and the group's ID. In a string, `${...}` inserts a Terraform value, as `"${path.module}/okta.pem"` does in `providers.tf`.

Expected plan: `2 to add`.

Check: **Security > Administrators** lists group_reader on the **Roles** tab and practice_users_set on the **Resources** tab.

Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_resource_set" "practice_users_set" {
  label       = "practice_users_set"
  description = "Only the practice_users group"
  resources   = ["https://${var.org_name}.${var.base_url}/api/v1/groups/${okta_group.practice_users.id}"]
}

# Never assigned to anyone, so it grants nothing.
resource "okta_admin_role_custom" "group_reader" {
  label       = "group_reader"
  description = "Can read groups and nothing else"
  permissions = ["okta.groups.read"]
}
```

</details>

Back to [Authorization server](BASICS.md).
