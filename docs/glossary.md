# Glossary

Terms the labs use, in Admin Console words, in alphabetical order. Each entry names the lab that introduces it. Any page that uses a term before its lab links here.

### Argument

A setting inside a [block](#block), written `name = value`, such as `status = "STAGED"`. Most arguments match a field on an Admin Console form. Introduced in [Groups](../labs/02_groups/BASICS.md).

### Authorization server

An Okta object that issues OAuth tokens for your own APIs, with scopes, claims and access policies, under **Security > API**. Introduced in [Authorization server](../labs/13_authorization_server/BASICS.md). See [Okta authorization servers](https://developer.okta.com/docs/concepts/auth-servers/).

### Block

A section of a `.tf` file that starts with a keyword, such as `resource`, and holds [arguments](#argument) inside braces `{ }`. A block can hold a nested block, such as `group { }`, which has no `=` before its braces and repeats once per item. Introduced in [Groups](../labs/02_groups/BASICS.md). Nested blocks first appear in [Apps](../labs/09_apps/BASICS.md). See [Configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Custom attribute

An attribute you add to a profile under **Directory > Profile Editor** ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-add-custom-group-attributes.htm)). In Terraform, a group's custom attribute is an `okta_group_schema_property`, and each group sets its value in `custom_profile_attributes`. Introduced in [Group attribute](../labs/05_group_attribute/BASICS.md).

### Data source

A `data` block that reads an object Terraform does not manage, such as the built-in Everyone group, so other blocks can use its ID. Other blocks read it with a `data.` prefix, such as `data.okta_group.everyone.id`. Terraform never changes the object. Introduced in [Apps](../labs/09_apps/BASICS.md). See [Data sources](https://developer.hashicorp.com/terraform/language/data-sources).

### depends_on

Makes Terraform create one block's object only after another's, when no [reference](#reference) sets the order. In the labs each group waits for the custom attribute it sets. Introduced in [Group attribute](../labs/05_group_attribute/BASICS.md). See [depends_on](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on).

### destroy

`terraform destroy` deletes every object the configuration manages, after you type `yes`. For a user, Terraform deactivates the account, then deletes it, and Okta can't undo the deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)). Deleting an `okta_user` block does the same on the next `apply`. In the labs that is three staged test users; on a real org, it is real people. Introduced in [Change and delete](../labs/03_change_and_delete/BASICS.md). Used in [When you're done](../README.md#when-youre-done). See [destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy).

### Drift

A change made in Okta outside Terraform, such as an edit in the Admin Console. `plan` shows it, and `apply` changes Okta back. Introduced in [Drift](../labs/08_drift/BASICS.md).

### Escaped quotes

A `\"` inside a Terraform string. The backslash marks the quote as text, such as a quote in an Okta expression, not the end of the string. Introduced in [People](../labs/04_people/BASICS.md). See [Strings and templates](https://developer.hashicorp.com/terraform/language/expressions/strings).

### for_each

Makes one object per entry of a map or set; each is addressed `type.label["key"]`. Introduced in [Department groups](../labs/16_department_groups/BASICS.md). See [for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each).

### Function

A built-in that turns values into another form, such as `jsonencode` (HCL to JSON), `tolist` (set to list) and `replace`. Introduced in [Group attribute](../labs/05_group_attribute/BASICS.md). See [Functions](https://developer.hashicorp.com/terraform/language/functions).

### Generated config

The `.tf` file that `terraform plan "-generate-config-out=generated.tf"` writes, with a block for each [import block](#import-block) that has no resource block yet. It is a draft: tidy it, move it into the right file, then delete it. Introduced in [Import](../labs/06_import/BASICS.md). See [Generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration).

### HCL

HashiCorp Configuration Language, the language of `.tf` files, made of [blocks](#block) and [arguments](#argument). Introduced in [People](../labs/04_people/BASICS.md). See [Configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Import block

An `import` block brings an existing Okta object under Terraform. It names the object's Okta ID and the [resource address](#resource-address) it gets. If the resource block differs from the object, the plan shows an update, and `apply` makes that change in Okta ([Import a single resource](https://developer.hashicorp.com/terraform/language/import/single-resource)). Introduced in [Import](../labs/06_import/BASICS.md). See [Import](https://developer.hashicorp.com/terraform/language/import).

### init

`terraform init` prepares the folder: it downloads the [provider](#provider) version that the [lock file](#lock-file) records into `.terraform/`. It is safe to rerun. Run it again when `providers.tf` or the lock file changes. Introduced in [Setup](../labs/01_setup/BASICS.md). See [init](https://developer.hashicorp.com/terraform/cli/commands/init).

### Lifecycle block

A `lifecycle` block inside a resource changes how Terraform treats it: `ignore_changes` leaves listed arguments to the console ([Console-owned settings](../labs/10_console_owned_settings/BASICS.md)), `prevent_destroy` refuses any plan that deletes the object ([Authorization server](../labs/13_authorization_server/BASICS.md)). Deleting the block removes the guard. Introduced in [Console-owned settings](../labs/10_console_owned_settings/BASICS.md). See [lifecycle](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle).

### Locals

A `locals` block names a value used inside the configuration, such as the department map, read as `local.<name>`. Introduced in [Department groups](../labs/16_department_groups/BASICS.md). See [Local values](https://developer.hashicorp.com/terraform/language/values/locals).

### Lock file

`.terraform.lock.hcl` records the exact provider version `init` installed and its checksums, which prove a download is the expected file. `providers.tf` allows a range of versions ([provider](#provider)); the lock file records which one. The repo includes it in `test-tenant/`, so every learner gets the same build. [Identity providers](../labs/14_identity_providers/BASICS.md) adds the tls provider, and `init` records it here. Introduced in [Setup](../labs/01_setup/BASICS.md). See [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock).

### Module

A folder of `.tf` files that the root folder calls with a `module` block; other blocks read its values only through its outputs, as `module.<name>.<output>`. Introduced in [Organize by console menu](../labs/17_organize_by_console_menu/BASICS.md). See [Modules](https://developer.hashicorp.com/terraform/language/modules).

### Moved block

A `moved` block tells Terraform that an object's [resource address](#resource-address) changed. `plan` then shows a move, and the Okta object keeps its ID. Without the block, Terraform deletes the object and creates a new one. Introduced in [Move and remove](../labs/07_move_and_remove/BASICS.md). See [moved](https://developer.hashicorp.com/terraform/language/block/moved).

### Okta Expression Language

The expression syntax the Admin Console uses in group rules and profile mappings, such as `user.department == "Engineering"`. In a `.tf` file the expression sits inside a Terraform string, so its quotes become [escaped quotes](#escaped-quotes). Introduced in [People](../labs/04_people/BASICS.md). See [Okta Expression Language](https://developer.okta.com/docs/reference/okta-expression-language/).

### Output

An `output` block prints a value after `apply`, such as group IDs. `terraform output` prints the values again. Introduced in [Groups](../labs/02_groups/BASICS.md). See [Output values](https://developer.hashicorp.com/terraform/language/values/outputs).

### path.module

The folder that holds the `.tf` file the expression is in. `providers.tf` uses `"${path.module}/okta.pem"` to find the key file next to the `.tf` files ([references](https://developer.hashicorp.com/terraform/language/expressions/references)). You read `providers.tf` in [Setup](../labs/01_setup/BASICS.md).

### Priority

The order in which Okta evaluates policies and rules: lower numbers go first. It is the number the Admin Console shows on a policy page. Every rule in the labs sets its priority. Introduced in [Sign-on policies](../labs/11_sign_on_policies/BASICS.md).

### Private key

The secret half of the key pair the [service app](#service-app) signs in with. Okta shows it only once. It lives in `test-tenant/okta.pem`, which `.gitignore` keeps out of git. Introduced in [Setup](../labs/01_setup/BASICS.md).

### Provider

A plugin that lets Terraform work with one product's API. These labs use `okta/okta` with `~> 8.0`, which allows any 8.x version. [Identity providers](../labs/14_identity_providers/BASICS.md) adds `hashicorp/tls`. Introduced in [Setup](../labs/01_setup/BASICS.md). See [Providers](https://developer.hashicorp.com/terraform/language/providers).

### Reference

A way for one block to use a value from another block, such as `okta_group.dept_engineering.id`. Terraform also uses references to decide the order in which it creates objects. Introduced in [People](../labs/04_people/BASICS.md). See [References to values](https://developer.hashicorp.com/terraform/language/expressions/references).

### Removed block

A `removed` block stops Terraform from managing an object. With `destroy = false`, the object stays in Okta. Introduced in [Move and remove](../labs/07_move_and_remove/BASICS.md). See [removed](https://developer.hashicorp.com/terraform/language/block/removed).

### Replace

Terraform deletes the object and creates a new one with a new ID; [Read a plan before you apply](concepts.md#read-a-plan-before-you-apply) gives its plan symbol. `terraform apply "-replace=<address>"` asks for it. Introduced in [Change and delete](../labs/03_change_and_delete/BASICS.md). See [plan](https://developer.hashicorp.com/terraform/cli/commands/plan).

### Resource

A `resource` block describes one Okta object that Terraform manages, such as a group. Its first label is the type, `okta_group`. Its second label is your name for it, `dept_it`. Introduced in [Groups](../labs/02_groups/BASICS.md). See [Resources](https://developer.hashicorp.com/terraform/language/resources).

### Resource address

The name Terraform tracks an object by: its type and name, such as `okta_group.dept_it`. `terraform state list` prints the addresses. In the labs the name matches the Okta object's name, and policy and rule names end in `_policy`, `_rule` or `_rules`. HashiCorp's [style guide](https://developer.hashicorp.com/terraform/language/style) leaves the type out, such as `okta_group.admins`, so expect both styles in other code. Introduced in [Move and remove](../labs/07_move_and_remove/BASICS.md). See [Resource addressing](https://developer.hashicorp.com/terraform/cli/state/resource-addressing).

### SAML

Security Assertion Markup Language, a standard for single sign-on. Okta sends the app an assertion, a message that says who the user is ([Okta SAML overview](https://developer.okta.com/docs/concepts/saml/)). Introduced in [Identity providers](../labs/14_identity_providers/BASICS.md).

### Scope

An Okta API permission granted to the [service app](#service-app) on its Okta API Scopes tab, such as `okta.groups.manage`. `providers.tf` lists every scope the labs use. Introduced in [Setup](../labs/01_setup/BASICS.md).

### Service app

An API Services app integration that Terraform signs in as, through the OAuth 2.0 client credentials flow with a [private key](#private-key). No person signs in. Introduced in [Setup](../labs/01_setup/BASICS.md). See [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/).

### Set

A collection with no order, so `[0]` does not work on it; `tolist` turns it into a list. Introduced in [Branding](../labs/15_branding/BASICS.md). See [Types](https://developer.hashicorp.com/terraform/language/expressions/types).

### State file

`terraform.tfstate`, Terraform's record of which Okta object belongs to each [resource address](#resource-address). `apply` writes it. It holds object details in plain text, including secrets such as an app's client secret, so `.gitignore` keeps it out of git. Keys Terraform generates, such as the tls key in [Identity providers](../labs/14_identity_providers/BASICS.md), are stored here too. Marking a value `sensitive` does not keep it out of the state file ([Sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data)). Introduced in [Groups](../labs/02_groups/BASICS.md). See [State](https://developer.hashicorp.com/terraform/language/state).

### Terraform

A tool that reads `.tf` files describing how Okta should look, then changes Okta to match through the Okta API. This is called infrastructure as code ([What is Terraform?](https://developer.hashicorp.com/terraform/intro)). Introduced in [Setup](../labs/01_setup/BASICS.md).

### terraform console

An interactive prompt that evaluates an expression, such as `data.okta_group.everyone.id`, against your files and state; it changes nothing. `exit` leaves it. Introduced in [Apps](../labs/09_apps/BASICS.md). See [console](https://developer.hashicorp.com/terraform/cli/commands/console).

### Validation

A `validation` block in a variable checks its value before any change, and prints its `error_message` when the check fails. Introduced in [Network zones](../labs/12_network_zones/BASICS.md). See [custom validation rules](https://developer.hashicorp.com/terraform/language/block/variable#validation).

### Variable

A `variable` block names a value that is set outside the block that uses it, such as `org_name`. `terraform.tfvars` sets the value. [Network zones](../labs/12_network_zones/BASICS.md) adds a variable with a type and validation. Introduced in [Setup](../labs/01_setup/BASICS.md). See [Input variables](https://developer.hashicorp.com/terraform/language/values/variables).
