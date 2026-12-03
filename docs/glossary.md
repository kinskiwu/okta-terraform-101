# Glossary

Each term the labs use, explained in Admin Console words. Entries are in alphabetical order. Each entry names the lab that introduces it.

### Admin role

The admin role you assign to the [service app](#service-app). These are the same roles you assign to people under Security > Administrators. A [scope](#scope) lets the app call an Okta API. The role decides which objects the app may change. The labs give the service app Super Administrator. Introduced in [setup](../labs/setup/README.md). Least-privilege roles are in [production.md](production.md).

### api_token

An older way for the [provider](#provider) to sign in to Okta: an [API token](https://developer.okta.com/docs/guides/create-an-api-token/main/) that an admin creates in the Admin Console. The token acts with the rights of the admin who created it. The labs use a [service app](#service-app) with a [private key](#private-key) instead, as the [provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md) recommend. Not used in any lab.

### App sign-on policy

An Okta policy that sets the checks a user passes before opening an app, such as how many factors. The Admin Console calls it an authentication policy, under Security > Authentication Policies. In Terraform it is `okta_app_signon_policy` ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy.md)). Introduced in [app](../labs/app/README.md). See [which Okta policy applies](concepts.md#which-okta-policy-applies).

### apply

`terraform apply` shows the [plan](#plan) and asks you to type `yes`. It then makes the changes in Okta and records them in the [state file](#state-file). Introduced in [first_group](../labs/first_group/README.md). See [apply](https://developer.hashicorp.com/terraform/cli/commands/apply).

### Argument

A setting inside a [block](#block), written `name = value`, such as `status = "STAGED"`. Each argument matches one field on an Admin Console form. Introduced in [users](../labs/users/README.md).

### Block

A section of a `.tf` file. It starts with a keyword, such as `resource`, and holds [arguments](#argument) inside braces `{ }`. Introduced in [first_group](../labs/first_group/README.md). See [Configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Clone

A copy of a repository on your computer, made with `git clone` ([GitHub docs](https://docs.github.com/en/repositories/creating-and-managing-repositories/cloning-a-repository)). Introduced in [setup](../labs/setup/README.md).

### Custom attribute

An attribute you add to a profile, beyond the ones Okta ships, under **Directory > Profile Editor** ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-add-custom-group-attributes.htm)). In Terraform a group's custom attribute is an `okta_group_schema_property`, and each group sets its value in `custom_profile_attributes`. Introduced in [group_attribute](../labs/group_attribute/README.md).

### Data source

A `data` block that reads an object Terraform does not manage, such as the built-in Everyone group. Other blocks can then use the object's ID. Terraform never changes or deletes the object. Introduced in [app](../labs/app/README.md). See [Data sources](https://developer.hashicorp.com/terraform/language/data-sources).

### depends_on

A setting that makes Terraform create one block's object only after another block's object. Terraform does not use a rule's `priority` to decide the order it creates rules in. So the second policy rule has `depends_on` set to the first. Introduced in [global_session_policy](../labs/global_session_policy/README.md). See [depends_on](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on).

### destroy

`terraform destroy` deletes everything the configuration manages in Okta, after you type `yes`. Objects that Terraform does not manage stay. For a user, Terraform deactivates the account and then deletes it, and Okta can't undo a deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)). Deleting an `okta_user` block does the same on the next `apply`. In the labs this removes three staged test users. On a real org it deletes real people. The README uses it [when you're finished](../README.md#when-youre-finished). See [destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy).

### Drift

A difference between Okta and the configuration. An edit outside Terraform causes it, such as a change in the Admin Console. `plan` shows the difference. `apply` changes Okta back to match the configuration. Introduced in [drift](../labs/drift/README.md).

### Escaped quotes

A `\"` inside a Terraform string. A Terraform string starts and ends with `"`. A quote that is part of the text, such as one in an Okta expression, needs a backslash (`\`) in front of it. Introduced in [group_rules](../labs/group_rules/README.md). See [Strings and templates](https://developer.hashicorp.com/terraform/language/expressions/strings).

### fmt

`terraform fmt` rewrites the `.tf` files in the folder in Terraform's standard layout. It changes how the files look, never what they do. Introduced in [first_group](../labs/first_group/README.md). See [fmt](https://developer.hashicorp.com/terraform/cli/commands/fmt).

### for expression

An expression that builds a new collection from another one, such as `{ for name, group in okta_group.managed : name => group.id }`. Braces make the result a map of key to value ([for expressions](https://developer.hashicorp.com/terraform/language/expressions/for)). Introduced in [many_groups](../labs/many_groups/README.md).

### for_each

A setting that makes one block create one object for each item in a [map](#map). Adding an item to the map adds an object. Removing an item deletes its object. Inside the block, `each.key` is the item's key and `each.value` its value. In the labs the key is the group name and the value its description. Introduced in [many_groups](../labs/many_groups/README.md). See [for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each).

### Fork

Your own copy of a repository on GitHub ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/fork-a-repo)). Introduced in [setup](../labs/setup/README.md).

### Generated config

The `.tf` file that `terraform plan -generate-config-out=generated.tf` writes. It holds a block for each [import block](#import-block) that has no matching resource block yet. The file is a draft: tidy it, move it into the right file, then delete it. Introduced in [import](../labs/import/README.md). See [Generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration).

### Global session policy

An Okta policy that controls how a user signs in to Okta and how long the session lasts ([Okta policies](https://developer.okta.com/docs/concepts/policies/)). In Terraform it is `okta_policy_signon`. Introduced in [global_session_policy](../labs/global_session_policy/README.md). See [which Okta policy applies](concepts.md#which-okta-policy-applies).

### Group type

Okta sorts groups into three types ([Okta API](https://developer.okta.com/docs/api/openapi/okta-management/management/tags/group/other/listgroups)). `OKTA_GROUP` is managed in Okta, by hand or by group rules. `APP_GROUP` is imported from an app and managed there. `BUILT_IN` is managed by Okta and can't be changed. The app lab reads the built-in Everyone group with `type = "BUILT_IN"`. Introduced in [app](../labs/app/README.md).

### HCL

HashiCorp Configuration Language, the language of `.tf` files. A file is made of [blocks](#block), [arguments](#argument) and values. Introduced in [first_group](../labs/first_group/README.md). See [Configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Import block

An `import` block brings an object made in the Admin Console under Terraform. It names the object's Okta ID and the [resource address](#resource-address) the object gets. The object stays as it is only when the resource block matches it. If the block differs, the plan shows an update, and the next `apply` makes that change in Okta ([Import a single resource](https://developer.hashicorp.com/terraform/language/import/single-resource)). Introduced in [import](../labs/import/README.md). See [Import](https://developer.hashicorp.com/terraform/language/import).

### init

`terraform init` prepares the folder. It downloads the [provider](#provider) version that the [lock file](#lock-file) records, 8.0.0, into `.terraform/`. That version is inside the range `~> 8.0` that `providers.tf` allows. Run it again only when `providers.tf` or the lock file changes. It is safe to rerun. The labs never change the provider version. Introduced in [setup](../labs/setup/README.md). See [init](https://developer.hashicorp.com/terraform/cli/commands/init).

### Lock file

`.terraform.lock.hcl` records the exact provider version and its checksums. `providers.tf` allows any 8.x version with `~> 8.0`. The lock file fixes the exact one, 8.0.0. A checksum proves that a download is the expected file. The repo includes this file, so every learner downloads the same provider version. Introduced in [first_group](../labs/first_group/README.md). See [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock).

### Map

A list of `key = value` pairs inside braces, such as `{ dept_sales = "Sales department members" }`. The key names each object inside Terraform. In the labs, the key is also the group name in Okta, and the value is the group's description. Introduced in [many_groups](../labs/many_groups/README.md). See [Types and values](https://developer.hashicorp.com/terraform/language/expressions/types).

### Moved block

A `moved` block tells Terraform that an object's [resource address](#resource-address) changed. `plan` then shows a move, and the Okta object keeps its ID. Without the block, Terraform deletes the object and creates a new one. Introduced in [move_resources](../labs/move_resources/README.md). See [moved](https://developer.hashicorp.com/terraform/language/block/moved).

### Okta Expression Language

The expression syntax the Admin Console uses in group rules and profile mappings, such as `user.department == "Engineering"`. In a `.tf` file the expression sits inside a Terraform string, so its quotes become [escaped quotes](#escaped-quotes). Introduced in [group_rules](../labs/group_rules/README.md). See [Okta Expression Language](https://developer.okta.com/docs/reference/okta-expression-language/).

### OpenTofu

An open-source project started from a copy of Terraform's code ([OpenTofu FAQ](https://opentofu.org/faq/)). Most Terraform code runs on it unchanged, with the `tofu` command in place of `terraform` ([migration guide](https://opentofu.org/docs/intro/migration/)). The labs use Terraform.

### Org

Okta's word for a tenant. The docs use both words for the same thing. Introduced in [first_group](../labs/first_group/README.md).

### Output

An `output` block prints a value after `apply`, such as group IDs. `terraform output` prints the values again. Introduced in [many_groups](../labs/many_groups/README.md). See [Output values](https://developer.hashicorp.com/terraform/language/values/outputs).

### path.module

The folder of the module the expression is in. `providers.tf` uses `"${path.module}/okta.pem"` to find the key file next to the `.tf` files ([references](https://developer.hashicorp.com/terraform/language/expressions/references)). You get `providers.tf` in [setup](../labs/setup/README.md) and never change it.

### plan

`terraform plan` compares the configuration with Okta. It lists what `apply` would add, change or destroy. It changes nothing in Okta. Introduced in [setup](../labs/setup/README.md). See [plan](https://developer.hashicorp.com/terraform/cli/commands/plan).

### Priority

The order in which Okta evaluates policies and rules. Priority 1 is evaluated first. It is the same number the Admin Console shows on a policy page. Every rule in the labs sets its priority. Introduced in [app_sign_on_policy](../labs/app_sign_on_policy/README.md).

### Private key

The secret half of the key pair that the [service app](#service-app) signs in with. Okta shows it only once, when you generate it. It lives in `test-tenant/okta.pem`. `.gitignore` keeps that file out of git. Introduced in [setup](../labs/setup/README.md).

### Provider

A plugin that lets Terraform work with one product's API. These labs use `okta/okta`. `providers.tf` allows any 8.x version with `~> 8.0`. The [lock file](#lock-file) holds the exact version, 8.0.0. Introduced in [setup](../labs/setup/README.md). See [Providers](https://developer.hashicorp.com/terraform/language/providers).

### Reference

A way for one block to use a value from another block, such as `okta_group.managed["dept_engineering"].id`. Terraform reads references to decide the order in which it creates objects. Introduced in [group_rules](../labs/group_rules/README.md). See [References to values](https://developer.hashicorp.com/terraform/language/expressions/references).

### Removed block

A `removed` block stops Terraform from managing an object. With `destroy = false`, the object stays in Okta. Introduced in [move_resources](../labs/move_resources/README.md). See [removed](https://developer.hashicorp.com/terraform/language/block/removed).

### Resource

A `resource` block describes one Okta object that Terraform manages, such as a group. Its first label is the type, `okta_group`. Its second label is your name for it, `okta_admins`. Introduced in [first_group](../labs/first_group/README.md). See [Resources](https://developer.hashicorp.com/terraform/language/resources).

### Resource address

The name Terraform tracks an object by. It is the type and name, such as `okta_group.okta_admins`. A [for_each](#for_each) block adds a key, such as `okta_group.managed["dept_sales"]`. `terraform state list` prints the addresses. In the labs, the name mirrors the Okta object's name. A group's name equals its Okta name, policies end in `_policy`, a single rule in `_rule`, and a block that holds several rules in `_rules`. That is a house convention. HashiCorp's [style guide](https://developer.hashicorp.com/terraform/language/style) uses a descriptive noun without the type, such as `okta_group.admins`, so expect both styles in other code. Introduced in [move_resources](../labs/move_resources/README.md). See [Resource addressing](https://developer.hashicorp.com/terraform/cli/state/resource-addressing).

### SAML

Security Assertion Markup Language, a standard for single sign-on. Okta sends the app a signed message, an assertion, that says who the user is ([Okta SAML overview](https://developer.okta.com/docs/concepts/saml/)). Introduced in [saml_app](../labs/saml_app/README.md).

### Scope

An Okta API permission granted to the [service app](#service-app) on its Okta API Scopes tab, such as `okta.groups.manage`. `providers.tf` asks for the same list. Introduced in [setup](../labs/setup/README.md).

### Service app

An API Services app integration that Terraform signs in as. It uses the OAuth 2.0 client credentials flow with a [private key](#private-key), so no person signs in. Introduced in [setup](../labs/setup/README.md). See [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/).

### State file

`terraform.tfstate`, Terraform's record of which Okta object belongs to each [resource address](#resource-address). Terraform writes it on `apply`. It holds object details in plain text, including secrets such as an app's client secret, so `.gitignore` keeps it out of git. Marking a value `sensitive` hides it in command output only. The state file still stores it ([Sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data)). Introduced in [first_group](../labs/first_group/README.md). See [State](https://developer.hashicorp.com/terraform/language/state).

### Terraform

A tool that reads `.tf` files describing how Okta should look. It then changes Okta to match, through the Okta API. Managing settings in text files like this is called infrastructure as code ([What is Terraform?](https://developer.hashicorp.com/terraform/intro)). Introduced in [setup](../labs/setup/README.md).

### terraform.tfvars

The file that holds your tenant's values for the credential [variables](#variable): org name, base URL, client ID and key ID. `.gitignore` keeps it out of git. Introduced in [setup](../labs/setup/README.md).

### validate

`terraform validate` checks the `.tf` files for mistakes, such as a missing bracket or an unknown [argument](#argument). It does not contact Okta. Introduced in [first_group](../labs/first_group/README.md). See [validate](https://developer.hashicorp.com/terraform/cli/commands/validate).

### Variable

A `variable` block names a value that is set outside the block that uses it, such as `groups`. The default value applies unless `terraform.tfvars` sets another. Introduced in [many_groups](../labs/many_groups/README.md). See [Input variables](https://developer.hashicorp.com/terraform/language/values/variables).
