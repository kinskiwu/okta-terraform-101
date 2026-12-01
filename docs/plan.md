# okta-terraform-101 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the repo described in `docs/design.md`: a `test-tenant/` run folder, eleven labs that grow it, a README and three `docs/` pages.

**Architecture:** One feature per task. Each task has one GitHub issue, one branch `feat/<feature>`, one PR, a paired review and a rebase merge to `main`. Lab files are cumulative, so labs merge strictly in README order. The three `docs/` pages touch no lab file and run in parallel with the labs.

**Tech Stack:** Terraform `>= 1.8.5` (tested 1.17.2), `okta/okta` provider `~> 8.0` (lock file holds 8.0.0), Markdown, git, `gh`.

**Spec:** `docs/design.md`. Read it whole before any task. It decides; this plan only pins the names and values it leaves open.

## Global Constraints

- Provider constraint `version = "~> 8.0"`, with 8.0.0 recorded in the committed lock file; `required_version = ">= 1.8.5"`.
- Scopes, in this order: `okta.groups.manage`, `okta.users.manage`, `okta.apps.manage`, `okta.policies.manage`.
- Multi-word file and folder names use underscores. Terraform files are named for the Okta object type, plural.
- Fictional names only. Users log in as `<first>.<last>@example.com`. Example org name: `integrator-1234567`.
- No real company, person, tenant, client ID or key anywhere.
- Each lab file is the complete file as it stands after that lab.
- No lab policy targets Everyone, the learner's admin account, or the Dashboard or Admin Console apps.
- House style: terse; each step is a bold lead sentence, the exact command, then the expected result; no repetition; no check or cross marks; no authoring narration; no closing summaries.
- Okta's examples contain known errors. Read the "Gotchas and limits" section of each note in `/Users/kinskiwu/Documents/okta/guides/*.md` (read-only) before using an example. The provider schema is the truth: `terraform providers schema -json`.
- Never create a tenant or service app. Never read, request or commit a private key, client ID or `terraform.tfvars`.
- Each lab's Tested line reads `Tested: Not yet run on a live tenant.` until a live run.
- No attribution lines in commits or PR bodies. Never enable auto-merge.

## Review Focus

1. **Cumulative drift.** A later lab ships a file that drops a block an earlier lab added. Validation below rebuilds every lab's cumulative state from the shipped files.
2. **Address stability.** Only `groups.tf` refers to `okta_group.lab_admins`, so move_resources changes no other file.
3. **Move is a no-op in Okta.** After move_resources, `okta_group.team["lab_admins"]` has the same `name` and `description` as `okta_group.lab_admins` had. Both use `description = "Managed by Terraform"`.
4. **Lockout.** Every policy is scoped to a team group of staged users. Reviewer greps for `everyone` in `policies.tf` and expects no match.
5. **Windows.** Every command works unchanged in PowerShell: `cp`, `ls`, `pwd`, `rm`, `terraform`. No `&&`, no `export`, no `~`.

## Shared names

Later tasks rely on these exact names.

| Name | Defined in | Value |
|---|---|---|
| `var.org_name`, `var.base_url`, `var.client_id`, `var.private_key_id` | scaffold `variables.tf` | `string`, no default |
| provider `private_key` | scaffold `providers.tf` | `"${path.module}/okta.pem"` |
| `okta_group.lab_admins` | first_group | name `Lab Admins`, description `Managed by Terraform` |
| `var.team_groups` | many_groups | `map(string)`, default `{ engineering = "Engineering", sales = "Sales", support = "Support" }` |
| `okta_group.team` | many_groups | `for_each = var.team_groups`, name `each.value`, description `Managed by Terraform` |
| `output.team_group_ids` | many_groups | `{ for key, group in okta_group.team : key => group.id }` |
| `okta_user.alex`, `okta_user.sam`, `okta_user.jordan` | users | Alex Rivera / Engineering, Sam Patel / Sales, Jordan Lee / Support; `status = "STAGED"` |
| `okta_group_rule.engineering` | group_rules | name `Engineering by department`, `user.department == \"Engineering\"` into `okta_group.team["engineering"]` |
| `okta_group.console_group` | import | name `Console Group`, no description |
| `okta_app_oauth.lab_web_app` | app | label `Lab Web App`, type `web`, assigned to `okta_group.team["engineering"]` |
| `data.okta_group.everyone`, `output.everyone_group_id` | app | `name = "Everyone"` |
| `okta_app_signon_policy.lab_web_app`, `okta_app_signon_policy_rules.lab_web_app` | app_sign_on_policy | policy `Lab Web App Policy`; rules priority 1 and 2 for engineering and sales |
| `okta_policy_signon.engineering`, `okta_policy_rule_signon.engineering_first`, `okta_policy_rule_signon.engineering_second` | global_session_policy | policy `Engineering Sessions`, priority 1, `groups_included` engineering only |
| `moved`, `removed` | move_resources | `okta_group.lab_admins` to `okta_group.team["lab_admins"]`; `okta_group.console_group` removed with `destroy = false` |

