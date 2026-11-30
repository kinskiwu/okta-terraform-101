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
- In your tenant: four groups, three staged test users, a group rule, an OpenID Connect (OIDC) web app, an app sign-on policy and a global session policy. Terraform creates and changes all of them.
- Practice with everyday Terraform tasks:
  - preview a change, then make it
  - bring an object made in the Admin Console under Terraform
  - change an object's [resource address](docs/glossary.md#resource-address) without recreating it
  - stop managing an object without deleting it
  - undo a console edit

## Time and cost

- **Cost: free.** The [Okta Integrator Free Plan](https://developer.okta.com/signup/) is free. [Terraform](https://developer.hashicorp.com/terraform/install) is free to download and use.
- **Time: 11 labs, at your own pace.** Do them in order. Each lab builds on the one before.

## Before you start

- **Use a test tenant.** We recommend a new [Okta Integrator Free Plan](https://developer.okta.com/signup/) tenant. A [30-day free trial](https://www.okta.com/free-trial/) also works, but it expires. The labs make real changes: they give a service app Super Administrator and add a global session policy. Use your judgment about which tenant fits.
- **New to Git?** Git is a tool that copies a project's files to your computer and tracks changes to them. GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide shows how to install it. You can also skip Git and download the files as a ZIP. The [setup lab](labs/setup/README.md) shows both ways.
- Use a separate browser profile from any work Okta account.
- Your fork is public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)). `terraform.tfvars`, `okta.pem` and state files stay on your machine. `.gitignore` keeps them out of git.

## Get started

1. Start with [setup](labs/setup/README.md).
2. Work through the labs in the order of this table.

Run every Terraform command in `test-tenant/`.

| Lab | What you see when it works |
|---|---|
| [setup](labs/setup/README.md) | `terraform plan` in `test-tenant/` reads your configuration and reports no changes. |
| [first_group](labs/first_group/README.md) | One group, Lab Admins, appears in the Admin Console. |
| [many_groups](labs/many_groups/README.md) | One block creates three team groups. An output prints their IDs. |
| [users](labs/users/README.md) | Three staged test users with a department appear under Directory > People. |
| [group_rules](labs/group_rules/README.md) | A group rule places users into a team group by department. |
| [import](labs/import/README.md) | A group made by hand in the Admin Console comes under Terraform. `plan` then shows no changes. |
| [app](labs/app/README.md) | An OIDC web app exists and is assigned to a team group. A [data source](docs/glossary.md#data-source) reads a group that Terraform does not manage. |
| [app_sign_on_policy](labs/app_sign_on_policy/README.md) | The lab app uses its own app sign-on policy. The policy's page shows its rules in the order you set. |
| [global_session_policy](labs/global_session_policy/README.md) | A global session policy for one team group sits at priority 1, with two rules in order. |
| [move_resources](labs/move_resources/README.md) | Lab Admins moves into the team groups and keeps its ID. The imported group leaves Terraform and stays in Okta. |
| [drift](labs/drift/README.md) | A console edit to a group that Terraform manages shows in `plan`. `apply` puts it back. |

## Before you paste an error anywhere

Remove the org URL, client ID and email addresses from it.

## Stuck?

- **An apply failed partway:** run `terraform plan` again, then apply what it shows.
- **"Already exists":** delete the object in the Admin Console, or bring it under Terraform as in [import](labs/import/README.md).
- **Start over:** run `terraform destroy`, then begin again at [first_group](labs/first_group/README.md).
- **Jump to a lab:** follow these steps.
  1. Copy each earlier lab's files into `test-tenant/`, one lab at a time, in lab order.
  2. When you reach import, create Console Group in the Admin Console and paste its ID into `imports.tf`.
  3. When you reach move_resources, delete `imports.tf`.
  4. Run `terraform apply`.

To match an error message to its fix, see the [error table](docs/tenant_setup.md#errors).

## Keep your tenant

Okta deactivates an Integrator Free Plan org after 90 days with no sign-in ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)). Sign in at least once every 90 days.

## When you're finished

You can keep the tenant and the lab objects, or delete the lab objects.

- **To keep an Integrator Free Plan tenant:** sign in at least once every 90 days, as in [Keep your tenant](#keep-your-tenant). A 30-day trial tenant expires at the end of the trial.
- **To delete the lab objects:** follow the steps below. This is optional. Do it if you no longer need the objects.

**Delete everything Terraform manages.** In `test-tenant/`:

```
terraform destroy
```

Type `yes` when asked. Expected result: `Destroy complete! Resources: 15 destroyed.`

This deletes:

- the four team groups: Engineering, Sales, Support and Lab Admins
- the three test users
- the group rule
- Lab Web App and its group assignment
- the app sign-on policy and its rules
- the global session policy and its rules

Console Group stays, because Terraform stopped tracking it in move_resources. Delete it by hand under Directory > Groups.

## License

[MIT](LICENSE)
