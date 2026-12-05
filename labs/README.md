# Labs

Do the labs in this order: each builds on the one before. Each folder holds `BASICS.md`, the lab; most also hold `EXTRA_PRACTICE.md`, optional exercises with less help. Labs that change files keep the finished files in `answer/`, and the lab step that writes the code ends with the `cp` lines that copy them into [`test-tenant/`](../test-tenant/README.md). Copying an answer is safe but replaces your version.

Copying every lab's `answer/` in order does not do these steps for you:

- Do Setup and Drift in full: they have no `answer/`.
- In Import, create app_zoom_users in the Admin Console and paste its ID into `imports.tf`, then delete `imports.tf` after `apply`.
- In Move and remove, Department groups and Organize by console menu, delete `moves.tf` after `apply`.
- In Network zones, add the `office_cidr` line to `terraform.tfvars`.
- In Identity providers, run `terraform init`.
- In Organize by console menu, run `mkdir directory`, copy the files in `answer/directory/` into it, delete `directory_groups.tf`, `directory_group_rules.tf` and `directory_profile_editor.tf`, and run `terraform init`.

| Lab | What you see when it works |
|---|---|
| [Setup](01_setup/BASICS.md) | `terraform plan` in `test-tenant/` reads your configuration and reports no changes. |
| [Groups](02_groups/BASICS.md) | Four department groups appear in the Admin Console, and an output prints their IDs. |
| [Change and delete](03_change_and_delete/BASICS.md) | You change, replace and delete a group, and practice_users is ready for extra practice. |
| [People](04_people/BASICS.md) | Three staged test users appear under **Directory > People**, and a group rule places one in dept_engineering. |
| [Group attribute](05_group_attribute/BASICS.md) | Every group Terraform manages shows Managed by Terraform on its profile. |
| [Import](06_import/BASICS.md) | A group made in the Admin Console comes under Terraform, and `plan` shows no changes. |
| [Move and remove](07_move_and_remove/BASICS.md) | dept_marketing is renamed dept_growth and keeps its ID; the imported group leaves Terraform and stays in Okta. |
| [Drift](08_drift/BASICS.md) | A console edit to a managed group shows in `plan`, and `apply` puts it back. |
| [Apps](09_apps/BASICS.md) | An OIDC web app named Salesforce is assigned to its own group; a data source reads the Everyone group. |
| [Console-owned settings](10_console_owned_settings/BASICS.md) | A redirect URI added in the console stays, and `plan` shows no changes. |
| [Sign-on policies](11_sign_on_policies/BASICS.md) | Salesforce uses its own app sign-on policy, with rules in the order you set. |
| [Network zones](12_network_zones/BASICS.md) | An IP zone takes its range from a variable, and a bad value fails before any change. |
| [Authorization server](13_authorization_server/BASICS.md) | Expense API has a scope, a claim, a policy and a rule, and Terraform refuses to delete it. |
| [Identity providers](14_identity_providers/BASICS.md) | A SAML IdP with a test certificate exists, and no routing rule uses it. |
| [Branding](15_branding/BASICS.md) | A new brand has its own theme colors, and no domain uses it. |
| [Department groups](16_department_groups/BASICS.md) | One block makes the four department groups, and `plan` shows only moves. |
| [Organize by console menu](17_organize_by_console_menu/BASICS.md) (optional) | The Directory files move into a `directory/` module, and `plan` shows only moves. |

When you finish, see [When you're done](../README.md#when-youre-done).
