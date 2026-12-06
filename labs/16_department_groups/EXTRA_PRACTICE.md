# Department groups: extra practice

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

## bulk_import

Ticket: two app groups made by hand, app_slack_users and app_github_users, should come under Terraform.

Build it in this order:

1. In the Admin Console, open **Directory > Groups**. Click **Add group**. Name it app_slack_users. Leave the description empty. Click **Save**. Repeat for app_github_users. `okta_group.app_groups` sets no description. A description would show as `2 to change`.
2. Write these blocks:
   - a `locals` map from each group name to its Okta ID
   - one `import` block with `for_each` over the map, where `to = okta_group.app_groups[each.key]` and `id = each.value`
   - `okta_group.app_groups` with `for_each` over the same map

   Paste each group's ID into the map. Open the group: the page URL ends in its ID, as in [Import](../06_import/BASICS.md).
3. Run `terraform plan`, then `terraform apply`.

Provider page: [import block](https://developer.hashicorp.com/terraform/language/block/import). `for_each` in an `import` block needs Terraform 1.7 or later. The course requires 1.8.5.

Guard: both groups are new and empty.

Expected plan: `Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.`

Apply: `2 imported`.

Teardown: `2 to destroy`. It deletes both groups from Okta. They exist only for this exercise.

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