Glossary anchors that lab pages link to as `../../docs/glossary.md#<anchor>`:

| Lab | New words (anchor) |
|---|---|
| setup | `#terraform`, `#provider`, `#service-app` |
| first_group | `#resource`, `#state-file`, `#lock-file` |
| many_groups | `#variable`, `#for_each`, `#output` |
| users | `#argument` |
| group_rules | `#okta-expression-language`, `#escaped-quotes` |
| import | `#import-block`, `#generated-config` |
| app | `#data-source`, `#reference` |
| app_sign_on_policy | `#priority` |
| global_session_policy | `#depends_on` |
| move_resources | `#resource-address`, `#moved-block`, `#removed-block` |
| drift | `#drift` |

Error links go to `../../docs/tenant_setup.md#errors`. Lab pages link to each other as `../<lab>/README.md`.

## Validation (every Terraform task)

Run from the repo root with the branch checked out. `LAB` is the task's lab; `LABS` is the README order up to and including it.

```bash
LABS="first_group many_groups users group_rules import app app_sign_on_policy global_session_policy move_resources"
terraform fmt -check -recursive test-tenant labs
W=$(mktemp -d); cp test-tenant/providers.tf test-tenant/variables.tf test-tenant/.terraform.lock.hcl "$W"/
for L in $LABS; do
  cp labs/$L/*.tf "$W"/ 2>/dev/null
  [ "$L" = move_resources ] && rm -f "$W"/imports.tf
  (cd "$W" && terraform init -input=false -backend=false >/dev/null && terraform validate) || echo "FAIL at $L"
  [ "$L" = "$LAB" ] && break
done
```

Expected: `fmt` prints nothing; every lab up to `LAB` prints `Success! The configuration is valid.` and no `FAIL`. Set `TF_PLUGIN_CACHE_DIR` to a shared folder to avoid repeat downloads.

## Workflow per task

- [ ] Writer opens the issue. Title names the outcome. Body: a bold **Problem:** line, a bold **Outcome:** line, then **Acceptance criteria** as testable checkboxes.
- [ ] Writer works on branch `feat/<feature>` in its own git worktree, runs Validation, commits, pushes and opens the PR.
  - Commit: all lowercase, imperative, lowercase type, subject at most 50 characters, e.g. `feat: add first_group lab`. Body only for a non-obvious why, wrapped at 72. File names and identifiers keep their case.
  - PR title: type and description capitalized, ending in the issue number, e.g. `Feat: Add first_group lab (#4)`.
  - PR body: **What:**, **Why:**, then three ticked boxes, the last ending in `Closes #<issue>`.
- [ ] Reviewer, given only the PR and its issue, checks the diff against `docs/design.md`, this plan and the house style; runs Validation; posts findings with `gh pr review --comment`.
- [ ] Writer fixes each finding on the same branch; reviewer re-checks. At most two fix rounds; then the parent session decides.
- [ ] Reviewer merges after a clean review with `gh pr merge --rebase`. Branch commits land on `main` as written.

---

### Task 1: scaffold

**Pair:** repo. **Files:** create `.gitignore`, `LICENSE`, `README.md`, `test-tenant/providers.tf`, `test-tenant/variables.tf`, `test-tenant/terraform.tfvars.example`, `test-tenant/.terraform.lock.hcl`.

