# Production

The labs use one tenant, local files and a broad admin role, so you can start fast. Production setups differ by company. This page names the ideas worth looking up; the labs build none of them.

## Environments

Many teams try a change in a non-production org first, such as an Okta [preview (sandbox) org](https://developer.okta.com/docs/concepts/okta-organizations/). The labs' `test-tenant/` plays that part.

Environments usually share code but keep separate state and credentials. Look up [modules](https://developer.hashicorp.com/terraform/language/modules) and Okta's [Organize your Terraform configuration](https://developer.okta.com/docs/guides/terraform-organize-configuration/main/). A `moved` block in a shared module stays until every environment has applied it ([refactoring](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)).

## How a change moves

A common flow: a pull request runs `terraform fmt -check`, `terraform validate` and `terraform plan`, someone reviews the plan, then `apply` runs. Where and when `apply` runs differs by team ([Running Terraform in automation](https://developer.hashicorp.com/terraform/tutorials/automation/automate-terraform)). A saved plan and `-auto-approve` apply with no prompt, so review comes first ([apply](https://developer.hashicorp.com/terraform/cli/commands/apply)).

## State and secrets

- Shared projects keep state in a [remote backend](https://developer.hashicorp.com/terraform/language/backend) with [state locking](https://developer.hashicorp.com/terraform/language/state/locking). State holds secrets in plain text ([sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)). Keys Terraform generates, such as the tls key in the Identity providers lab, are in state too.
- The service app's private key goes in a secrets manager or the CI system's secret store, not a file. The provider reads it from environment variables such as `OKTA_API_PRIVATE_KEY` ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)).

## Custom least-privilege roles

The labs grant every scope in `providers.tf` at once so no lab stops for a scope step, and give the service app Super Administrator; step 4 of [Setup](../labs/01_setup/BASICS.md) says why. At work, grant only the scopes a project uses, and look up [custom admin roles](https://help.okta.com/oie/en-us/content/topics/security/custom-admin-role/custom-admin-roles.htm) and resource sets, so the app can change only what Terraform manages. Each new resource type then needs a scope on the app, the same scope in `providers.tf`, and the matching role permission.

## Rate limits

Every `plan` and `apply` reads each managed object from Okta, so a large configuration can reach a rate limit. See Okta's [rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/) and `max_api_capacity` in the [provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md). The guide's apply step prints `-refresh-false`; the flag is `-refresh=false` ([plan](https://developer.hashicorp.com/terraform/cli/commands/plan)). Skip the refresh only when nothing else changes the objects Terraform manages.

## What belongs in Terraform at work

- Okta recommends managing each type of object with Terraform or the Admin Console, not both ([Okta Terraform overview](https://developer.okta.com/docs/guides/terraform-overview/main/)). A console edit to a managed object is [drift](../labs/08_drift/BASICS.md).
- Users often come from an HR system or directory, the [profile source](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-about-profile-sourcing.htm). Terraform then manages groups, group rules, apps and policies.
- Okta recommends assigning apps to groups rather than users ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)).

## Deprovision users before you delete them

If Terraform manages users, set `status = "DEPROVISIONED"` and apply before you remove the resource ([`okta_user`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user.md)). You can reactivate a deactivated user, but Okta can't undo a user deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)).

## Adopt an existing tenant

Look up `import` blocks, as in the [import lab](../labs/06_import/BASICS.md), and `-generate-config-out` ([generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration)). Import many objects with one `import` block and `for_each`, as in the [Department groups extra practice](../labs/16_department_groups/EXTRA_PRACTICE.md). Okta's guide advises against importing users ([Okta import guide](https://developer.okta.com/docs/guides/terraform-import-existing-resources/main/)).

## Tools

Some tools you will see:

- [OpenTofu](https://opentofu.org/) is a fork of Terraform that runs most Terraform code unchanged ([migration guide](https://opentofu.org/docs/intro/migration/)). Its [registry](https://search.opentofu.org/provider/okta/okta/latest) carries the same `okta/okta` provider.
- [Pulumi](https://www.pulumi.com/registry/packages/okta/) has an Okta provider for code in general-purpose languages.
- [Terragrunt](https://terragrunt.com/) runs Terraform or OpenTofu across many folders and cuts repeated configuration.
- [Atlantis](https://www.runatlantis.io/) and [OpenTaco](https://opentaco.dev/) run plan and apply from pull requests.
- [HCP Terraform](https://developer.hashicorp.com/terraform/cloud-docs) stores state and can run plans on pull requests ([VCS](https://developer.hashicorp.com/terraform/cloud-docs/vcs)).

**TL;DR: production setups differ by company. Learn these ideas, then fit them to your team.**
