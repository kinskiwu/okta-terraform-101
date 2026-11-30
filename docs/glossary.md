# Glossary

Every term the labs use, in Admin Console words. Each entry names the lab that introduces it.

### Admin role

The admin role assigned to the [service app](#service-app), the same roles you assign to people under Security > Administrators. A [scope](#scope) lets the app call an API; the role decides what it may change. The labs give the service app Super Administrator. Introduced in [setup](../labs/setup/README.md). Least-privilege roles are in [production.md](production.md).

### api_token

The older way to sign in the [provider](#provider): an [API token](https://developer.okta.com/docs/guides/create-an-api-token/main/) an admin makes in the Admin Console. It acts with the rights of the admin who made it. The labs use a [service app](#service-app) with a [private key](#private-key) instead, as the [provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md) recommend. Not used in any lab.

### apply

`terraform apply` shows the [plan](#plan), asks for `yes`, then makes the changes in Okta and records them in the [state file](#state-file). Introduced in [first_group](../labs/first_group/README.md). See [apply](https://developer.hashicorp.com/terraform/cli/commands/apply).

### Argument

A setting inside a block, written `name = value`, such as `status = "STAGED"`. It matches one field on an Admin Console form. Introduced in [users](../labs/users/README.md).

### Data source

A `data` block that reads an object Terraform does not manage, such as the built-in Everyone group, so other blocks can use its ID. Terraform never changes or deletes it. Introduced in [app](../labs/app/README.md). See [Data sources](https://developer.hashicorp.com/terraform/language/data-sources).

### depends_on

A setting that makes Terraform create one block only after another. Terraform ignores a rule's `priority` when it decides creation order, so the second policy rule depends on the first. Introduced in [global_session_policy](../labs/global_session_policy/README.md). See [depends_on](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on).

### destroy

`terraform destroy` deletes everything the configuration manages in Okta, after you type `yes`. Objects Terraform does not manage stay. The README uses it to [start over](../README.md#stuck) and [when you're finished](../README.md#when-youre-finished). See [destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy).

### Drift

A difference between Okta and the configuration, caused by an edit outside Terraform, such as a change in the Admin Console. `plan` shows it; `apply` puts Okta back. Introduced in [drift](../labs/drift/README.md).

### Escaped quotes

A `\"` inside a Terraform string. Terraform strings start and end with `"`, so a quote that belongs to the text, such as one in an Okta expression, gets a backslash in front. Introduced in [group_rules](../labs/group_rules/README.md). See [Strings and templates](https://developer.hashicorp.com/terraform/language/expressions/strings).

### fmt

`terraform fmt` rewrites the `.tf` files in the folder to Terraform's standard layout. It changes how the files look, never what they do. Introduced in [first_group](../labs/first_group/README.md). See [fmt](https://developer.hashicorp.com/terraform/cli/commands/fmt).

### for_each

A setting that makes one block create one object per item in a [map](#map). Adding an item adds an object; removing one deletes it. Introduced in [many_groups](../labs/many_groups/README.md). See [for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each).

### Generated config

The `.tf` file that `terraform plan -generate-config-out=generated.tf` writes for each [import block](#import-block) that has no matching resource block yet. It is a draft: tidy it, move it into the right file, then delete it. Introduced in [import](../labs/import/README.md). See [Generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration).

### HCL

HashiCorp Configuration Language, the language of `.tf` files: blocks, [arguments](#argument) and values. Introduced in [first_group](../labs/first_group/README.md). See [Configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Import block

An `import` block that brings an object made in the Admin Console under Terraform without changing it. It names the object's Okta ID and the [resource address](#resource-address) it gets. Introduced in [import](../labs/import/README.md). See [Import](https://developer.hashicorp.com/terraform/language/import).

### init

`terraform init` prepares the folder: it downloads the [provider](#provider) into `.terraform/` and checks it against the [lock file](#lock-file). Run it once per folder, and again after a provider pin changes. Introduced in [setup](../labs/setup/README.md). See [init](https://developer.hashicorp.com/terraform/cli/commands/init).

### Lock file

`.terraform.lock.hcl`, the file that records the exact provider build and its checksums. It is committed, so every learner downloads the same provider. Introduced in [first_group](../labs/first_group/README.md). See [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock).

### Map

A list of `key = value` pairs in braces, such as `{ engineering = "Engineering" }`. The key names each object inside Terraform; the value here is the group name in Okta. Introduced in [many_groups](../labs/many_groups/README.md). See [Types and values](https://developer.hashicorp.com/terraform/language/expressions/types).

### Moved block

A `moved` block that tells Terraform an object's [resource address](#resource-address) changed. `plan` then shows a move, and the Okta object keeps its ID. Without it, Terraform deletes the object and creates a new one. Introduced in [move_resources](../labs/move_resources/README.md). See [moved](https://developer.hashicorp.com/terraform/language/block/moved).

### Okta Expression Language

The expression syntax the Admin Console uses in group rules and profile mappings, such as `user.department == "Engineering"`. In a `.tf` file it sits inside a Terraform string, so its quotes become [escaped quotes](#escaped-quotes). Introduced in [group_rules](../labs/group_rules/README.md). See [Okta Expression Language](https://developer.okta.com/docs/reference/okta-expression-language/).

### OpenTofu

An open-source fork of Terraform ([OpenTofu FAQ](https://opentofu.org/faq/)). Most Terraform code runs on it unchanged, with the `tofu` command in place of `terraform` ([migration guide](https://opentofu.org/docs/intro/migration/)). The labs use Terraform.

### Output

An `output` block that prints a value after `apply`, such as group IDs. `terraform output` prints them again. Introduced in [many_groups](../labs/many_groups/README.md). See [Output values](https://developer.hashicorp.com/terraform/language/values/outputs).

### plan

`terraform plan` compares the configuration with Okta and lists what `apply` would add, change or destroy. It changes nothing. Introduced in [setup](../labs/setup/README.md). See [plan](https://developer.hashicorp.com/terraform/cli/commands/plan).

### Priority

The order Okta evaluates policies and rules in, 1 first, the same number the Admin Console shows on a policy page. Every lab rule sets it explicitly. Introduced in [app_sign_on_policy](../labs/app_sign_on_policy/README.md).

### Private key

The secret half of the key pair the [service app](#service-app) signs in with. Okta shows it once, when it is generated. It lives in `test-tenant/okta.pem`, which `.gitignore` keeps out of git. Introduced in [setup](../labs/setup/README.md).

### Provider

The plugin that teaches Terraform to talk to one product's API. These labs use `okta/okta`. `providers.tf` sets the allowed versions; the [lock file](#lock-file) holds the exact build. Introduced in [setup](../labs/setup/README.md). See [Providers](https://developer.hashicorp.com/terraform/language/providers).

### Reference

A way for one block to use another block's value, such as `okta_group.team["engineering"].id`. Terraform reads references to work out the order it creates objects in. Introduced in [app](../labs/app/README.md). See [References to values](https://developer.hashicorp.com/terraform/language/expressions/references).

### Removed block

A `removed` block that stops Terraform managing an object. With `destroy = false`, the object stays in Okta. Introduced in [move_resources](../labs/move_resources/README.md). See [removed](https://developer.hashicorp.com/terraform/language/block/removed).

### Resource

A `resource` block that describes one Okta object Terraform manages, such as a group. Its first label is the type, `okta_group`; its second is your name for it, `lab_admins`. Introduced in [first_group](../labs/first_group/README.md). See [Resources](https://developer.hashicorp.com/terraform/language/resources).

### Resource address

The name Terraform tracks an object by: type and name, such as `okta_group.lab_admins`, plus a key for [for_each](#for_each) blocks, such as `okta_group.team["sales"]`. `terraform state list` prints them. Introduced in [move_resources](../labs/move_resources/README.md). See [Resource addressing](https://developer.hashicorp.com/terraform/cli/state/resource-addressing).

### Scope

An Okta API permission granted to the [service app](#service-app) on its Okta API Scopes tab, such as `okta.groups.manage`. `providers.tf` asks for the same list. Introduced in [setup](../labs/setup/README.md).

### Service app

An API Services app integration that Terraform signs in as. It uses OAuth 2.0 client credentials with a [private key](#private-key), so no person signs in. Introduced in [setup](../labs/setup/README.md). See [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/).

### State file

`terraform.tfstate`, Terraform's record of which Okta object each [resource address](#resource-address) belongs to. Terraform writes it on `apply`. It holds object details, so `.gitignore` keeps it out of git. Introduced in [first_group](../labs/first_group/README.md). See [State](https://developer.hashicorp.com/terraform/language/state).

### Terraform

A tool that reads `.tf` files describing how Okta should look, then makes Okta match through the Okta API. Introduced in [setup](../labs/setup/README.md).

### terraform.tfvars

The file that holds your tenant's values for the credential [variables](#variable): org name, base URL, client ID and key ID. `.gitignore` keeps it out of git. Introduced in [setup](../labs/setup/README.md).

### validate

`terraform validate` checks the `.tf` files for mistakes such as a missing bracket or an unknown [argument](#argument). It does not contact Okta. Introduced in [first_group](../labs/first_group/README.md). See [validate](https://developer.hashicorp.com/terraform/cli/commands/validate).

### Variable

A `variable` block that names a value set outside the block that uses it, such as `team_groups`. A default value applies unless `terraform.tfvars` sets another. Introduced in [many_groups](../labs/many_groups/README.md). See [Input variables](https://developer.hashicorp.com/terraform/language/values/variables).
