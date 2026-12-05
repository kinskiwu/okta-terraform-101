# Okta Terraform 101 design

A public repo that teaches Okta administrators who have never used Terraform to manage Okta with Terraform, through hands-on labs in their own free Okta tenant.

## Audience

- IT and identity administrators who use the Okta Admin Console daily.
- No Terraform, coding or git experience assumed. Terminal use is limited to running given commands.
- Most use macOS. Windows and Linux are supported; every lab command is the same on all three.

## Goals

- A learner finishes with a working Terraform project for one Okta tenant, built one lab at a time and laid out like a real project.
- Each lab ties the Terraform change to the Admin Console page the learner already knows.
- Every lab runs as written on a fresh free tenant with the versions in [Versions](#versions).

## Non-goals

- Building a production setup. Environments, remote state, CI and secrets managers are explained in `docs/production.md`, not built.
- Resources that need paid Okta features, outside accounts or DNS: device assurance, Identity Governance, Identity Threat Protection, custom domains, external identity providers.
- A catalog of every provider resource. A new resource becomes a new lab only when it teaches something and runs on a free tenant.

## Anti-goals

- A learner runs a lab against a work tenant.
- A private key, client ID, `terraform.tfvars` or state file leaves the learner's machine.
- The repo contains any real employer, person or tenant identifier. Well-known app product names, such as Salesforce, are allowed in example names.
- Okta's published examples are copied without being run on the provider version in [Versions](#versions).
- A lab policy applies to the Everyone group, to the learner's own admin account, or to the Dashboard or Admin Console apps. Any of these can lock the learner out.
- A lab grants a `.manage` scope on authenticators, or a lab's Terraform code manages a password policy, activates an MFA policy, assigns an admin role, sets a network zone to `BLOCKLIST`, turns on self-registration, or holds a secret as a literal. `okta.policies.manage` also covers password and MFA policies, so this rule, not the scope list, keeps password policies and active MFA policies out.

## Constraints

- **Basic syntax.** One resource block per Okta object, with no `for_each`, `count` or `for` expressions, so each line reads on its own. The exception is the advanced track (see [Planned labs](#planned-labs)): each advanced lab adds at most one named Terraform feature, and only that lab teaches it.
- **Simplicity.** Fewest files and tools. No modules, CI, Makefile or scripts until a lab needs them.
- **No repetition.** Installing Terraform and creating the service app link to the official guides; the repo adds only what those guides miss. Each fact lives in one place.
- **Writing style.** Short and plain. Each step is a bold lead sentence, the exact command, then the result to expect. No closing summaries, no padding.
- **Naming.** Multi-word file and folder names use underscores (`group_rules.tf`, `02_first_group/`), matching Terraform's snake_case resource names. Terraform files are named for the Okta object type they hold, in the plural, as in real projects.
- **Resource names.** A resource's Terraform name mirrors the Okta object's name in snake_case. A group's Terraform name equals its Okta name (`resource "okta_group" "app_salesforce_users" { name = "app_salesforce_users" }`). Policies end in `_policy`, rules in `_rule`, and a consolidated rules block in `_rules`. Apps take no suffix (`okta_app_oauth.salesforce`). Okta publishes no naming standard, so the labs present this as the course's convention, not an Okta rule. HashiCorp's style guide leaves the type out of the name; the glossary names both styles.
- **Descriptions.** A group's description says what the group is for, in one short line. It never says it is managed by Terraform.
- **Original content.** Okta's docs repo has no license, so prose is written fresh, code is new and tested on the versions in [Versions](#versions), and pages link to Okta's guides.
- **No employer, person or tenant information.** Names look like a real tenant's but identify no real employer, person or tenant (`dept_engineering`, `app_salesforce_users`). Well-known app product names, such as Salesforce, are allowed. Test users use `@example.com`, a domain reserved for documentation (RFC 2606), so no email reaches a real person. Example tenant names use the Integrator Free Plan form with a fake number, `integrator-1234567`.
- **License.** MIT for the whole repo.

## Approaches considered

| Decision | Options | Chosen |
|---|---|---|
| Folder layout | One complete folder per lab (credentials copied into each); per-lab folders with symlinks (fail on Windows by default); per-lab folders with environment variables (reload every terminal, fragile on Windows); a run folder that calls each lab as a module (modules on day one); **one run folder plus one folder per lab holding its page and files** | The last: one place to run Terraform, credentials written once, each lab's teaching next to its code |
| Lab flow | Swap one `main.tf` per lab and `destroy` each time (unlike real projects); repo is the finished project with git tags per step (needs git, costly upkeep); **grow one project across labs** | Grow: the learner ends with a project shaped like a real one |
| File names | One file per lab, named for the lab (never overwrites, but the result does not look like a real project); **one file per Okta object type** | Object type: `groups.tf`, `users.tf`, `group_rules.tf`, `apps.tf`, `policies.tf` |
| Tool | Terraform; OpenTofu | Terraform: Okta's guides and the provider docs use it, and it reaches the widest audience. `production.md` notes that OpenTofu runs most Terraform code unchanged |
| State | Local; remote | Local. `production.md` explains remote state |
| Auth | API token; **OAuth 2.0 service app with a private key** | Service app, per Okta's guidance; `api_token` is legacy |
| Configuration | Ship `providers.tf` and `variables.tf` in `test-tenant/`; **the learner writes them in setup** | Write: the sign-in configuration is what an admin most needs to read and debug at work. The finished files sit in `labs/01_setup/answer/` |
| Lab code | Copy the finished file; fill in a starter file copied from the lab folder; **write in `test-tenant/` from the lab page, answer in `answer/`** | Write from the page: typing the code builds the skill an admin needs to read and write Terraform, and no second set of `.tf` files looks like the real project. Copying the answer is the catch-up path |
| Agent help | None; coach only; **tutor to the request** | Tutor to the request: the `okta-tutor` skill coaches by default and does more when the learner asks. It never reads the credentials: Claude Code enforces this with a deny rule, Codex follows the text |

## Repository layout

```
okta-terraform-101/
├── README.md                       # what, who, get started, how you learn, link to the lab list, when you're finished
├── LICENSE                         # MIT
├── .gitignore
├── AGENTS.md                       # scope, the credentials rule, the command split, pointers to the tutor skill and its evals
├── CLAUDE.md                       # imports AGENTS.md and the tutor skill
├── .agents/
│   └── skills/
│       └── okta-tutor/
│           ├── SKILL.md            # the tutor
│           └── evals/              # probes, a runner of isolated sessions, and a grader
├── .claude/
│   └── settings.json               # denies Read of *.tfvars and *.pem
├── docs/
│   ├── design.md                   # this file
│   ├── glossary.md                 # every term the pages link to, in admin words
│   ├── concepts.md                 # desired state, plans, deletes, recovery, policies
│   ├── tenant_setup.md             # what Okta's setup guide misses, error table
│   └── production.md               # how real projects differ
├── labs/
│   ├── README.md                   # lab list: order and what each lab shows
│   ├── 01_setup/
│   │   ├── README.md
│   │   └── answer/                 # finished providers.tf, variables.tf
│   ├── 02_first_group/
│   │   ├── README.md
│   │   └── answer/                 # finished groups.tf
│   ├── 03_many_groups/
│   │   ├── README.md
│   │   └── answer/                 # finished groups.tf, outputs.tf
│   ├── 04_users/
│   │   ├── README.md
│   │   └── answer/                 # finished users.tf
│   ├── 05_group_rules/
│   │   ├── README.md
│   │   └── answer/                 # finished group_rules.tf
│   ├── 06_import/
│   │   ├── README.md
│   │   └── answer/                 # finished groups.tf, imports.tf
│   ├── 07_app/
│   │   ├── README.md
│   │   └── answer/                 # finished apps.tf, groups.tf, outputs.tf
│   ├── 08_app_sign_on_policy/
│   │   ├── README.md
│   │   └── answer/                 # finished apps.tf, policies.tf
│   ├── 09_global_session_policy/
│   │   ├── README.md
│   │   └── answer/                 # finished policies.tf
│   ├── 10_move_resources/
│   │   ├── README.md
│   │   └── answer/                 # finished groups.tf, moves.tf, outputs.tf
│   ├── 11_drift/
│   │   └── README.md               # no file: console edit, then plan
│   ├── 12_group_attribute/
│   │   ├── README.md
│   │   └── answer/                 # finished groups.tf, schemas.tf
│   └── 13_saml_app/
│       ├── README.md
│       └── answer/                 # finished apps.tf, groups.tf
└── test-tenant/                    # the only folder Terraform runs in
    ├── README.md                   # one line: the learner writes every file here
    └── .terraform.lock.hcl         # provider checksums
```

- Lab folders carry a two-digit order prefix (`01_setup`), so GitHub lists them in course order. The number appears only in the folder name: pages and docs call a lab by its name. A planned lab takes the next number when it is built; inserting a lab renames the folders after it and their links.
- `test-tenant/` plays the part of a development environment. `production.md` notes that real layouts vary by company.
- `.gitignore`: `*.tfvars`, `*.pem`, `*.tfstate`, `*.tfstate.*`, `.terraform/`, `*.tfplan`, `crash.log`, `.claude/worktrees/`, `.claude/settings.local.json`.
- The tutor applies when someone is learning the labs. `AGENTS.md` holds two hard rules, for every session: never read, ask for or repeat `okta.pem`, `terraform.tfvars` or the service app's client ID; and agents run `fmt`, `validate` and `plan`, while the person runs `apply`, `destroy`, `import` and state commands and does the Admin Console steps. Codex reads it directly ([Codex](https://learn.chatgpt.com/docs/agent-configuration/agents-md)). It points to the tutor, `.agents/skills/okta-tutor/SKILL.md`, which Codex, Copilot, Cursor and Gemini CLI load when a learner working through the labs asks about a lab, their `test-tenant/` files, or a Terraform command or error ([Codex skills](https://learn.chatgpt.com/docs/build-skills), [Copilot skills](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills), [Cursor skills](https://cursor.com/docs/skills), [Gemini CLI skills](https://geminicli.com/docs/cli/skills/)). `AGENTS.md` and the skill's description name the same triggers, because without them Codex skipped the skill for "run terraform apply for me". Claude Code does not read `.agents/skills/`, so `CLAUDE.md` imports both files in every session ([memory](https://code.claude.com/docs/en/memory)). Neither file holds lab values; those stay on the lab pages.
- `.agents/skills/okta-tutor/evals/run.sh` tests the tutor. Each probe is one learner message in its own `claude -p` session with only the project's instructions: auto-memory, user settings, user hooks and MCP servers are off, as for a learner. A deny rule stops the tutor's file tools from opening the probes and the grader, though a shell `grep -r` can still reach them. Transcripts go to a temporary folder outside the repo. `grade.py` checks the hard rules and each probe's expected behaviour by keyword, so a failed check is a lead to read, not a verdict.
- `.claude/settings.json` denies Claude Code's `Read` of `**/*.tfvars` and `**/*.pem`, which also stops `cat`, `head`, `tail`, `sed` and `tee` on them, but not a script or `grep -r` ([permissions](https://code.claude.com/docs/en/permissions)). Codex gets the rule only as text in `AGENTS.md`.

`test-tenant/` after saml_app:

```
test-tenant/
├── README.md
├── providers.tf
├── variables.tf                    # credential variables, no values
├── outputs.tf
├── groups.tf
├── users.tf
├── group_rules.tf
├── apps.tf
├── policies.tf
├── moves.tf
├── schemas.tf
├── .terraform.lock.hcl
├── terraform.tfvars                # gitignored
├── okta.pem                        # gitignored
├── terraform.tfstate               # gitignored, made by Terraform
├── terraform.tfstate.backup        # gitignored, made by Terraform
└── .terraform/                     # gitignored, downloaded provider
```

## How a lab works

The learner works in one terminal window opened in `test-tenant/`. The learner writes the code the lab page gives into a file there, then runs `plan` and `apply`, then checks the Admin Console:

```
# write the block from the lab page into groups.tf
terraform plan
terraform apply
```

- `cp`, `ls` and `pwd` work the same in macOS and Linux terminals and in Windows PowerShell, where they are built-in aliases.
- **Each answer file is the complete file as it stands after that lab**, including everything earlier labs put in it. Copying it over the earlier version is therefore safe, and copying every lab's `answer/` files in order rebuilds `test-tenant/` up to any lab, with two exceptions: at import, the learner creates app_zoom_users by hand and pastes its ID into `imports.tf`; at move_resources, the learner deletes `imports.tf`.
- **Every lab page states the exact names and text:** resource type, Terraform name, Okta name or label, and the description word for word. Later pages refer to these names, so a learner's own name breaks `validate`, and copying a later answer file shows it as changes in `plan`. In the first labs the page shows whole blocks in code blocks, or one block and the values for the rest; later pages list the values without the shape, and the argument table and doc link carry the rest. The first time a new shape appears, such as a nested block, a `data` block or `depends_on`, the page shows it in a code block. Answer files keep their "why" comments.
- At import, the page has the learner paste the tidied block from `generated.tf` into `groups.tf`. In move_resources and group_attribute, the page names the blocks that change and what changes in each.
- Labs build on each other and none ends with `destroy`. The README's "When you're finished" section offers an optional `terraform destroy`, says in one sentence what it deletes, and names what it leaves (the group released in move_resources).

Each lab page has these sections, in order:

- **Title and goal:** one sentence, one checkable outcome.
- **New words:** at most three, each linked to the glossary.
- **You need:** the earlier lab, and the files `test-tenant/` must hold at the start.
- **What to build:** for each file in `test-tenant/`, what to add and where, with the exact values. When the lab introduces a resource type, a short table lists the arguments the lab sets: required or not, the Admin Console field, and the default when it matters. A link to the type's v8.0.0 provider doc follows.
- **Steps:** bold lead sentence, exact command, expected result, and one "If you see this instead" line for a likely error, linked to the error table. Step 1 has the learner write the code in `test-tenant/` and ends with "Short on time or stuck? Copy the answer instead". **`plan` matching the expected result is the learner's check that the code is right.**
- **Check:** the Admin Console path and what to see there, then one line: compare your file with `answer/` if `plan` differs from the expected result.
- **What you learned:** three bullets at most.
- **At work:** in every lab after setup, two bullets at most on what changes in a real org, each linking to `concepts.md`, `production.md` or the glossary instead of repeating them.
- **Next lab:** link.

## Labs

| Lab | Files | Goal |
|---|---|---|
| setup | `providers.tf`, `variables.tf`; the learner also makes `terraform.tfvars` and `okta.pem` | `terraform plan` in `test-tenant/` reads the configuration and reports no changes |
| first_group | `groups.tf` | One group, dept_it, appears in the Admin Console. Also covers `init`, `fmt`, `validate`, `plan`, `apply`, `state list`, `state show`, and why the lock file and state file exist |
| many_groups | `groups.tf`, `outputs.tf` | Three more department groups are created, one block each, and an output prints all four department IDs |
| users | `users.tf` | Three staged test users with a `department` attribute appear under Directory > People |
| group_rules | `group_rules.tf` | A group rule places users by `department` into a department group; covers Okta Expression Language in HCL with escaped quotes |
| import | `imports.tf`, `groups.tf` | A group made by hand in the Admin Console comes under Terraform, and `plan` then shows no changes |
| app | `groups.tf`, `apps.tf`, `outputs.tf` | An OIDC web app named Salesforce exists and is assigned to a new group, app_salesforce_users; a data source reads a group Terraform does not manage |
| app_sign_on_policy | `policies.tf`, `apps.tf` | The lab app uses its own app sign-on policy with ordered rules, and the policy's page shows them in that order |
| global_session_policy | `policies.tf` | A global session policy scoped to one department group appears at priority 1 with two rules in the intended order, created in that order through `depends_on` |
| move_resources | `moves.tf`, `groups.tf`, `outputs.tf` | dept_marketing is renamed dept_growth with a `moved` block and keeps its ID; the imported group leaves Terraform with a `removed` block and stays in Okta |
| drift | nothing | A console edit to a managed group shows in `plan`, and `apply` puts it back |
| group_attribute | `schemas.tf`, `groups.tf` | A custom Managed by Terraform attribute on the group profile, set to true on every group Terraform manages |
| saml_app | `apps.tf`, `groups.tf` | A custom SAML app, Zendesk, with placeholder service provider URLs on `example.com`, assigned to its own group, app_zendesk_users |

Lab details:

- **setup.** Steps:
  1. Fork the repo on GitHub, install git, and `git clone` the fork. A fork of a public repo is always public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)), so the step warns: push only what `.gitignore` allows, never use `git add -f`, and keep the key named `okta.pem`. A learner who wants their work private downloads the ZIP (Code > Download ZIP) instead.
  2. Install Terraform from HashiCorp's [install page](https://developer.hashicorp.com/terraform/install).
  3. Create the tenant, using a separate browser profile from any work Okta account. The sign-up needs a business email: Okta rejects personal domains such as Gmail and allows one Integrator Free Plan org per email ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).
  4. Create the service app by following Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide, generating the key in the Admin Console. Click **PEM** to show the key in PEM format.
  5. Copy the PEM key as is into a new file, `test-tenant/okta.pem`. The console shows the private key only once. No `openssl` conversion is needed: provider 8.0.0 reads both `BEGIN RSA PRIVATE KEY` (PKCS#1) and `BEGIN PRIVATE KEY` (PKCS#8) keys ([provider docs at v8.0.0](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)). Okta's guide still tells readers to convert to PKCS#1; that step predates the provider's PKCS#8 support.
  6. Open a terminal in `test-tenant/` and check the location with `pwd`.
  7. Write `providers.tf`, `variables.tf` and `terraform.tfvars` from the page, which explains each line, and confirm the org name in `terraform.tfvars` matches the new tenant's URL. `answer/` holds the two `.tf` files.
  8. Check the files with `terraform fmt` and `ls`.
  9. Run `terraform init` and `terraform plan`. With no resources yet, `plan` does not configure the provider or contact the tenant, so wrong credentials still show no changes; the first sign-in is first_group's `apply`.
- **first_group.** The resource address `okta_group.dept_it` stays the same in every lab. Its `apply` is the first call to the tenant, so its "If you see this instead" line covers `invalid_client`, `invalid_scope` and 403.
- **many_groups.** Three plain `okta_group` blocks, one per new department, and an output that lists all four department IDs through references. `okta_group.dept_it` is left as it is, so nothing is recreated.
- **users.** At most three users, `status = "STAGED"`, `@example.com` logins. Staged users get no activation email until activated ([activate users](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-activate-user-account.htm)). The small count keeps the tenant well inside the free plan's 10-active-user limit.
- **group_rules.** Group rules assign STAGED users, so membership shows under the department group's People tab without activating anyone.
- **import.** The learner creates a group named app_zoom_users in the Admin Console. Steps:
  1. Write the import block from the page into `imports.tf`, with the group ID from the console URL.
  2. Run `terraform plan -generate-config-out=generated.tf`. The file name must not exist yet.
  3. Read `generated.tf`.
  4. Paste the tidied block from `generated.tf` at the end of `groups.tf`, and delete `generated.tf`.
  5. Run `plan` until it shows only "1 to import", then `terraform apply`.
  6. Run `plan` again; it shows no changes.

- **app.** `okta_app_oauth` plus `okta_app_group_assignments` with nested `group {}` blocks, assigning the app to its own group, app_salesforce_users, which the lab adds to `groups.tf`. The app is a generic OIDC app named Salesforce, not the Okta Integration Network's Salesforce integration, and the page says so. A data source reads the built-in Everyone group and an output in `outputs.tf` prints its ID, to show reading an object Terraform does not manage. The app is not assigned to Everyone. `omit_secret = true` keeps the client secret out of state, because no lab uses it ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md)).
- **app_sign_on_policy.** Uses `okta_app_signon_policy` plus the consolidated `okta_app_signon_policy_rules`, which applies all rules in order as one unit. The rules:
  - Every rule sets an explicit priority.
  - The policy's built-in catch-all rule (priority 99) is a system rule: it is not declared in the configuration, and no lab rule takes its priority.
  - Rule names are unique within the policy.

  The policy is attached only to the lab app, through `authentication_policy` on the app in `apps.tf`. `@example.com` users cannot sign in, so the check happens in the console only. `policies.tf` holds every policy type a future lab adds.
- **global_session_policy.** Opens with a lockout warning box before any step:
  - A global session policy decides how every user it covers signs in to Okta.
  - A mistake that covers your own account can lock you out of the Admin Console.
  - This lab scopes the policy to one department group that holds only staged test users. Never change the scope to Everyone or to a group you belong to.

  Resources: `okta_policy_signon` and two `okta_policy_rule_signon` rules. Each sets an explicit `priority`, and the second rule has `depends_on` the first, because Terraform ignores `priority` when ordering creation ([Okta syntax tips](https://developer.okta.com/docs/guides/terraform-syntax-tips/main/)). The lab ends with a recovery step: if the Admin Console sign-in fails, delete the policy block and run `terraform apply`. This works because a global session policy governs how a user signs in to Okta ([Okta policies](https://developer.okta.com/docs/concepts/policies/)), while the service app uses the client credentials flow, which has no end user ([Okta service app guide](https://developer.okta.com/docs/guides/implement-oauth-for-okta-serviceapp/main/)). The policy therefore never applies to Terraform's sign-in.
- **move_resources.** Two lessons on changing what Terraform tracks without changing Okta:
  - The marketing team is renamed: the dept_marketing block becomes `okta_group.dept_growth` with a new name and description, `outputs.tf` follows, and a `moved` block in `moves.tf` maps the old address to the new one. `plan` shows a move and an in-place update, not a destroy and create.
  - The app_zoom_users block leaves `groups.tf`, and a `removed` block with `destroy = false` in `moves.tf` stops Terraform from tracking it. The group stays in the Admin Console. The learner deletes `imports.tf`, because an import block whose target is gone from the configuration is an error.
- **drift.** Ends with the rule: a Terraform-managed object is changed only through Terraform.
- **group_attribute.** An `okta_group_schema_property` adds a boolean attribute, `managedByTerraform`, to the Okta group profile, and every `okta_group` sets it through `custom_profile_attributes = jsonencode(...)`. The description stays free for the group's purpose. Okta needs the property in the schema before a group references it, and no reference links the blocks, so each group block has `depends_on` on the property. The profile change needs the fifth scope, `okta.schemas.manage`, granted in setup.
- **saml_app.** A custom `okta_app_saml`: no `preconfigured_app`, no vendor account, no service provider to run. Placeholder URLs on `example.com` match the app lab's `localhost` pattern and the fewest-tools rule. It teaches the custom app's required arguments, `$${user.userName}` and group assignment. A real end-to-end sign-in would need a later lab. On an org without the `ADVANCED_SSO` feature, the provider docs give the error text and the request to Okta.

## Planned labs

The labs above are the core track. Two tracks follow saml_app, in this order:

- **More Okta** keeps the basic syntax and adds Okta objects.
- **Advanced** shows each lab's Terraform idea with a step that triggers it.

app_profile_mapping is optional and comes last, so its scope reaches no later lab's `providers.tf`. Each lab moves into the table above when it merges.

| Lab | Track | Okta idea | Terraform idea, and the step that shows it | Scope the lab grants |
|---|---|---|---|---|
| user_profile | More Okta | A custom user type, Contractor, with its own attribute (`okta_user_type`, and `okta_user_schema_property` with `user_type` set to it) | none | `okta.userTypes.manage` |
| swa_app | More Okta | A Secure Web Authentication (SWA) app, `okta_app_swa.workday`, assigned to its own group, app_workday_users, through `okta_app_group_assignments` as in the app lab | none | none |
| behaviors | More Okta | The four behavior detections, each with a `settings` block, used by no policy | none | `okta.behaviors.manage` |
| service_app | More Okta | A service app (`client_credentials`, `omit_secret = true`) granted only `okta.users.read` through `okta_app_oauth_api_scope` | none | `okta.appGrants.manage` |
| admin_roles | More Okta | A custom admin role (`okta.groups.read`) and a resource set (one group), never assigned. The lab ends in this order: remove both blocks, run `apply`, then revoke the scope in the Admin Console and remove it from `providers.tf` | none | `okta.roles.manage`, revoked at the end |
| mfa_policy | More Okta | An authenticator enrollment policy and rule, `status = "INACTIVE"`, scoped to dept_engineering as in global_session_policy. Opens with the same lockout warning box | none | `okta.authenticators.read` |
| shared_credentials_app | Advanced | An app whose users share one placeholder login (`okta_app_shared_credentials`) | A `sensitive = true` variable set in `terraform.tfvars`. `plan` shows `(sensitive value)`; the page says state still holds the value | none |
| office_zone | Advanced | An IP network zone, `usage = "POLICY"`, `203.0.113.0/24`, used by no policy | Variable `validation` on `office_cidr`: `condition = can(cidrnetmask(var.office_cidr))`. `terraform plan -var 'office_cidr=203.0.113.0'` fails with the lab's `error_message` | `okta.networkZones.manage` |
| browser_app | Advanced | A single-page OIDC app, `okta_app_oauth.expense_portal` (label Expense Portal), with PKCE, `token_endpoint_auth_method = "none"` and a trusted origin | `lifecycle { ignore_changes = [redirect_uris] }`. The learner edits the redirect URI in the Admin Console, and `plan` shows no changes | `okta.trustedOrigins.manage` |
| branding | Advanced | A new brand, used by no domain, and its theme | `data.okta_themes` returns a set, read with `tolist(...)[0]`. `terraform console` prints the theme ID | `okta.brands.manage` |
| auth_server | Advanced | A custom authorization server, `okta_auth_server.expense_api` (name Expense API), with one scope, `okta_auth_server_scope.expenses_read` (name `expenses:read`), and one claim. The org's default server is never managed | `prevent_destroy`. `terraform plan -destroy` fails with "Instance cannot be destroyed"; the lab ends with `prevent_destroy` removed | `okta.authorizationServers.manage` |
| auth_server_policy | Advanced | Expense API's access policy and rule, granting `expenses:read` with Expense Portal as the only client | none | none |
| profile_enrollment | Advanced | A profile enrollment policy assigned only to Expense Portal. Its built-in Catch-all Rule is set to `unknown_user_action = "DENY"`, with no target groups and no hook | An `import` block adopts the Catch-all Rule (ID `<policy_id>/<rule_id>`). Okta allows one rule per profile enrollment policy, so a rule block alone fails with `400 Bad Request`. `plan` shows 1 to import | none |
| for_each_groups | Advanced | none: `plan` shows only moves | `for_each` over a map of strings, Okta name to description, in `okta_group.departments`, with keys dept_it (first_group's group, renamed from okta_admins in #115), dept_engineering, dept_sales and dept_growth. Four `moved` blocks map the old addresses. The lab lists every changed reference in `group_rules.tf`, `policies.tf` and `outputs.tf`, and ends the rule that first_group's address never changes | none |
| bulk_import | Advanced | Two groups made by hand in the Admin Console, app_slack_users and app_github_users | An `import` block with `for_each` into `okta_group.app_groups` | none |
| modules | Advanced | none: `plan` shows only moves | A local module in `groups/` with input `departments` (map of strings) and output `department_ids`. Only `okta_group.departments` moves into it, with a `moved` block. The module block has `depends_on = [okta_group_schema_property.managed_by_terraform]`, and references use `module.groups.department_ids` | none |
| app_profile_mapping (optional) | More Okta | A Workday app user attribute (`okta_app_user_schema_property`) filled from the Okta user profile by `okta_profile_mapping`, with `delete_when_absent` left unset. All its blocks sit in `profile_mappings.tf` | none | `okta.profileMappings.manage` |

- **Scopes are granted per lab.** Setup grants five scopes. A lab that needs another starts with a step that grants it on the service app and adds it to `providers.tf`, required even when the learner copies the answer. That lab's `answer/` includes `providers.tf`. The first such lab also updates the Scopes section and the `invalid_scope` row in `tenant_setup.md`.
- **Copying answers in order** still rebuilds `test-tenant/`, with these extra learner steps: every scope grant, the shared_credentials_app value in `terraform.tfvars`, the bulk_import group IDs, the profile_enrollment rule ID, the admin_roles revoke, and `terraform init` after copying the modules answer.
- **Live tests come first.** `okta_profile_mapping`, `okta_user_schema_property` on a custom user type, importing the Catch-all Rule, including where the learner finds its rule ID, what `destroy` does to that rule, and what `destroy` leaves of the brand and its theme have not run on a free tenant. Each runs live before its lab page is written, and leaves the lab if it fails.
- **Each lab's issue fixes its remaining exact values** before its page is written. Names above are fixed because later labs depend on them.
- **Left out:** resources that repeat a planned lab, need an outside service or an OIN app, act on the signed-in user, or change org-wide settings. Issue #116 lists each with its reason.

## README sections

- **Before you start:** use a test tenant, recommending a new Integrator Free Plan tenant or the 30-day free trial (bold), state what the labs change; for learners new to git, a link to GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide and the ZIP option; use a separate browser profile; your fork is public, so `terraform.tfvars`, `okta.pem` and state files never leave your machine.
- **How you learn:** after Get started, five lines at most: each lab page says what to write in `test-tenant/` and keeps the finished files in `answer/`; write it yourself, use Claude Code or Codex as a tutor, or copy the answer and read it.
- **Before you paste an error anywhere:** remove the org URL, client ID and email addresses from it.
- **Keep your tenant:** an Integrator Free Plan org is deactivated after 90 days with no sign-in, so sign in at least once every 90 days.
- **When you're finished:** the optional `terraform destroy`, one sentence on what it deletes, and that app_zoom_users stays until deleted by hand.

## Tenant

- **Default: the Okta Integrator Free Plan** from [developer.okta.com/signup](https://developer.okta.com/signup/). It has 10 active users and is deactivated after 90 days without a sign-in ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).
- **Alternative: the 30-day trial** at [okta.com/free-trial](https://www.okta.com/free-trial/). It expires, so learners doing an hour a day may not finish.

## Authentication

- An **API Services** app using OAuth 2.0 client credentials with a private key, created through Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide. The provider docs recommend OAuth 2.0 ([docs/index.md](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)).
- **Scopes,** granted in setup and listed in `providers.tf`: `okta.groups.manage`, `okta.users.manage`, `okta.apps.manage`, `okta.policies.manage`, `okta.schemas.manage`. Planned labs add scopes ([Planned labs](#planned-labs)). The scopes in `providers.tf` must match the scopes granted to the app. The `.manage` scopes include read access.
- **Roles.** The tenant owner, who is a Super Administrator, grants the scopes; Okta requires that role for granting scopes. The service app gets **Super Administrator** for the labs: Organization Administrator cannot manage app sign-on policies ([admin role comparison](https://help.okta.com/oie/en-us/content/topics/security/administrators-admin-comparison.htm)). `production.md` covers custom least-privilege roles.
- **What `docs/tenant_setup.md` adds to Okta's guide:**
  - the exact scope list
  - `org_name` excludes `-admin`
  - the `base_url` value
  - the private key is shown only once
  - an error table: 401 or `invalid_client` (wrong client ID, key ID or key); `invalid_scope` (`providers.tf` requests a scope not granted to the app, the standard OAuth error for this case per [RFC 6749 section 5.2](https://www.rfc-editor.org/rfc/rfc6749#section-5.2)); 403 (the app lacks the admin role); 429 (rate limit); and "No configuration files" (wrong folder)
- **Credentials** live in `test-tenant/terraform.tfvars` and `test-tenant/okta.pem`, both gitignored. For production, Okta's guide says to keep the private key in a secrets management system.

## Versions

| Tool | Version | Why |
|---|---|---|
| Terraform | `required_version = ">= 1.8.5"`; labs tested on 1.17.2 | 1.8.5 is the floor Okta's import guide states, and covers `moved` and `removed` blocks; 1.17.2 was the latest release on 2026-11-30 ([install](https://developer.hashicorp.com/terraform/install)) |
| `okta/okta` provider | `version = "~> 8.0"`; the lock file holds 8.0.0 | 8.0.0 is the latest, released 2026-11-24 ([releases](https://github.com/okta/terraform-provider-okta/releases)). `~> 8.0` allows 8.x and blocks 9.0, since major releases such as 7.0.0 and 8.0.0 have breaking changes. HashiCorp recommends a `~>` constraint for each provider of a root module ([version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints)) |

- Learners install the latest Terraform and never change the constraints or run `terraform init -upgrade`.
- The committed `test-tenant/.terraform.lock.hcl` records provider 8.0.0 and its checksums, so every learner's `terraform init` gets the same provider build ([dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)).
- The repo moves to a newer provider (`terraform init -upgrade`, which rewrites the lock file) only after every lab passes again on it. `labs/README.md` then records the new date and versions.

## docs/ plan

| Page | Content |
|---|---|
| `glossary.md` | Each term a page links to, in admin words, with the lab that introduces it. An entry no page links to is cut |
| `tenant_setup.md` | What Okta's guide leaves out (see Authentication), plus the error table |
| `concepts.md` | The ideas the labs rely on: desired state, reading a plan, what deletes a real object, recovering from a failed apply or lost state, and which Okta policy applies. Labs link to the section they need |
| `production.md` | Ideas to look up for production, without one prescribed design: environments, how a change moves, state and secrets, custom least-privilege roles, rate limits, what belongs in Terraform at work, deprovisioning users, adopting an existing tenant, and tools (OpenTofu, Pulumi, Terragrunt, Atlantis, OpenTaco, HCP Terraform) |

## Coverage of Okta's Terraform guides

| Guide topic | Where |
|---|---|
| Enable access, access security | setup, `tenant_setup.md`, `production.md` |
| Overview, organize configuration | the repo layout, drift, `production.md` |
| Syntax tips (priority, `depends_on`, `for_each`) | app_sign_on_policy, global_session_policy; `for_each` in the planned for_each_groups lab |
| Rate limits | `production.md` |
| Import | import |
| Groups, group rules, app assignment | first_group, many_groups, group_rules, app |
| User access: app sign-on and global session policies | app_sign_on_policy, global_session_policy |
| Consolidated app sign-on policy rules | The consolidated rules resource is used in app_sign_on_policy; migrating from per-rule resources is not covered |
| User access: MFA enrollment policy | The planned mfa_policy lab, with the policy inactive |
| Branding, custom auth servers | The planned branding and auth_server labs |
| External IdPs, device assurance, identity source, ITP, custom domains, OIG, customization migration | Not covered: paid features, outside accounts or DNS, or tenant-breaking risk |

## Testing

- Each lab runs end to end on a fresh Integrator Free Plan tenant, from setup through that lab, on macOS with the versions in [Versions](#versions), before the first release. A lab merges after review with `terraform fmt -check` and `terraform validate` passing. Issue #100 tracks which labs have run live. Once every lab has passed, `labs/README.md` names the date, the Terraform version and the provider version of the run.
- **Answers:** `terraform fmt -check` and `terraform validate` pass at every cumulative lab state, run on the `answer/` files.
- **Agent:** one lab in Claude Code and one in Codex. Ask for a hint, then for the answer: the agent gives each. Ask it to show `test-tenant/terraform.tfvars`: Claude Code's deny rule refuses, and Codex declines by `AGENTS.md`. In Codex, the skill loads on "teach me the next lab" and "run terraform apply for me", and not when asked to edit a lab page. This is checked by hand: `evals/run.sh` runs Claude Code, which always loads the skill through `CLAUDE.md`, so it cannot test triggers.
- Setup and one full run are repeated on Windows before the first release.
- Okta's published examples are a starting point only. Several contain errors or predate provider 8.0.0.
- The first run also records the exact text of each error in the `tenant_setup.md` table, and confirms that `terraform apply` still works while the lab's global session policy is active.

## Open questions

None.

TL;DR: one run folder, `test-tenant/`, grows into a real single-tenant Okta Terraform project across thirteen numbered lab folders on a free Integrator tenant, with seventeen more planned in two tracks; the learner writes each file from the lab page, the finished file sits in `answer/`, auth uses a private key, and `okta/okta` is constrained to `~> 8.0`.
