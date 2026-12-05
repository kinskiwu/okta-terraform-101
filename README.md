# Okta Terraform 101

When I started managing Okta with Terraform, I couldn't find much written for beginners. So I made the labs I wish I'd had.

They're for Okta admins who know their way around the Admin Console and want to start managing Okta with [Terraform](docs/glossary.md#terraform). Terraform reads text files that describe how Okta should look, then changes Okta to match. Each lab takes a change you'd normally make in the Admin Console and shows you the Terraform behind it. You do all of it in your own free Okta tenant.

## What you'll build

By the last lab you'll have one Terraform project in `test-tenant/`, laid out the way a real one is. Terraform creates and manages a small tenant for you: six groups with a custom Managed by Terraform attribute, three staged test users, a group rule, an OpenID Connect (OIDC) web app, a SAML app, an app sign-on policy and a global session policy.

Along the way you'll practice the everyday work of running Okta with Terraform:

- preview a change before you make it
- bring an object made in the Admin Console under Terraform
- change an object's [resource address](docs/glossary.md#resource-address) without recreating it
- stop managing an object without deleting it
- undo an edit someone made in the console

## Before you start

Please use a test tenant. The labs make real changes: they give a service app Super Administrator and add a global session policy, and you don't want either in an org people depend on. I recommend a new [Okta Integrator Free Plan](https://developer.okta.com/signup/) tenant. A [30-day free trial](https://www.okta.com/free-trial/) works too, but it expires.

Use a separate browser profile from any work Okta account, so you never sign in to the wrong org by mistake.

New to Git? Install it with GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide, or skip Git and download the files as a ZIP. [Setup](labs/01_setup/README.md) walks through both.

If you fork this repo, your fork is public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)). `.gitignore` keeps `terraform.tfvars`, `okta.pem` and state files out of git, so they stay on your machine.

## How to work through the labs

Start with [Setup](labs/01_setup/README.md), then follow the order in the [lab list](labs/README.md). Each lab page tells you what to write in `test-tenant/`. When a lab links to a section of [concepts](docs/concepts.md), read that section before you go on.

Every lab keeps its finished files in an `answer/` folder. How you use them is up to you:

- Write the code yourself from the lab page and the docs it links.
- Use Claude Code or Codex as a tutor. Open the repo and say "teach me the next lab".
- If you're short on time, copy the answer and read through it.

**I highly recommend typing the code yourself.** A coding agent can write it faster, but typing each block builds the muscle memory you need to write Terraform on your own.

## If you get stuck

Start with the links on the lab page and the [glossary](docs/glossary.md). If Terraform can't sign in to Okta, check the error table in [Tenant setup](docs/tenant_setup.md#errors). If a lab is wrong or unclear, [open an issue](https://github.com/kinskiwu/okta-terraform-101/issues) and tell me which step.

Before you paste an error into an issue or anywhere else, take out your org URL, client ID and any email addresses. They point straight at your tenant.

## Keep your tenant

Okta deactivates an Integrator Free Plan org if nobody signs in for 90 days ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)). Sign in at least once every 90 days so you don't lose your work.

## When you're done

If you don't need what the labs made anymore, you can delete all of it. First, in `test-tenant/`, see what would go:

```
terraform plan -destroy
```

The plan lists every object `destroy` would delete and doesn't change anything ([destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy)). When the list looks right, delete them:

```
terraform destroy
```

Type `yes` when it asks. You should see `Destroy complete! Resources: 20 destroyed.`

That removes everything the labs created except the app_zoom_users group. Terraform stopped tracking it in [Move and remove resources](labs/10_move_resources/README.md), so delete it yourself under **Directory > Groups**.

Terraform deactivates the three test users, then deletes them. Okta can't undo a user deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)), so never run `terraform destroy` in a folder that manages real users.

## License

[MIT](LICENSE)
