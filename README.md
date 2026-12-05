# okta-terraform-101

When I was learning to manage Okta with Terraform, I couldn't find much written for beginners. That gap was my pain point, so I made the labs I wish I'd had.

**I highly recommend typing the code yourself.** A coding agent can write it faster, but typing each block builds the muscle memory you need to write Terraform on your own.

Hands-on labs for Okta administrators who want to manage Okta with [Terraform](docs/glossary.md#terraform), in your own free Okta tenant. Terraform reads text files that describe how Okta should look, then changes Okta to match. Each lab ties a Terraform change to an Admin Console page you already know.

## What you will have at the end

- One Terraform project in `test-tenant/`, laid out like a real project.
- In your tenant: six groups with a custom Managed by Terraform attribute, three staged test users, a group rule, an OpenID Connect (OIDC) web app, a SAML app, an app sign-on policy and a global session policy. Terraform creates and changes all of them.
- Practice with everyday tasks:
  - preview a change, then make it
  - bring an object made in the Admin Console under Terraform
  - change an object's [resource address](docs/glossary.md#resource-address) without recreating it
  - stop managing an object without deleting it
  - undo a console edit

## Before you start

- **Use a test tenant.** I recommend a new [Okta Integrator Free Plan](https://developer.okta.com/signup/) tenant. A [30-day free trial](https://www.okta.com/free-trial/) also works, but it expires. The labs make real changes: they give a service app Super Administrator and add a global session policy.
- **New to Git?** Install it with GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide, or skip Git and download the files as a ZIP. The [setup lab](labs/01_setup/README.md) shows both ways.
- Use a separate browser profile from any work Okta account.
- If you fork this repo, your fork is public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)). `.gitignore` keeps `terraform.tfvars`, `okta.pem` and state files out of git, so they stay on your machine.

## Get started

1. Start with [setup](labs/01_setup/README.md).
2. Work through the labs in the order of the [lab list](labs/README.md).
3. When a lab links to [concepts](docs/concepts.md), read that section.

## How you learn

Each lab page tells you what to write in `test-tenant/`. The finished files are in the lab's `answer/` folder.
- Write it yourself, using the lab page and the linked docs.
- Use Claude Code or Codex as a tutor: open the repo and say "teach me the next lab".
- Short on time: copy the answer and read it.

## Before you paste an error anywhere

Remove the org URL, client ID and email addresses from it.

## Keep your tenant

Okta deactivates an Integrator Free Plan org if no user signs in for 90 days ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)). Sign in at least once every 90 days.

## When you're finished

**Delete what the labs made, if you no longer need it.** In `test-tenant/`, preview what goes:

```
terraform plan -destroy
```

The plan lists every object `destroy` would delete and changes nothing ([destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy)). Then delete them:

```
terraform destroy
```

Type `yes` when asked. Expected result: `Destroy complete! Resources: 20 destroyed.`

This deletes every object the labs created except app_zoom_users, which Terraform stopped tracking in move_resources. Delete it by hand under **Directory > Groups**.

Terraform deactivates the three test users, then deletes them. Okta can't undo a user deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)). Never run `terraform destroy` in a folder that manages real users.

## License

[MIT](LICENSE)
