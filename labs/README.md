# Labs

Do the labs in this order: each builds on the one before. The folders are numbered in the same order.

Run every Terraform command in `test-tenant/`, your project. Each lab page says what to write in which file. Each lab except Drift has an `answer/` folder that holds the complete files as they stand after that lab; copying one in is safe but replaces your version. The Import a group lab's `imports.tf` answer still needs your group ID.

| Lab | What you see when it works |
|---|---|
| [Setup](01_setup/README.md) | `terraform plan` in `test-tenant/` reads your configuration and reports no changes. |
| [Your first group](02_first_group/README.md) | One group, dept_it, appears in the Admin Console. |
| [More groups](03_many_groups/README.md) | Three more department groups, one block each, appear in the Admin Console. An output prints all four department IDs. |
| [Test users](04_users/README.md) | Three staged test users with a department appear under Directory > People. |
| [Group rules](05_group_rules/README.md) | A group rule places users into a department group by department. |
| [Import a group](06_import/README.md) | A group made by hand in the Admin Console comes under Terraform. `plan` then shows no changes. |
| [OIDC app](07_app/README.md) | An OpenID Connect (OIDC) web app named Salesforce is assigned to its own group. A [data source](../docs/glossary.md#data-source) reads a group that Terraform does not manage. |
| [App sign-on policy](08_app_sign_on_policy/README.md) | The lab app uses its own app sign-on policy. The policy's page shows its rules in the order you set. |
| [Global session policy](09_global_session_policy/README.md) | A global session policy for one department group sits at priority 1, with two rules in order. |
| [Move and remove resources](10_move_resources/README.md) | dept_marketing is renamed dept_growth and keeps its ID. The imported group leaves Terraform and stays in Okta. |
| [Drift](11_drift/README.md) | A console edit to a group that Terraform manages shows in `plan`. `apply` puts it back. |
| [Group attribute](12_group_attribute/README.md) | Every group Terraform manages carries a custom Managed by Terraform attribute on its profile. |
| [SAML app](13_saml_app/README.md) | A SAML app, Zendesk, with placeholder service provider addresses is assigned to its own group. |
