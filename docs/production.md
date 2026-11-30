# Production

How a real Okta Terraform setup differs from the labs. The labs keep one tenant, local files and a broad admin role so a learner can start fast. This page explains what changes; the repo does not build it.

## One folder per org

Each Okta org gets its own run folder, with its own credentials and state:

```
okta-terraform/
├── test-tenant/
│   ├── providers.tf
│   ├── variables.tf
│   ├── groups.tf
│   └── ...
└── prod-tenant/
    ├── providers.tf
    ├── variables.tf
    ├── groups.tf
    └── ...
```

A change lands in `test-tenant/` first, and reaches `prod-tenant/` only after it applies cleanly there. When the folders share many identical blocks, move those blocks into a [module](https://developer.hashicorp.com/terraform/language/modules) that both folders call, with variables for the values that differ. Okta's [Organize your Terraform configuration](https://developer.okta.com/docs/guides/terraform-organize-configuration/main/) guide covers both.

## Remote state with locking

The labs keep `terraform.tfstate` on one laptop. In production:

- Only one machine has local state, so nobody else can run Terraform for that org.
- The state file holds object details, so it belongs in access-controlled storage, not on a laptop.
- Two runs at once can corrupt state.

Store state in a [remote backend](https://developer.hashicorp.com/terraform/language/backend) that supports [state locking](https://developer.hashicorp.com/terraform/language/state/locking), such as HCP Terraform or the [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3) with `use_lockfile = true`. A lock lets one run at a time change the state.

## A secrets manager

The labs keep the private key in `okta.pem` and the client ID in `terraform.tfvars`. In production, keep the private key in a secrets manager such as HashiCorp Vault, or in your CI system's secret store, and pass it at run time. The provider reads `OKTA_API_PRIVATE_KEY`, `OKTA_API_PRIVATE_KEY_ID`, `OKTA_API_CLIENT_ID` and the other settings from environment variables ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)). Mark any variable that holds a secret `sensitive = true` so Terraform hides it in output ([sensitive values](https://developer.hashicorp.com/terraform/language/values/variables#sensitive-values-in-variables)).

## CI that applies after review

In production, people do not run `apply` from their laptops. A pipeline does:

1. A pull request runs `terraform fmt -check`, `terraform validate` and `terraform plan`, and posts the plan for review.
2. A reviewer reads the plan and approves.
3. The merge runs `terraform apply` on the reviewed plan.

The service app's credentials live only in the pipeline. See HashiCorp's [Running Terraform in automation](https://developer.hashicorp.com/terraform/tutorials/automation/automate-terraform).

## Custom least-privilege roles

The labs give the service app Super Administrator ([why](tenant_setup.md#admin-role)). In production, build a [custom admin role](https://help.okta.com/oie/en-us/content/topics/security/custom-admin-role/custom-admin-roles.htm) with only the permissions your configuration needs, scoped to the groups and apps Terraform manages, and assign it to the service app. Grant only the scopes those resources need. A new resource type then means three changes: a new scope on the app, the same scope in `providers.tf`, and the permission in the role ([Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/)).

## Rate limits

Every `plan` and `apply` reads each managed object from Okta. A large configuration can reach an Okta rate limit, and a reached limit also pauses other calls to that endpoint, such as user sign-in ([Okta rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/)). Four tools reduce the risk:

- **`max_api_capacity`** in the provider block sets the percentage of the org's rate limits, from 1 to 100, that Terraform may use ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)). Terraform pauses when it reaches it, until usage drops.
- **Application Rate Limits** on the service app's tab caps the app as a percentage of the org's limits. All clients of the app share it. When it is reached, Okta returns HTTP 429 and Terraform stops ([Okta rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/)).
- **Saved plans.** `terraform plan -out=okta.tfplan` reads Okta once and saves the plan; `terraform apply okta.tfplan` applies exactly that plan with no second read ([apply](https://developer.hashicorp.com/terraform/cli/commands/apply)). Apply it soon after you make it, before anything changes in Okta.
- **`-refresh=false`** skips reading Okta and trusts the state file ([plan](https://developer.hashicorp.com/terraform/cli/commands/plan)). It is safe only when no admins or other apps change the objects Terraform manages, so the state file still matches Okta ([Okta rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/)). Otherwise Terraform ignores those changes and the plan can be wrong. Okta's guide prints the flag as `-refresh-false`; the flag is `-refresh=false`.

## Never edit managed objects in the console

A console edit to a Terraform-managed object is [drift](../labs/drift/README.md): the next `apply` undoes it. Every change to a managed object goes through code review and the pipeline. Admins can still read those objects in the console, and manage objects Terraform does not.
