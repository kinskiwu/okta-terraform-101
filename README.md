# okta-terraform-101

Hands-on labs that teach Okta administrators to manage Okta with Terraform. You work in your own free Okta tenant.

[Terraform](docs/glossary.md#terraform) is a tool that reads text files describing how Okta should look, then changes Okta to match. Each lab ties a Terraform change to the Admin Console page you already know.

## Who it is for

- Okta administrators, IT system administrators and system engineers who use the Okta Admin Console.
- People who are new to Terraform and to infrastructure as code: managing settings through text files instead of console clicks.
- You need no Terraform, coding or git experience. Each lab gives you the exact commands to run.
- The commands are the same on macOS, Windows and Linux.

## What you will have at the end

- One Terraform project in `test-tenant/`, laid out the way real projects are.
- In your tenant: six groups with a custom Managed by Terraform attribute, three staged test users, a group rule, an OpenID Connect (OIDC) web app, a SAML app, an app sign-on policy and a global session policy. Terraform creates and changes all of them.
- Practice with everyday Terraform tasks:
  - preview a change, then make it
  - bring an object made in the Admin Console under Terraform
  - change an object's [resource address](docs/glossary.md#resource-address) without recreating it
  - stop managing an object without deleting it
  - undo a console edit

## Before you start

- **Use a test tenant.** I recommend a new [Okta Integrator Free Plan](https://developer.okta.com/signup/) tenant. A [30-day free trial](https://www.okta.com/free-trial/) also works, but it expires. The labs make real changes: they give a service app Super Administrator and add a global session policy. Use your judgment about which tenant fits.
- **New to Git?** Git is a tool that copies a project's files to your computer and tracks changes to them. GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide shows how to install it. You can also skip Git and download the files as a ZIP. The [setup lab](labs/setup/README.md) shows both ways.
- Use a separate browser profile from any work Okta account.
- If you fork this repo, your fork is public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)). `terraform.tfvars`, `okta.pem` and state files stay on your machine. `.gitignore` keeps them out of git.

## Get started

1. Start with [setup](labs/setup/README.md).
2. Work through the labs in the order of the [lab list](labs/README.md). It also shows what you see when each lab works.
3. When a lab links to [concepts](docs/concepts.md), read that section. It explains how Terraform decides what to change.

Run every Terraform command in `test-tenant/`.

## How you learn

Each lab that adds code gives you a starter file to finish. The finished file is in the lab's `answer/` folder.
- Write it yourself, using the lab page and the linked docs.
- Use Claude Code or Codex as a tutor: open the repo and say "teach me the next lab".
- Short on time: copy the answer and read it.

## Before you paste an error anywhere

Remove the org URL, client ID and email addresses from it.

## Stuck?

- **An apply failed partway:** run `terraform plan` again, then apply what it shows.
- **"Already exists":** delete the object in the Admin Console, or bring it under Terraform as in [import](labs/import/README.md).
- **Start over:** run `terraform destroy`, then begin again at [first_group](labs/first_group/README.md).
- **Jump to a lab:** follow these steps.
  1. Copy each earlier lab's `answer/` files into `test-tenant/`, one lab at a time, in the order of the [lab list](labs/README.md).
  2. When you reach import, create app_zoom_users in the Admin Console and paste its ID into `imports.tf`.
  3. When you reach move_resources, delete `imports.tf`.
  4. Run `terraform apply`.

To match an error message to its fix, see the [error table](docs/tenant_setup.md#errors).

## Keep your tenant

Okta deactivates an Integrator Free Plan org after 90 days with no sign-in ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)). Sign in at least once every 90 days.

## When you're finished

**Delete what the labs made, if you no longer need it.** In `test-tenant/`, first preview what goes:

```
terraform plan -destroy
```

The plan lists every object `destroy` would delete, and changes nothing ([destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy)). Then delete them:

```
terraform destroy
```

Type `yes` when asked. Expected result: `Destroy complete! Resources: 20 destroyed.`

This deletes every object the labs created except app_zoom_users, which Terraform stopped tracking in move_resources. Delete app_zoom_users by hand under **Directory > Groups**.

Terraform deactivates the three test users and then deletes them. Okta can't undo a user deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)). Never run `terraform destroy` in a folder that manages real users.

## License

[MIT](LICENSE)
