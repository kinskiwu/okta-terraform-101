# Production

How a real Okta Terraform setup differs from the labs. The labs use one tenant, local files and a broad admin role, so you can start fast. This page explains what changes in production. The repo does not build any of it.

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

1. A change goes into `test-tenant/` first.
2. It goes into `prod-tenant/` only after it applies without errors in `test-tenant/`.

The two folders often hold many identical blocks. Move those blocks into a [module](https://developer.hashicorp.com/terraform/language/modules): a folder of `.tf` files that both folders call. Pass the values that differ as variables. Okta's [Organize your Terraform configuration](https://developer.okta.com/docs/guides/terraform-organize-configuration/main/) guide covers folders and modules.

## Remote state with locking

The labs keep `terraform.tfstate` on one laptop. In production, that causes three problems:

- Only the machine that holds the state file can run Terraform for that org.
- The state file holds object details in plain text, including secrets such as an app's client secret, so it needs access-controlled storage, not a laptop.
- Two runs at the same time can corrupt the state file.

Store state in a [remote backend](https://developer.hashicorp.com/terraform/language/backend): a shared service that holds the state file. Choose one that supports [state locking](https://developer.hashicorp.com/terraform/language/state/locking), such as HCP Terraform or the [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3) with `use_lockfile = true` (Terraform 1.10 or later). A lock lets only one run at a time change the state.

## A secrets manager

The labs keep the private key in `okta.pem` and the client ID in `terraform.tfvars`. In production:

- Keep the private key in a secrets manager, such as HashiCorp Vault, or in the secret store of your continuous integration (CI) system. A CI system runs Terraform for you, as in [CI that applies after review](#ci-that-applies-after-review). Pass the key to Terraform at run time.
- The provider reads `OKTA_API_PRIVATE_KEY`, `OKTA_API_PRIVATE_KEY_ID`, `OKTA_API_CLIENT_ID` and its other settings from environment variables ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)).
- Mark any variable that holds a secret `sensitive = true`. Terraform then hides its value in output ([sensitive values](https://developer.hashicorp.com/terraform/language/values/variables#sensitive-values-in-variables)). The value is still stored in state and plan files ([Sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data)).

## CI that applies after review

In production, people do not run `apply` from their laptops. A CI pipeline runs it instead:

1. A pull request runs `terraform fmt -check`, `terraform validate` and `terraform plan`, and posts the plan for review.
2. A reviewer reads the plan and approves.
3. The merge runs `terraform apply` on the reviewed plan.

The service app's credentials exist only in the pipeline. See HashiCorp's [Running Terraform in automation](https://developer.hashicorp.com/terraform/tutorials/automation/automate-terraform).

## Custom least-privilege roles

The labs give the service app Super Administrator ([why](tenant_setup.md#admin-role)). In production:

1. Build a [custom admin role](https://help.okta.com/oie/en-us/content/topics/security/custom-admin-role/custom-admin-roles.htm) with only the permissions your configuration needs.
2. Create a resource set that holds only the groups and apps that Terraform manages.
3. Assign the role, with that resource set, to the service app.
4. Grant the app only the scopes those resources need.

A new resource type then needs three changes ([Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/)):

- a new scope on the app
- the same scope in `providers.tf`
- the permission in the custom role

## Rate limits

Every `plan` and `apply` reads each managed object from Okta. A large configuration can reach an Okta rate limit. A reached limit also pauses other calls to that endpoint, such as user sign-in ([Okta rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/)).

Four tools reduce the risk:

- **`max_api_capacity`** in the provider block sets the percentage of the org's rate limits, from 1 to 100, that Terraform may use ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)). When Terraform reaches it, Terraform pauses until usage drops.
- **Application Rate Limits**, a tab on the service app, caps the app at a percentage of the org's limits. All clients of the app share this cap. When the app reaches it, Okta returns HTTP 429 and Terraform stops ([Okta rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/)).
- **Saved plans.** `terraform plan -out=okta.tfplan` reads Okta once and saves the plan. `terraform apply okta.tfplan` applies exactly that plan, without reading Okta again ([apply](https://developer.hashicorp.com/terraform/cli/commands/apply)). Apply it soon after you make it, before anything changes in Okta. A saved plan holds the same secrets as state, in plain text ([plan](https://developer.hashicorp.com/terraform/cli/commands/plan)), so store it as you store state.
- **`-refresh=false`** skips reading Okta and trusts the state file ([plan](https://developer.hashicorp.com/terraform/cli/commands/plan)). Use it only when no admins or other apps change the objects Terraform manages, so the state file still matches Okta ([Okta rate limit guide](https://developer.okta.com/docs/guides/terraform-design-rate-limits/main/)). Otherwise Terraform misses those changes and the plan can be wrong. Okta's guide prints the flag as `-refresh-false`. The correct flag is `-refresh=false`.

## Never edit managed objects in the console

A console edit to an object that Terraform manages is [drift](../labs/drift/README.md). The next `apply` undoes it. Send every change to a managed object through code review and the pipeline. Admins can still view those objects in the console. They can also manage objects that Terraform does not manage.
