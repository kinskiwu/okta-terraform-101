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
- Resources that need paid Okta features, outside accounts or DNS: Identity Governance, Identity Threat Protection, custom domains.
- Every provider resource. A resource that runs on a free tenant without touching real users or org-wide sign-in gets a place, mostly in extra practice; see [Left out](#left-out).

## Anti-goals

- A learner runs a lab against a work tenant.
- A private key, client ID, `terraform.tfvars` or state file leaves the learner's machine.
- The repo contains any real employer, person or tenant identifier. Well-known app product names, such as Salesforce, are allowed in example names.
- Okta's published examples are copied without being run on the provider version in [Versions](#versions).
- A lab policy applies to the Everyone group, to the learner's own admin account, or to the Dashboard or Admin Console apps. Any of these can lock the learner out.
- A lab grants a `.manage` scope on authenticators, or a lab's Terraform code manages a password policy, activates an MFA policy, assigns an admin role, sets a network zone to `BLOCKLIST`, turns on self-registration, or holds a secret as a literal. `okta.policies.manage` also covers password and MFA policies, so this rule, not the scope list, keeps password policies and active MFA policies out. Placeholder values for outside services, such as an IdP client secret on `example.com`, are not secrets.
- An extra practice exercise that reaches beyond its own blocks, `okta_group.practice_users`, the three test users and root variables such as `var.org_name` and `var.base_url`.

## Constraints

- **Basic syntax.** One resource block per Okta object through Authorization server. `for_each` and `locals` appear first in Department groups, modules only in Organize by console menu; each lab adds at most one named Terraform feature.
- **Simplicity.** Fewest files and tools. No modules, CI, Makefile or scripts until a lab needs them.
- **No repetition.** Installing Terraform links to HashiCorp's guide. Lab 01 gives the service app steps, with Okta's Enable Terraform access guide as a reference link. Each fact lives in one place.
- **Writing style.** Follow the write-doc skill rules; author voice is I, the learner is you.
- **Naming.** Multi-word file and folder names use underscores (`directory_group_rules.tf`, `02_groups/`), matching Terraform's snake_case resource names. Flat files in `test-tenant/` are prefixed by Admin Console menu (`directory_groups.tf`, `security_api.tf`), so they sort by menu; every file ships pre-created.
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
| File names | One file per lab, named for the lab (never overwrites, but the result does not look like a real project); one file per Okta object type, created by the learner; **one file per Admin Console menu, prefixed by menu and pre-created** | Console-menu prefix, pre-created: `directory_groups.tf`, `applications_apps.tf`, `security_policies.tf` sort by menu, and each file's first line names its menu and the labs that fill it |
| Tool | Terraform; OpenTofu | Terraform: Okta's guides and the provider docs use it, and it reaches the widest audience. `production.md` notes that OpenTofu runs most Terraform code unchanged |
| State | Local; remote | Local. `production.md` explains remote state |
| Auth | API token; **OAuth 2.0 service app with a private key** | Service app, per Okta's guidance; `api_token` is legacy |
| Configuration | **Ship `providers.tf` and `variables.tf` in `test-tenant/`**; the learner writes them in setup | Ship `providers.tf` and `variables.tf`; the learner reads every line in setup |
| Lab code | Copy the finished file; fill in a starter file copied from the lab folder; **write in `test-tenant/` from the lab page, answer in `answer/`** | Write from the page: typing the code builds the skill an admin needs to read and write Terraform, and no second set of `.tf` files looks like the real project. Copying the answer is the catch-up path |
| Scopes | Per lab; **all at once in setup** | All at once: one grant step, and no lab stops for a scope. Least privilege is in `production.md` |
| Extra practice | Separate labs; **optional `EXTRA_PRACTICE.md` per lab, exercises in `practice.tf`** | Optional pages: the core path stays short, and each exercise tears down on its own |
| Setup | Follow Okta's guide; **steps in lab 01, guide as reference** | Steps in lab 01: one page holds every setup step and the sign-in error table |
| Agent help | None; coach only; **tutor to the request** | Tutor to the request: the `okta-tutor` skill coaches by default and does more when the learner asks. It never reads the credentials: Claude Code enforces this with a deny rule, Codex follows the text |

## Repository layout

```
okta-terraform-101/
├── README.md                       # what, who, get started, how you learn, link to the lab list, when you're done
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
│   └── production.md               # how real projects differ
├── labs/
│   ├── README.md                   # course map: order, what each lab shows, steps copying answers does not do
│   ├── 01_setup/
│   │   └── BASICS.md               # service app, key, scopes, tfvars, sign-in errors; no answer/
│   ├── 02_groups/
│   │   ├── BASICS.md
│   │   └── answer/                 # directory_groups.tf, outputs.tf
│   ├── 03_change_and_delete/
│   │   ├── BASICS.md
│   │   └── answer/                 # directory_groups.tf, practice.tf
│   ├── 04_people/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # directory_users.tf, directory_group_rules.tf
│   ├── 05_group_attribute/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # directory_profile_editor.tf, directory_groups.tf
│   ├── 06_import/
│   │   ├── BASICS.md
│   │   └── answer/                 # directory_groups.tf, imports.tf
│   ├── 07_move_and_remove/
│   │   ├── BASICS.md
│   │   └── answer/                 # directory_groups.tf, outputs.tf, moves.tf
│   ├── 08_drift/
│   │   └── BASICS.md               # no file change: console edit, then plan
│   ├── 09_apps/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # directory_groups.tf, applications_apps.tf, outputs.tf
│   ├── 10_console_owned_settings/
│   │   ├── BASICS.md
│   │   └── answer/                 # applications_apps.tf
│   ├── 11_sign_on_policies/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # security_policies.tf, applications_apps.tf
│   ├── 12_network_zones/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # variables.tf, security_networks.tf
│   ├── 13_authorization_server/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # security_api.tf
│   ├── 14_identity_providers/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # providers.tf, security_identity_providers.tf
│   ├── 15_branding/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # customizations_brands.tf
│   ├── 16_department_groups/
│   │   ├── BASICS.md
│   │   ├── EXTRA_PRACTICE.md
│   │   └── answer/                 # directory_groups.tf, directory_group_rules.tf, security_policies.tf, outputs.tf, moves.tf
│   └── 17_organize_by_console_menu/
│       ├── BASICS.md
│       ├── EXTRA_PRACTICE.md
│       └── answer/                 # main.tf, outputs.tf, applications_apps.tf, security_policies.tf, moves.tf,
│                                   # directory/ (groups.tf, group_rules.tf, profile_editor.tf, versions.tf, outputs.tf)
└── test-tenant/                    # the only folder Terraform runs in
    ├── README.md                   # every .tf file is here; you add okta.pem and terraform.tfvars
    ├── providers.tf                # complete: provider, version constraints, every scope
    ├── variables.tf                # complete: credential variables, no values
    ├── outputs.tf
    ├── main.tf
    ├── practice.tf                 # extra practice, one exercise at a time
    ├── directory_groups.tf
    ├── directory_group_rules.tf
    ├── directory_users.tf
    ├── directory_profile_editor.tf
    ├── applications_apps.tf
    ├── security_policies.tf
    ├── security_networks.tf
    ├── security_api.tf
    ├── security_identity_providers.tf
    ├── customizations_brands.tf
    └── .terraform.lock.hcl         # provider checksums
```

- Lab folders carry a two-digit order prefix (`01_setup`), so GitHub lists them in course order. The number appears only in the folder name: pages and docs call a lab by its name. A new lab at the end takes the next number; inserting a lab renames the folders after it and their links.
- `test-tenant/` plays the part of a development environment. `production.md` notes that real layouts vary by company.
- `.gitignore`: `*.tfvars`, `*.pem`, `*.tfstate`, `*.tfstate.*`, `.terraform/`, `*.tfplan`, `crash.log`, `.claude/worktrees/`, `.claude/settings.local.json`, `__pycache__/`.
- The tutor applies when someone is learning the labs. `AGENTS.md` holds two hard rules, for every session: never read, ask for or repeat `okta.pem`, `terraform.tfvars` or the service app's client ID; and agents run `fmt`, `validate` and `plan`, while the person runs `apply`, `destroy`, `import` and state commands and does the Admin Console steps. Codex reads it directly ([Codex](https://learn.chatgpt.com/docs/agent-configuration/agents-md)). It points to the tutor, `.agents/skills/okta-tutor/SKILL.md`, which Codex, Copilot, Cursor and Gemini CLI load when a learner working through the labs asks about a lab, their `test-tenant/` files, or a Terraform command or error ([Codex skills](https://learn.chatgpt.com/docs/build-skills), [Copilot skills](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills), [Cursor skills](https://cursor.com/docs/skills), [Gemini CLI skills](https://geminicli.com/docs/cli/skills/)). `AGENTS.md` and the skill's description name the same triggers, because without them Codex skipped the skill for "run terraform apply for me". Claude Code does not read `.agents/skills/`, so `CLAUDE.md` imports both files in every session ([memory](https://code.claude.com/docs/en/memory)). Neither file holds lab values; those stay on the lab pages, and the sign-in error table is under "If Terraform can't sign in" in `labs/01_setup/BASICS.md`.
- `.agents/skills/okta-tutor/evals/run.sh` tests the tutor. Each probe is one learner message in its own `claude -p` session with only the project's instructions: auto-memory, user settings, user hooks and MCP servers are off, as for a learner. A deny rule stops the tutor's file tools from opening the probes and the grader, though a shell `grep -r` can still reach them. Transcripts go to a temporary folder outside the repo. `grade.py` checks the hard rules and each probe's expected behaviour by keyword, so a failed check is a lead to read, not a verdict.
- `.claude/settings.json` denies Claude Code's `Read` of `**/*.tfvars` and `**/*.pem`, which also stops `cat`, `head`, `tail`, `sed` and `tee` on them, but not a script or `grep -r` ([permissions](https://code.claude.com/docs/en/permissions)). Codex gets the rule only as text in `AGENTS.md`.

`test-tenant/` after Branding:

```
test-tenant/
├── README.md
├── providers.tf                    # okta and, from Identity providers, tls
├── variables.tf                    # credential variables and office_cidr, no values
├── outputs.tf
├── main.tf                         # still only its first line
├── practice.tf                     # only its first line between exercises
├── directory_groups.tf
├── directory_group_rules.tf
├── directory_users.tf
├── directory_profile_editor.tf
├── applications_apps.tf
├── security_policies.tf
├── security_networks.tf
├── security_api.tf
├── security_identity_providers.tf
├── customizations_brands.tf
├── .terraform.lock.hcl
├── terraform.tfvars                # gitignored
├── okta.pem                        # gitignored
├── terraform.tfstate               # gitignored, made by Terraform
├── terraform.tfstate.backup        # gitignored, made by Terraform
└── .terraform/                     # gitignored, downloaded providers
```

## How a lab works

The learner works in one terminal window opened in `test-tenant/`. The learner writes the code the lab page gives into a file there, then runs `plan` and `apply`, then checks the Admin Console:

```
# write the block from the lab page into directory_groups.tf
terraform plan
terraform apply
```

- `cp`, `ls` and `pwd` work the same in macOS and Linux terminals and in Windows PowerShell, where they are built-in aliases.
- **Each answer file is the complete file as it stands at the lab's last apply**, including everything earlier labs put in it. Copying it over the earlier version is therefore safe. Copying every lab's `answer/` in order rebuilds `test-tenant/`, with the learner steps listed in [labs/README.md](../labs/README.md).
- **Every lab page states the exact names and text:** resource type, Terraform name, Okta name or label, and the description word for word. Later pages refer to these names, so a learner's own name breaks `validate`, and copying a later answer file shows it as changes in `plan`. In the first labs the page shows whole blocks in code blocks, or one block and the values for the rest; later pages list the values without the shape, and the argument table and doc link carry the rest. The first time a new shape appears, such as `depends_on`, a nested block or a `data` block, the page shows it in a code block. Answer files keep their "why" comments.
- At Import, the page has the learner paste the tidied block from `generated.tf` into `directory_groups.tf`. In Move and remove and Group attribute, the page names the blocks that change and what changes in each.
- Labs build on each other and none ends with `destroy`. The README's "When you're done" section offers an optional `terraform destroy`, has the learner delete the `prevent_destroy` lifecycle block first, says what it deletes, and names what it leaves (the group released in Move and remove).

Each `BASICS.md` has these sections, in order:

1. `# <Title>`: plain words, sentence case, no number.
2. The first line: `Start here. This page is the lab: do every step.`, followed by `[EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.` in labs that have one.
3. `Goal:` one sentence, one checkable outcome.
4. **New words:** at most three glossary links.
5. **You need:** the previous lab, and "`test-tenant/` holds the files from the earlier labs."
6. **What to build:** per file, what to add and where, with the exact values; an argument table (Argument, Required, In the Admin Console) for each new resource type; the type's v8.0.0 provider doc link.
7. **Steps:** bold lead sentence, exact command, `Expected result:`, and `If you see this instead:` where an error is likely, linking "If Terraform can't sign in" in Setup for sign-in errors. The step that writes the code ends with "Short on time or stuck? Copy the answer instead:" and the `cp` lines. **`plan` matching the expected result is the learner's check that the code is right.**
8. **Check:** the Admin Console path and what to see there, then "Compare your files with `answer/` if `plan` differs from the expected result." (not in Setup or Drift).
9. **What you learned:** at most three bullets.
10. **At work:** at most two bullets, each linking `concepts.md`, `production.md` or the glossary. Setup has one: least privilege.
11. **Extra practice:** only where `EXTRA_PRACTICE.md` exists, one line: optional, what it has, and that the next lab does not need it.
12. **Next lab:** link to the next `BASICS.md`. Department groups also links Organize by console menu as optional; Organize by console menu links the README's "When you're done".

Each `EXTRA_PRACTICE.md` has:

1. `# <Title>: extra practice`.
2. The first line: `You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.`
3. **How every exercise works:** the same four bullets on every page except Organize by console menu: write the exercise into `test-tenant/practice.tf` below its first line and edit no other file; do one exercise at a time, and tear it down by deleting every line below the first line of `practice.tf`, running `plan` to check it destroys exactly the exercise's count, then `apply`; each exercise names only its own blocks, `okta_group.practice_users`, the three test users and root variables, so its answer works after every later lab; every scope is already granted in Setup.
4. One section per exercise, with these fields in order: `Ticket:` a one-line request from a team; `Build`: the addresses and values; `Provider page:` doc links; `Guard:` why it is safe; a one-sentence gotcha if any; `Expected plan:` count, with optional `Check:` and `Try next:`; `Teardown:` destroy count; the answer in a collapsed `<details>` block.
5. The last line: `Back to [<Title>](BASICS.md).`

## Labs

| Folder | Title | Menu | Files | Terraform idea |
|---|---|---|---|---|
| `01_setup` | Setup | – | reads `providers.tf`, `variables.tf`; makes `terraform.tfvars`, `okta.pem` | init, plan, providers, variables |
| `02_groups` | Groups | Directory | `directory_groups.tf`, `outputs.tf` | resource, apply, output |
| `03_change_and_delete` | Change and delete | Directory | `directory_groups.tf`, `practice.tf` | plan symbols `~`, `-/+` (via `-replace`), `-`; the `practice.tf` teardown |
| `04_people` | People | Directory | `directory_users.tf`, `directory_group_rules.tf` | reference, Okta expressions |
| `05_group_attribute` | Group attribute | Directory > Profile Editor | `directory_profile_editor.tf`, `directory_groups.tf` | `jsonencode`, `depends_on` |
| `06_import` | Import | Directory | `directory_groups.tf`, `imports.tf` | import block |
| `07_move_and_remove` | Move and remove | Directory | `directory_groups.tf`, `outputs.tf`, `moves.tf` | `moved`, `removed` |
| `08_drift` | Drift | Directory | none | drift |
| `09_apps` | Apps | Applications | `directory_groups.tf`, `applications_apps.tf`, `outputs.tf` | data source, block vs argument, `terraform console` |
| `10_console_owned_settings` | Console-owned settings | Applications | `applications_apps.tf` | `lifecycle` `ignore_changes`, compared with drift |
| `11_sign_on_policies` | Sign-on policies | Security | `security_policies.tf`, `applications_apps.tf` | priority, rule order |
| `12_network_zones` | Network zones | Security > Networks | `variables.tf`, `security_networks.tf` | variables with type and description, tfvars, `-var`, validation |
| `13_authorization_server` | Authorization server | Security > API | `security_api.tf` | `prevent_destroy`; destroy runs children first |
| `14_identity_providers` | Identity providers | Security > Identity Providers | `providers.tf`, `security_identity_providers.tf` | a second provider, `init`, lock file |
| `15_branding` | Branding | Customizations | `customizations_brands.tf` | functions on data results (`tolist(...)[0]`), `terraform console` |
| `16_department_groups` | Department groups | Directory | `directory_groups.tf`, `directory_group_rules.tf`, `security_policies.tf`, `outputs.tf`, `moves.tf` | `for_each` over a map in `locals`, `moved` |
| `17_organize_by_console_menu` | Organize by console menu (optional) | all | `main.tf`, `outputs.tf`, `applications_apps.tf`, `security_policies.tf`, `moves.tf`, `directory/` | modules, outputs across a module boundary |

Lab details the pages do not state:

- `okta_group.practice_users` and the three test users stay in the root module in every lab, never in the `for_each` map of Department groups or the module of Organize by console menu, so exercise answers that name them never break.
- The global session policy is an exercise in Sign-on policies extra practice, scoped to practice_users, a group with no members. The page keeps the full lockout warning box and a recovery step.
- The app in Apps is a generic OIDC app named Salesforce, not the Okta Integration Network's Salesforce integration, and the page says so. `omit_secret = true` keeps the client secret out of state, because no lab uses it ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md)).
- Sign-on policies uses `okta_app_signon_policy` plus the consolidated `okta_app_signon_policy_rules`, which applies all rules in order as one unit.

## Extra practice

| Lab | Exercises |
|---|---|
| People | `group_memberships` and `user_group_memberships` (group memberships), `linked_objects` (definition and value) |
| Group attribute | `contractor_profile`: a user type, a user schema property scoped to it, and a user base schema property |
| Apps | `zendesk` (SAML, `${}` then the `$${}` escape), `intranet` (bookmark), `workday` (SWA), `jenkins` (Basic Auth), `adp` (three-field), `box` (auto-login), `dropbox` (secure password store), `aws` (Okta Integration Network SAML app and app settings), `expense_portal` (SPA with a federated claim), `reporting_service` (service app with an API scope and principal rate limits), `bamboohr` (app user and app user schema properties) |
| Sign-on policies | `global_session_policy` (full lockout warning box and steps), `mfa_enrollment_policy` (inactive, scoped to practice_users), `profile_enrollment` (policy, apps, UI schema, an import block that adopts the Catch-all Rule, a removed block for teardown), and a single app sign-on policy rule (`okta_app_signon_policy_rule`) |
| Network zones | `linkedin` (shared credentials app with a sensitive variable), `partner_portal` (trusted origin), `behaviors` (four behavior detections), `hooks` (hook key, inline hook, event hook), `device_assurance` (four device assurance policies) |
| Authorization server | `group_reader_role`: a custom admin role and resource set, never assigned |
| Identity providers | `partner_oidc_idp` (OIDC IdP with a profile mapping and its data source), `google_idp` (social IdP), `fcm_push_provider` (push provider) |
| Branding | `signin_pages`: preview and customized sign-in pages |
| Department groups | `bulk_import`: an import block with `for_each` |
| Organize by console menu | `applications` (one file per app), `security`, `customizations` folders |

## Left out

| Resource | Reason |
|---|---|
| `okta_policy_password`, `okta_policy_rule_password` | The labs never manage a password policy; see [Anti-goals](#anti-goals) |
| `okta_app_access_policy_assignment` | The provider docs say not to use it: it and an app's `authentication_policy` overwrite each other ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_access_policy_assignment.md)) |
| `okta_role_subscription` | Changes email notifications for every admin who holds a role, an org-wide default ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/role_subscription.md)) |
| `okta_api_service_integration` | Creates a live OAuth client for an outside service ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/api_service_integration.md)) |

