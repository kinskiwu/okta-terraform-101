# Department groups: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Write the exercise's blocks into `test-tenant/practice.tf`, below its first line. Edit no other file.
- Do one exercise at a time. To tear it down, delete every line below the first line of `practice.tf`, run `terraform plan` and check it destroys exactly the exercise's count, then run `terraform apply`. One at a time, so the destroy count proves only that exercise goes.
- Each exercise names only its own blocks, `okta_group.practice_users`, the three test users and the root variables `var.org_name` and `var.base_url`, so its answer works after every later lab.
- Every scope is already granted from [Setup](../01_setup/BASICS.md).

## bulk_import

Ticket: two app groups made by hand, app_slack_users and app_github_users, should come under Terraform.

Build it in this order:

1. In the Admin Console, **Directory > Groups**, create app_slack_users and app_github_users, with no description, because `okta_group.app_groups` sets none: a description would show as `2 to change`.
2. Write a `locals` map from each group name to its Okta ID, one `import` block with `for_each` over the map, and `okta_group.app_groups` with `for_each` over the same map. In the `import` block, `to = okta_group.app_groups[each.key]` and `id = each.value`. Paste each group's ID into the map: open the group, and the page URL ends in its ID, as in [Import](../06_import/BASICS.md).
3. Run `terraform plan`, then `terraform apply`.

Provider page: [import block](https://developer.hashicorp.com/terraform/language/block/import). `for_each` in an `import` block needs Terraform 1.7 or later; the course requires 1.8.5.

Guard: both groups are new and empty.

Expected plan: `Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.` Apply: `2 imported`. Teardown: `2 to destroy`, which deletes both groups from Okta. They exist only for this exercise.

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