- [ ] **`.gitignore`** holds exactly the design's list: `*.tfvars`, `!*.tfvars.example`, `*.pem`, `*.tfstate`, `*.tfstate.*`, `.terraform/`, `*.tfplan`, `crash.log`.
- [ ] **`LICENSE`** is the MIT text, copyright line `Copyright (c) 2026 okta-terraform-101 contributors`.
- [ ] **`providers.tf`** has the `terraform` block with both version constraints, and the `okta` provider block with the four credential variables, `private_key` from Shared names and the four scopes.
- [ ] **`variables.tf`** declares the four credential variables with one-line descriptions.
- [ ] **`terraform.tfvars.example`** sets `org_name = "integrator-1234567"`, `base_url = "okta.com"`, and placeholder strings `"paste-client-id-here"` and `"paste-key-id-here"`.
- [ ] **Lock file:** in `test-tenant/`, run `terraform init -backend=false` then `terraform providers lock -platform=darwin_arm64 -platform=darwin_amd64 -platform=linux_amd64 -platform=linux_arm64 -platform=windows_amd64`. Commit `.terraform.lock.hcl` only.
- [ ] **`README.md`** has every section from the design's "README sections": what, who, Before you start, Get started (links to `labs/setup/README.md` and to the lab list, `labs/README.md`: all eleven labs, linked, with each goal from the design), Before you paste an error anywhere, Stuck?, Keep your tenant, When you're finished. "When you're finished" lists what `terraform destroy` deletes: Lab Admins (by then a team group), the four team groups, three users, the group rule, the app and its assignment, both policies and their rules; Console Group stays until deleted by hand.
- [ ] **Verify:** `cd test-tenant; terraform fmt -check; terraform validate` prints `Success!`; `git status --ignored` shows `.terraform/` ignored.

### Task 2: setup lab

**Pair:** labs. **Files:** create `labs/setup/README.md`.

- [ ] Steps 1 to 8 exactly as the design's setup list, including the public-fork warning, the ZIP alternative, the PEM view switch and the PKCS#1 or PKCS#8 note.
- [ ] Final step: `terraform init`, then `terraform plan`; expected result `No changes. Your infrastructure matches the configuration.` The page says the first sign-in to the tenant happens at first_group's `apply`.
- [ ] Links Okta's Enable Terraform access guide and `docs/tenant_setup.md` instead of repeating them.
- [ ] Next lab: `../first_group/README.md`.

### Task 3: first_group lab

**Files:** `labs/first_group/README.md`, `labs/first_group/groups.tf`.

- [ ] `groups.tf` holds `okta_group.lab_admins` only.
- [ ] Steps cover `cp`, `terraform fmt`, `terraform validate`, `terraform plan` (expected `1 to add`), `terraform apply`, `terraform state list`, `terraform state show okta_group.lab_admins`, and one line each on why the lock file and the state file exist.
- [ ] The `apply` step's "If you see this instead" line covers `invalid_client`, `invalid_scope` and 403, linked to the error table.
- [ ] Check: Directory > Groups shows Lab Admins.
- [ ] Validation with `LAB=first_group`.

### Task 4: many_groups lab

**Files:** `labs/many_groups/README.md`, `groups.tf`, `variables.tf`, `outputs.tf`.

- [ ] `groups.tf` keeps `okta_group.lab_admins` unchanged and adds `okta_group.team`.
- [ ] `variables.tf` is the scaffold file plus `team_groups`.
- [ ] `outputs.tf` holds `team_group_ids`.
- [ ] Expected `plan`: `3 to add, 0 to change, 0 to destroy`. Validation with `LAB=many_groups`.

### Task 5: users lab

**Files:** `labs/users/README.md`, `users.tf`.

- [ ] Three `okta_user` blocks from Shared names, each with `first_name`, `last_name`, `login`, `email`, `department`, `status = "STAGED"`.
- [ ] Page states staged users get no activation email and stay well inside the 10-active-user limit.
- [ ] Check: Directory > People shows three users with status Staged. Validation with `LAB=users`.

### Task 6: group_rules lab

**Files:** `labs/group_rules/README.md`, `group_rules.tf`.

- [ ] `okta_group_rule.engineering` with `status = "ACTIVE"`, the escaped-quote expression and `group_assignments = [okta_group.team["engineering"].id]`.
- [ ] Check: Directory > Groups > Engineering > People shows Alex Rivera. Validation with `LAB=group_rules`.

### Task 7: import lab

**Files:** `labs/import/README.md`, `imports.tf`, `groups.tf`.

- [ ] Learner creates Console Group in the Admin Console with no description.
- [ ] `imports.tf`: one `import` block, `to = okta_group.console_group`, `id = "paste-group-id-here"`.
- [ ] Steps 1 to 6 exactly as the design's import list. `generated.tf` is never committed.
- [ ] `groups.tf` is the many_groups file plus `okta_group.console_group`.
- [ ] Validation with `LAB=import`.

