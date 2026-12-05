# Glossary

Terms the labs use, in Admin Console words, in alphabetical order. Each entry names the lab that introduces it. An earlier page that uses the term links here.

### Argument

A setting inside a [block](#block), written `name = value`, such as `status = "STAGED"`. Most arguments match a field on an Admin Console form. Introduced in [Test users](../labs/04_users/README.md).

### Block

A section of a `.tf` file that starts with a keyword, such as `resource`, and holds [arguments](#argument) inside braces `{ }`. A block can hold a nested block, such as `group { }`, which has no `=` before its braces and repeats once per item. Introduced in [Your first group](../labs/02_first_group/README.md). See [Configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Custom attribute

An attribute you add to a profile under **Directory > Profile Editor** ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-add-custom-group-attributes.htm)). In Terraform, a group's custom attribute is an `okta_group_schema_property`, and each group sets its value in `custom_profile_attributes`. Introduced in [Group attribute](../labs/12_group_attribute/README.md).

### Data source

A `data` block that reads an object Terraform does not manage, such as the built-in Everyone group, so other blocks can use its ID. Other blocks read it with a `data.` prefix, such as `data.okta_group.everyone.id`. Terraform never changes the object. Introduced in [OIDC app](../labs/07_app/README.md). See [Data sources](https://developer.hashicorp.com/terraform/language/data-sources).

### depends_on

Makes Terraform create one block's object only after another's. Terraform ignores a rule's `priority` when it orders creation, so the second policy rule has `depends_on` set to the first. Introduced in [Global session policy](../labs/09_global_session_policy/README.md). See [depends_on](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on).

### destroy

`terraform destroy` deletes every object the configuration manages, after you type `yes`. For a user, Terraform deactivates the account, then deletes it, and Okta can't undo the deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)). Deleting an `okta_user` block does the same on the next `apply`. In the labs that is three staged test users; on a real org, it is real people. Used in [when you're finished](../README.md#when-youre-finished). See [destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy).

### Drift

A change made in Okta outside Terraform, such as an edit in the Admin Console. `plan` shows it, and `apply` changes Okta back. Introduced in [Drift](../labs/11_drift/README.md).

### Escaped quotes

A `\"` inside a Terraform string. The backslash marks the quote as text, such as a quote in an Okta expression, not the end of the string. Introduced in [Group rules](../labs/05_group_rules/README.md). See [Strings and templates](https://developer.hashicorp.com/terraform/language/expressions/strings).

### Generated config

The `.tf` file that `terraform plan -generate-config-out=generated.tf` writes, with a block for each [import block](#import-block) that has no resource block yet. It is a draft: tidy it, move it into the right file, then delete it. Introduced in [Import a group](../labs/06_import/README.md). See [Generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration).

### HCL

HashiCorp Configuration Language, the language of `.tf` files, made of [blocks](#block) and [arguments](#argument). Introduced in [Group rules](../labs/05_group_rules/README.md). See [Configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Import block

An `import` block brings an existing Okta object under Terraform. It names the object's Okta ID and the [resource address](#resource-address) it gets. If the resource block differs from the object, the plan shows an update, and `apply` makes that change in Okta ([Import a single resource](https://developer.hashicorp.com/terraform/language/import/single-resource)). Introduced in [Import a group](../labs/06_import/README.md). See [Import](https://developer.hashicorp.com/terraform/language/import).

### init

`terraform init` prepares the folder: it downloads the [provider](#provider) version that the [lock file](#lock-file) records into `.terraform/`. It is safe to rerun. Run it again when `providers.tf` or the lock file changes. Introduced in [Setup](../labs/01_setup/README.md). See [init](https://developer.hashicorp.com/terraform/cli/commands/init).

### Lock file

`.terraform.lock.hcl` records the exact provider version `init` installed and its checksums, which prove a download is the expected file. `providers.tf` allows any 8.x version with `~> 8.0`; the lock file records which one. The repo includes it in `test-tenant/`, so every learner gets the same build. Introduced in [Your first group](../labs/02_first_group/README.md). See [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock).

### Moved block

A `moved` block tells Terraform that an object's [resource address](#resource-address) changed. `plan` then shows a move, and the Okta object keeps its ID. Without the block, Terraform deletes the object and creates a new one. Introduced in [Move and remove resources](../labs/10_move_resources/README.md). See [moved](https://developer.hashicorp.com/terraform/language/block/moved).

### Okta Expression Language

The expression syntax the Admin Console uses in group rules and profile mappings, such as `user.department == "Engineering"`. In a `.tf` file the expression sits inside a Terraform string, so its quotes become [escaped quotes](#escaped-quotes). Introduced in [Group rules](../labs/05_group_rules/README.md). See [Okta Expression Language](https://developer.okta.com/docs/reference/okta-expression-language/).

### Output

An `output` block prints a value after `apply`, such as group IDs. `terraform output` prints the values again. Introduced in [More groups](../labs/03_many_groups/README.md). See [Output values](https://developer.hashicorp.com/terraform/language/values/outputs).

### path.module

The folder that holds the `.tf` file the expression is in. `providers.tf` uses `"${path.module}/okta.pem"` to find the key file next to the `.tf` files ([references](https://developer.hashicorp.com/terraform/language/expressions/references)). You write `providers.tf` in [Setup](../labs/01_setup/README.md) and never change it.

### Priority

The order in which Okta evaluates policies and rules: lower numbers go first. It is the number the Admin Console shows on a policy page. Every rule in the labs sets its priority. Introduced in [App sign-on policy](../labs/08_app_sign_on_policy/README.md).

### Private key

The secret half of the key pair the [service app](#service-app) signs in with. Okta shows it only once. It lives in `test-tenant/okta.pem`, which `.gitignore` keeps out of git. Introduced in [Setup](../labs/01_setup/README.md).

### Provider

A plugin that lets Terraform work with one product's API. These labs use `okta/okta` with `~> 8.0`, which allows any 8.x version. Introduced in [Setup](../labs/01_setup/README.md). See [Providers](https://developer.hashicorp.com/terraform/language/providers).

### Reference

A way for one block to use a value from another block, such as `okta_group.dept_engineering.id`. Terraform also uses references to decide the order in which it creates objects. Introduced in [More groups](../labs/03_many_groups/README.md). See [References to values](https://developer.hashicorp.com/terraform/language/expressions/references).

### Removed block

A `removed` block stops Terraform from managing an object. With `destroy = false`, the object stays in Okta. Introduced in [Move and remove resources](../labs/10_move_resources/README.md). See [removed](https://developer.hashicorp.com/terraform/language/block/removed).

### Resource

A `resource` block describes one Okta object that Terraform manages, such as a group. Its first label is the type, `okta_group`. Its second label is your name for it, `dept_it`. Introduced in [Your first group](../labs/02_first_group/README.md). See [Resources](https://developer.hashicorp.com/terraform/language/resources).

### Resource address

The name Terraform tracks an object by: its type and name, such as `okta_group.dept_it`. `terraform state list` prints the addresses. In the labs the name matches the Okta object's name, and policy and rule names end in `_policy`, `_rule` or `_rules`. HashiCorp's [style guide](https://developer.hashicorp.com/terraform/language/style) leaves the type out, such as `okta_group.admins`, so expect both styles in other code. Introduced in [Move and remove resources](../labs/10_move_resources/README.md). See [Resource addressing](https://developer.hashicorp.com/terraform/cli/state/resource-addressing).

### SAML

Security Assertion Markup Language, a standard for single sign-on. Okta sends the app an assertion, a message that says who the user is ([Okta SAML overview](https://developer.okta.com/docs/concepts/saml/)). Introduced in [SAML app](../labs/13_saml_app/README.md).

### Scope

An Okta API permission granted to the [service app](#service-app) on its Okta API Scopes tab, such as `okta.groups.manage`. `providers.tf` requests the same list. Introduced in [Setup](../labs/01_setup/README.md).

### Service app

An API Services app integration that Terraform signs in as, through the OAuth 2.0 client credentials flow with a [private key](#private-key). No person signs in. Introduced in [Setup](../labs/01_setup/README.md). See [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/).

### State file

`terraform.tfstate`, Terraform's record of which Okta object belongs to each [resource address](#resource-address). `apply` writes it. It holds object details in plain text, including secrets such as an app's client secret, so `.gitignore` keeps it out of git. Marking a value `sensitive` does not keep it out of the state file ([Sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data)). Introduced in [Your first group](../labs/02_first_group/README.md). See [State](https://developer.hashicorp.com/terraform/language/state).

### Terraform

A tool that reads `.tf` files describing how Okta should look, then changes Okta to match through the Okta API. This is called infrastructure as code ([What is Terraform?](https://developer.hashicorp.com/terraform/intro)). Introduced in [Setup](../labs/01_setup/README.md).

### Variable

A `variable` block names a value that is set outside the block that uses it, such as `org_name`. `terraform.tfvars` sets the value. Introduced in [Setup](../labs/01_setup/README.md). See [Input variables](https://developer.hashicorp.com/terraform/language/values/variables).
