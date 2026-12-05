# Production

The labs use one tenant, local files and a broad admin role, so you can start fast. At work, each company designs its setup around its own needs and tools, so no two look the same. This page names the ideas worth looking up. The repo builds none of it.

## Environments

Many teams try a change in a non-production org first, often called development, test or preview. Okta offers [preview (sandbox) orgs](https://developer.okta.com/docs/concepts/okta-organizations/). The labs' `test-tenant/` is like that org.

Environments usually share code but keep separate state and credentials. Look up [modules](https://developer.hashicorp.com/terraform/language/modules) and Okta's [Organize your Terraform configuration](https://developer.okta.com/docs/guides/terraform-organize-configuration/main/). A `moved` block in a shared module stays until every environment has applied it ([refactoring](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)).

## How a change moves

A common flow: a pull request runs `terraform fmt -check`, `terraform validate` and `terraform plan`, someone reviews the plan, then `apply` runs. Where and when `apply` runs differs by team ([Running Terraform in automation](https://developer.hashicorp.com/terraform/tutorials/automation/automate-terraform)). A saved plan and `-auto-approve` apply with no prompt, so review comes first ([apply](https://developer.hashicorp.com/terraform/cli/commands/apply)).

To roll back, change the code back and apply. Terraform has no undo ([HashiCorp apply tutorial](https://developer.hashicorp.com/terraform/tutorials/cli/apply)).

## Provider versions

The labs pin the provider to one version, 8.0.0, so every learner runs the version the labs were tested on. A shared project usually allows a range such as `~> 8.0`, which takes new 8.x releases and blocks 9.0, and commits `.terraform.lock.hcl` so everyone gets the same build until someone runs `terraform init -upgrade` ([version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints), [dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)).

## State and secrets

- Shared projects keep state in a [remote backend](https://developer.hashicorp.com/terraform/language/backend) with [state locking](https://developer.hashicorp.com/terraform/language/state/locking). State holds secrets in plain text ([sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data)).
- The service app's private key goes in a secrets manager or the CI system's secret store, not a file. The provider reads it from environment variables such as `OKTA_API_PRIVATE_KEY` ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)).

## Custom least-privilege roles

The labs give the service app Super Administrator ([why](tenant_setup.md#admin-role)). At work, look up [custom admin roles](https://help.okta.com/oie/en-us/content/topics/security/custom-admin-role/custom-admin-roles.htm) and resource sets, so the app can change only what Terraform manages. Each new resource type then needs a scope on the app, the same scope in `providers.tf`, and the matching permission ([Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/)).

## Rate limits

Every `plan` and `apply` reads each managed object from Okta, so a large configuration can reach a rate limit. See Okta's [rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/) and `max_api_capacity` in the [provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md). The guide prints `-refresh-false`; the correct flag is `-refresh=false` ([plan](https://developer.hashicorp.com/terraform/cli/commands/plan)). It is safe only when nothing else changes the objects Terraform manages.

## What belongs in Terraform at work

- Okta recommends managing each type of object with Terraform or the Admin Console, not both ([Okta Terraform overview](https://developer.okta.com/docs/guides/terraform-overview/main/)). A console edit to a managed object is [drift](../labs/drift/README.md).
- Users often come from an HR system or directory, the [profile source](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-about-profile-sourcing.htm). Terraform then manages groups, group rules, apps and policies.
- Okta recommends assigning apps to groups rather than users ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)).

## Deprovision users before you delete them

If Terraform manages users, set `status = "DEPROVISIONED"` and apply before you remove the resource ([`okta_user`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user.md)). Okta can't undo a user deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)).

## Adopt an existing tenant

Look up `import` blocks, as in the [import lab](../labs/import/README.md), and `-generate-config-out` ([generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration)). Okta's guide advises against importing users ([Okta import guide](https://developer.okta.com/docs/guides/terraform-import-existing-resources/main/)).

## Tools

Teams pick tools to fit their needs. Some you will see:

- [OpenTofu](https://opentofu.org/) aims to stay compatible with Terraform configurations, and its [registry](https://search.opentofu.org/provider/okta/okta/latest) carries the same `okta/okta` provider.
- [Pulumi](https://www.pulumi.com/registry/packages/okta/) has an Okta provider for code in general-purpose languages.
- [Terragrunt](https://terragrunt.com/) runs Terraform or OpenTofu across many folders and cuts repeated configuration.
- [Atlantis](https://www.runatlantis.io/) and [OpenTaco](https://opentaco.dev/) run plan and apply from pull requests.
- [HCP Terraform](https://developer.hashicorp.com/terraform/cloud-docs) stores state and can run plans on pull requests.

**TL;DR: production setups differ by company. Learn these ideas, then fit them to your team's needs and tools.**