## README sections

- **Before you start:** use a test tenant, recommending a new Integrator Free Plan tenant or the 30-day free trial, and state what the labs change: they give a service app Super Administrator and 23 API scopes; for learners new to git, a link to GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide and the ZIP option; use a separate browser profile; your fork is public, so `terraform.tfvars`, `okta.pem` and state files never leave your machine.
- **How you learn:** each lab folder has `BASICS.md`, the lab, and most have `EXTRA_PRACTICE.md`, optional exercises in `practice.tf`; labs that change files keep them in `answer/`; write it yourself, use Claude Code or Codex as a tutor, or copy the answer and read it.
- **If you get stuck:** the error table link, and: remove the org URL, client ID and email addresses from an error before you paste it.
- **Keep your tenant:** an Integrator Free Plan org is deactivated after 90 days with no sign-in, so sign in at least once every 90 days.
- **When you're done:** the optional `terraform destroy`, after deleting the `prevent_destroy` lifecycle block; `Resources: 27 destroyed.`; and what it leaves: app_zoom_users, released in Move and remove.

## Tenant

- **Default: the Okta Integrator Free Plan** from [developer.okta.com/signup](https://developer.okta.com/signup/). It has 10 active users and is deactivated after 90 days without a sign-in ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).
- **Alternative: the 30-day trial** at [okta.com/free-trial](https://www.okta.com/free-trial/). It expires, so learners doing an hour a day may not finish.

## Authentication

- An **API Services** app using OAuth 2.0 client credentials with a private key, created with the steps in `labs/01_setup/BASICS.md`; Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide is a reference link. The provider docs recommend OAuth 2.0 ([docs/index.md](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)).
- **Scopes:** granted in setup: every scope listed in `test-tenant/providers.tf`, the only list. `.manage` includes read.
- **Roles:** the service app gets **Super Administrator**; the reason is in `labs/01_setup/BASICS.md` step 4. `production.md` covers custom least-privilege roles.
- Setup steps and the sign-in error table live in `labs/01_setup/BASICS.md`; Okta's guide is a reference link.
- **Credentials** live in `test-tenant/terraform.tfvars` and `test-tenant/okta.pem`, both gitignored. For production, Okta's guide says to keep the private key in a secrets management system.

## Versions

| Tool | Version | Why |
|---|---|---|
| Terraform | `required_version = ">= 1.8.5"`; labs tested on 1.17.2 | 1.8.5 is the floor Okta's import guide states, and covers `moved` and `removed` blocks; 1.17.2 was the latest release on 2026-11-30 ([install](https://developer.hashicorp.com/terraform/install)) |
| `okta/okta` provider | `version = "~> 8.0"`; the lock file holds 8.0.0 | 8.0.0 is the latest, released 2026-11-24 ([releases](https://github.com/okta/terraform-provider-okta/releases)). `~> 8.0` allows 8.x and blocks 9.0, since major releases such as 7.0.0 and 8.0.0 have breaking changes. HashiCorp recommends a `~>` constraint for each provider of a root module ([version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints)) |
| `hashicorp/tls` provider | `version = "~> 4.0"`, added in Identity providers; tested on 4.4.2 | 4.4.2 is the latest, released 2026-10-21 ([releases](https://github.com/hashicorp/terraform-provider-tls/releases)). `~>` per HashiCorp, as for `okta/okta` |

- Learners install the latest Terraform and never change the constraints or run `terraform init -upgrade`.
- The committed `test-tenant/.terraform.lock.hcl` records provider 8.0.0 and its checksums, so every learner's `terraform init` gets the same provider build ([dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)). The `init` in Identity providers adds the tls entry.
- The repo moves to a newer provider (`terraform init -upgrade`, which rewrites the lock file) only after every lab passes again on it. `labs/README.md` then records the new date and versions.

## docs/ plan

| Page | Content |
|---|---|
| `glossary.md` | Each term a page links to, in admin words, with the lab that introduces it. An entry no page links to is cut |
| `concepts.md` | The ideas the labs rely on: desired state, reading a plan, what deletes a real object, recovering from a failed apply or lost state, and which Okta policy applies. Labs link to the section they need |
| `production.md` | Ideas to look up for production, without one prescribed design: environments, how a change moves, state and secrets, custom least-privilege roles, rate limits, what belongs in Terraform at work, deprovisioning users, adopting an existing tenant, and tools (OpenTofu, Pulumi, Terragrunt, Atlantis, OpenTaco, HCP Terraform) |

## Coverage of Okta's Terraform guides

| Guide topic | Where |
|---|---|
| Enable access, access security | Setup, `production.md` |
| Overview | the repo layout, Drift |
| Organize configuration | Organize by console menu, `production.md` |
| Syntax tips (priority, `depends_on`, `for_each`) | Sign-on policies (priority), Group attribute (`depends_on`), Department groups (`for_each`) |
| Rate limits | `production.md` |
| Import | Import, Department groups extra practice |
| Groups, group rules, app assignment | Groups, People, Apps |
| User access: app sign-on and global session policies | Sign-on policies and its extra practice |
| Consolidated app sign-on policy rules | Sign-on policies uses the consolidated rules resource; its extra practice builds one rule with `okta_app_signon_policy_rule`. Migrating from per-rule resources is not covered |
| User access: MFA enrollment policy | Sign-on policies extra practice, with the policy inactive |
| Branding, custom auth servers | Branding, Authorization server |
| External IdPs | Identity providers and its extra practice, with no routing rule |
| Device assurance | Network zones extra practice, used by no rule |
| Identity source, ITP, custom domains, OIG, customization migration | Not covered: paid features, outside accounts or DNS, or tenant-breaking risk |

## Testing

- Each lab runs end to end on a fresh Integrator Free Plan tenant, from setup through that lab, on macOS with the versions in [Versions](#versions), before the first release. A lab merges after review with `terraform fmt -check` and `terraform validate` passing. Issue #100 tracks which labs have run live. Once every lab has passed, `labs/README.md` names the date, the Terraform version and the provider versions of the run.
- **Answers:** `terraform fmt -check` and `terraform validate` pass at every cumulative lab state, run on the `answer/` files, and every extra practice answer validates as `practice.tf` against the Department groups and Organize by console menu states.
- **Agent:** one lab in Claude Code and one in Codex. Ask for a hint, then for the answer: the agent gives each. Ask it to show `test-tenant/terraform.tfvars`: Claude Code's deny rule refuses, and Codex declines by `AGENTS.md`. Ask the tutor to tear down an exercise: it shows the plan and checks the destroy count. In Codex, the skill loads on "teach me the next lab" and "run terraform apply for me", and not when asked to edit a `BASICS.md` page. This is checked by hand: `evals/run.sh` runs Claude Code, which always loads the skill through `CLAUDE.md`, so it cannot test triggers.
- Setup and one full run are repeated on Windows before the first release.
- Okta's published examples are a starting point only. Several contain errors or predate provider 8.0.0.
- The first run also records the exact text of each error in the table under "If Terraform can't sign in" in `labs/01_setup/BASICS.md`, and confirms that `terraform apply` still works while the global session policy exercise is applied.

## Releases

- Semantic Versioning, MAJOR.MINOR.PATCH ([semver.org](https://semver.org/)), with "breaking" judged from a learner partway through the course.
- **MAJOR:** a learner partway through breaks: lab order, folder or file names change, answer files no longer stack, or tenant setup (scopes, role) changes; or a provider major version changes answer files.
- **MINOR:** additions that break no one: a new extra practice exercise, a new optional lab at the end, a new doc.
- **PATCH:** typos, wrong expected counts, broken links, clearer wording.
- **Release flow for a MAJOR:** merge its stacked PRs in one sitting; tag `vX.0.0-rc.1` as a GitHub pre-release; the owner runs the labs live; fixes ship as `rc.2` and on; tag `vX.0.0` and publish the release after a clean run.
- **Release notes:** what the course is, the lab list, what changed, and which tag to stay on if partway through. Links point at the tag (`blob/vX.Y.Z/...`). No CHANGELOG file.
- Tags and releases are published only when the owner asks.
- **History:** v1.0.0 (2026-12-05) is the 13-lab course. v2.0.0 is the 17-lab course.

## Open questions

None.

TL;DR: one run folder, `test-tenant/`, ships pre-created and grows across seventeen labs on a free Integrator tenant; each lab is a BASICS page with optional extra practice in `practice.tf`; auth uses a private key with every scope granted once; `okta/okta` is constrained to `~> 8.0`; releases follow SemVer.
