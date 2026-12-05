# Okta Terraform 101

When I started managing Okta with Terraform, I couldn't find much written for beginners. So I made the labs I wish I'd had.

They're for Okta admins who know their way around the Admin Console and want to start managing Okta with [Terraform](docs/glossary.md#terraform). Terraform reads text files that describe how Okta should look, then changes Okta to match. Each lab takes a change you'd normally make in the Admin Console and shows you the Terraform behind it. You do all of it in your own free Okta tenant.

## What you'll build

By the last lab you'll have one Terraform project in `test-tenant/`, laid out the way a real one is. Terraform creates and manages a small tenant for you: six groups, each with a custom Managed by Terraform attribute (four department groups, practice_users and app_salesforce_users), three staged test users, a group rule, an OpenID Connect (OIDC) web app with its sign-on policy, a network zone, an authorization server, a SAML identity provider, and a brand with its theme.

Along the way you'll practice the everyday work of running Okta with Terraform:

- preview a change before you make it
- bring an object made in the Admin Console under Terraform
- change an object's [resource address](docs/glossary.md#resource-address) without recreating it
- stop managing an object without deleting it
- undo an edit someone made in the console
- tear down practice objects safely

## Before you start

Please use a test tenant. The labs make real changes: they give a service app Super Administrator and 23 API scopes, and you don't want either in an org people depend on. I recommend a new [Okta Integrator Free Plan](https://developer.okta.com/signup/) tenant. A [30-day free trial](https://www.okta.com/free-trial/) works too, but it expires.

Use a separate browser profile from any work Okta account, so you never sign in to the wrong org by mistake.

New to Git? Install it with GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide, or skip Git and download the files as a ZIP. [Setup](labs/01_setup/BASICS.md) walks through both.

If you fork this repo (copy it to your own GitHub account, as Setup does), your fork is public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)). `.gitignore` keeps `terraform.tfvars`, `okta.pem` and state files out of git, so they stay on your machine.

## How to work through the labs

Start with [Setup](labs/01_setup/BASICS.md), then follow the order in the [lab list](labs/README.md), which also says what each lab folder holds. Each lab page tells you what to write in `test-tenant/`. When a lab links to a section of [concepts](docs/concepts.md), read that section before you go on.

How you work through a lab is up to you:

- Write the code yourself from the lab page and the docs it links.
- Use Claude Code or Codex as a tutor. Open the repo folder in Claude Code or Codex and say "teach me the next lab".
- If you're short on time, copy the answer and read through it.

**I highly recommend typing the code yourself.** A coding agent can write it faster, but typing each block builds the muscle memory you need to write Terraform on your own.

## If you get stuck

Start with the links on the lab page and the [glossary](docs/glossary.md). If Terraform can't sign in to Okta, check the table in [If Terraform can't sign in](labs/01_setup/BASICS.md#if-terraform-cant-sign-in). If a lab is wrong or unclear, [open an issue](https://github.com/kinskiwu/okta-terraform-101/issues) and tell me which step.

Before you paste an error into an issue or anywhere else, take out your org URL, client ID and any email addresses. They point straight at your tenant.

## Keep your tenant

Okta deactivates an Integrator Free Plan org if nobody signs in for 90 days ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)). Sign in at least once every 90 days so you don't lose your work.

## When you're done

If you don't need what the labs made anymore, you can delete all of it. Keep `terraform.tfvars` as it is: `destroy` still needs every value in it.

If an exercise is still in `practice.tf`, tear it down first, as its page says, so that `destroy` deletes only what the labs made. Most exercises tear down when you delete every line below the first line of `practice.tf`, run `terraform plan`, check the destroy count, and run `terraform apply`. The profile_enrollment exercise in Sign-on policies extra practice uses a [removed block](docs/glossary.md#removed-block) instead. Afterwards, `practice.tf` holds only its first line.

Open `security_api.tf` (or `security/api.tf` if you did the [Organize by console menu extra practice](labs/17_organize_by_console_menu/EXTRA_PRACTICE.md)) and delete the [lifecycle block](docs/glossary.md#lifecycle-block) that holds `prevent_destroy`; otherwise `destroy` stops with `Instance cannot be destroyed`.

Then, in `test-tenant/`, see what would go:

```
terraform plan -destroy
```

The plan lists every object `destroy` would delete and doesn't change anything ([destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy)). When the list looks right, delete them:

```
terraform destroy
```

Type `yes` when it asks. You should see `Destroy complete! Resources: 27 destroyed.`

That removes everything the labs created except the app_zoom_users group. Terraform stopped tracking it in [Move and remove](labs/07_move_and_remove/BASICS.md), so delete it yourself under **Directory > Groups**. Do the same for app_slack_users and app_github_users if you made them for the Department groups extra practice and they are still there.

Terraform deactivates the three test users, then deletes them. Okta can't undo a user deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)), so never run `terraform destroy` in a folder that manages real users.

## License

[MIT](LICENSE)