### Task 8: app lab

**Files:** `labs/app/README.md`, `apps.tf`, `outputs.tf`.

- [ ] `okta_app_oauth.lab_web_app`: `grant_types = ["authorization_code"]`, `response_types = ["code"]`, `redirect_uris = ["http://localhost:8080/authorization-code/callback"]`.
- [ ] `okta_app_group_assignments.lab_web_app` with one nested `group {}` for engineering. Not assigned to Everyone.
- [ ] `data.okta_group.everyone` in `apps.tf`; `outputs.tf` is the many_groups file plus `everyone_group_id`.
- [ ] Check: Applications > Lab Web App > Assignments shows Engineering. Validation with `LAB=app`.

### Task 9: app_sign_on_policy lab

**Files:** `labs/app_sign_on_policy/README.md`, `policies.tf`, `apps.tf`.

- [ ] `policies.tf`: `okta_app_signon_policy.lab_web_app` and `okta_app_signon_policy_rules.lab_web_app` with two `rule {}` blocks, explicit priorities 1 and 2, unique names, engineering then sales in `groups_included`. No catch-all rule declared.
- [ ] `apps.tf` is the app file plus `authentication_policy = okta_app_signon_policy.lab_web_app.id`.
- [ ] Check: Security > Authentication Policies > Lab Web App Policy lists both rules in order above the Catch-all Rule. Validation with `LAB=app_sign_on_policy`.

### Task 10: global_session_policy lab

**Files:** `labs/global_session_policy/README.md`, `policies.tf`.

- [ ] Page opens with the design's three-bullet lockout warning before any step.
- [ ] `policies.tf` is the previous file plus `okta_policy_signon.engineering` (`status = "ACTIVE"`, `priority = 1`) and two `okta_policy_rule_signon` rules, priorities 1 and 2, the second with `depends_on = [okta_policy_rule_signon.engineering_first]`.
- [ ] Last step is the recovery step from the design, with its reason.
- [ ] Check: Security > Global Session Policy shows Engineering Sessions at priority 1, rules in order. Validation with `LAB=global_session_policy`.

### Task 11: move_resources lab

**Files:** `labs/move_resources/README.md`, `moves.tf`, `groups.tf`, `variables.tf`.

- [ ] `groups.tf` holds only `okta_group.team`. `variables.tf` adds `lab_admins = "Lab Admins"` to the `team_groups` default.
- [ ] `moves.tf` holds the `moved` and `removed` blocks from Shared names.
- [ ] A step deletes `imports.tf` with `rm imports.tf`, and says why.
- [ ] Expected `plan`: one move, one removal, `0 to add, 0 to change, 0 to destroy`. Check: Console Group and Lab Admins still exist with unchanged IDs. Validation with `LAB=move_resources`.

### Task 12: drift lab

**Files:** `labs/drift/README.md`.

- [ ] Learner edits the Sales group description in the console; `plan` shows `1 to change`; `apply` restores it.
- [ ] Ends with the rule: a Terraform-managed object is changed only through Terraform. Next lab: back to `../../README.md#when-youre-finished`.

### Task 13: docs/glossary.md

**Pair:** docs.

- [ ] One `###` heading per term so the anchors in Shared names resolve, each with the lab that introduces it. Also: `init`, `plan`, `apply`, `destroy`, `fmt`, `validate`, `terraform.tfvars`, HCL, scope, admin role, OpenTofu (runs the same code), and `api_token` (legacy, not used here).

### Task 14: docs/tenant_setup.md

- [ ] Covers the five additions in the design's Authentication section. The error table sits under `## Errors` with the five rows the design names.

### Task 15: docs/production.md

- [ ] Covers every item in the design's docs/ plan row for `production.md`, including the `test-tenant/` beside `prod-tenant/` layout and least-privilege custom roles.

## Live run (after Task 12)

Not done by agents. Checklist for the user: fresh Integrator Free Plan tenant, setup lab by hand, then each lab in order with `plan` and `apply`; record exact error texts for the `tenant_setup.md` table; confirm `terraform apply` works while the global session policy is active; then set each lab's Tested line.

TL;DR: fifteen features, one PR each, scaffold first, labs one at a time in order, docs in parallel, every lab state validated against `okta/okta` 8.0.0.
