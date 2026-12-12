# Department groups: extra practice

Every exercise follows [How extra practice works](../README.md#how-extra-practice-works).

## bulk_import

Ticket: two app groups made by hand, app_slack_users and app_github_users, should come under Terraform.

Build it in this order:

1. Make both groups in the Admin Console as in [Import](../06_import/BASICS.md) step 1: names app_slack_users and app_github_users, no description. `okta_group.app_groups` sets no description. A description would show as `2 to change`.
2. Write these blocks:
   - a `locals` map from each group name to its Okta ID
   - one `import` block with `for_each` over the map, where `to = okta_group.app_groups[each.key]` and `id = each.value`
   - `okta_group.app_groups` with `for_each` over the same map

   Paste each group's ID into the map. Copy each ID as in [Import](../06_import/BASICS.md).
3. Run `terraform plan`, then `terraform apply`.

Provider page: [import block](https://developer.hashicorp.com/terraform/language/block/import).

Guard: both groups are new and empty.

Expected plan: `Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.`

Apply: `2 imported`.

Teardown: `2 to destroy`.

<details>
<summary>Answer</summary>

```hcl
locals {
  console_groups = {
    app_slack_users  = "paste-slack-group-id-here"
    app_github_users = "paste-github-group-id-here"
  }
}

import {
  for_each = local.console_groups
  to       = okta_group.app_groups[each.key]
  id       = each.value
}

resource "okta_group" "app_groups" {
  for_each = local.console_groups

  name = each.key
}
```

</details>

Back to [Department groups](BASICS.md).
