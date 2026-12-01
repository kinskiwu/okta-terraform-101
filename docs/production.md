# Production

The labs use one tenant, local files and a broad admin role, so you can start fast. Real projects vary. This page describes one common pattern and links to the official guides for the detail. The repo builds none of it.

## Environments

Many teams test a change in a separate Okta org before it reaches the production org. That org is often called development, test or preview. Okta customers can get a [preview (sandbox) org](https://developer.okta.com/docs/concepts/okta-organizations/) for this. The labs' `test-tenant/` plays that role.

Each environment has its own state and its own service app credentials, so a mistake in development can't reach production. The code is shared: every environment runs the same configuration, and only values such as the org name differ. One layout:

```
okta-terraform/
├── modules/          # shared code: groups, apps, policies
├── development/      # calls the modules with development values
└── production/       # calls the same modules with production values
```

Other layouts work too. Okta's [Organize your Terraform configuration](https://developer.okta.com/docs/guides/terraform-organize-configuration/main/) covers folders and [modules](https://developer.hashicorp.com/terraform/language/modules).

When environments share a module:

- A change to a local module reaches every environment at its next plan. To make production wait, point it at a fixed module version, such as a Git tag with `?ref=` ([module sources](https://developer.hashicorp.com/terraform/language/modules/sources)).
- A `moved` block in the module stays until every environment has applied it. An environment that has not applied it would delete the object and create a new one ([refactoring](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)).

## How a change moves

A common flow:

1. A pull request runs `terraform fmt -check`, `terraform validate` and `terraform plan`, and posts the plan for review.
2. After review, the change applies to development. Someone checks the result in that org.
3. The same change applies to production, from its own reviewed plan.

Teams differ in when the pipeline applies: on merge, from a pull request comment, or from a release branch. Many keep production credentials only in the pipeline, so no one applies production from a laptop. `terraform apply okta.tfplan` and `-auto-approve` apply with no prompt, so the review has to happen before that step ([apply](https://developer.hashicorp.com/terraform/cli/commands/apply)). See HashiCorp's [Running Terraform in automation](https://developer.hashicorp.com/terraform/tutorials/automation/automate-terraform).

Provider upgrades take the same path. Run `terraform init -upgrade` in a branch, review the `.terraform.lock.hcl` diff and the provider's changelog, and apply to development first ([dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)).

To roll back, revert the commit and apply it the same way. Terraform has no undo ([HashiCorp apply tutorial](https://developer.hashicorp.com/terraform/tutorials/cli/apply)). Objects that were deleted and created again get new IDs, and deleted users can't come back ([what deletes a real object](concepts.md#what-deletes-a-real-object)).

## Remote state

The labs keep `terraform.tfstate` on one laptop. A shared project keeps state in a [remote backend](https://developer.hashicorp.com/terraform/language/backend) that supports [state locking](https://developer.hashicorp.com/terraform/language/state/locking), so only one run changes it at a time. Examples are HCP Terraform, which stores state for you, and the [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3) with `use_lockfile = true`. State holds secrets, such as an app's client secret, in plain text, so limit who can read it ([sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data)).

## Secrets

The labs keep the private key in `okta.pem` and the client ID in `terraform.tfvars`. In production, keep the key in a secrets manager or your CI system's secret store. The pipeline passes it to the provider in environment variables such as `OKTA_API_PRIVATE_KEY` ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)).

Anyone with the key, its key ID and the client ID can call the Okta API as the service app. They get its admin role and scopes ([Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/)). To replace a key, see [private key](tenant_setup.md#private-key). `sensitive = true` on a variable hides its value in output, not in state ([sensitive values](https://developer.hashicorp.com/terraform/language/values/variables#sensitive-values-in-variables)).

## Custom least-privilege roles

The labs give the service app Super Administrator ([why](tenant_setup.md#admin-role)). In production, give it a [custom admin role](https://help.okta.com/oie/en-us/content/topics/security/custom-admin-role/custom-admin-roles.htm) with only the permissions your configuration needs, on a resource set that holds only the groups and apps Terraform manages. Grant only the scopes those resources need. A new resource type then needs three changes: a new scope on the app, the same scope in `providers.tf`, and the permission in the role ([Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/)).

## Rate limits

Every `plan` and `apply` reads each managed object from Okta. A large configuration can reach a rate limit, which also slows other calls to that API, such as user sign-in. `max_api_capacity` in the provider block caps the share of the limit Terraform uses ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)). Okta's [rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/) covers the rest. Skip the refresh only when no admins or other apps change the objects Terraform manages. The guide prints that flag as `-refresh-false`; the correct flag is `-refresh=false` ([plan](https://developer.hashicorp.com/terraform/cli/commands/plan)).

## What belongs in Terraform at work

- Okta recommends managing each type of object with Terraform or the Admin Console, not both ([Okta Terraform overview](https://developer.okta.com/docs/guides/terraform-overview/main/)). A console edit to a managed object is [drift](../labs/drift/README.md), and the next apply undoes it.
- In most orgs an HR system or directory is the [profile source](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-about-profile-sourcing.htm) for users. Leave users to it, and manage groups, group rules, apps and policies in Terraform. The labs create three users only so the group rule has someone to place.
- If Terraform manages some user fields while a profile source owns others, `custom_profile_attributes_to_ignore` on `okta_user` leaves the named custom fields alone ([`okta_user`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user.md)).
- Assign apps to groups rather than users, to stay under rate limits ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)).

## Deprovision users before you delete them

If Terraform manages users, set `status = "DEPROVISIONED"` and apply before you remove the resource ([`okta_user`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user.md)). A deactivated user can be reactivated. A deleted user can't ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)).

## Adopt an existing tenant

Write `import` blocks for the objects you want to manage, as in the [import lab](../labs/import/README.md). Draft the code with `-generate-config-out` ([generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration)) and read each plan before you apply: a block that differs from the object changes it. Okta's guide advises against importing users ([Okta import guide](https://developer.okta.com/docs/guides/terraform-import-existing-resources/main/)).

## Other tools

Terraform is one way to manage Okta as code. [OpenTofu](https://opentofu.org/) aims to stay compatible with Terraform configurations, and its [registry](https://search.opentofu.org/provider/okta/okta/latest) carries the same `okta/okta` provider. [Pulumi](https://www.pulumi.com/registry/packages/okta/) has an Okta provider for code in general-purpose languages. Environments, reviewed changes and least privilege apply whichever tool you use.

**TL;DR: test each change in a development org, then apply the same reviewed code to production, with state and secrets kept off laptops.**
