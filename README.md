# okta-terraform-101

Hands-on labs that teach you to manage Okta with Terraform, in your own free Okta tenant.

You build one Terraform project, one lab at a time. Each lab ties a Terraform change to the Admin Console page you already know.

## Who it is for

Okta administrators who use the Admin Console every day. No Terraform, coding or git experience needed. You run the commands each lab gives you, on macOS, Windows or Linux.

## Before you start

- **Create a new free tenant for these labs. Never use a work tenant.**
- Use a separate browser profile from any work Okta account.
- Your fork is public. `terraform.tfvars`, `okta.pem` and state files stay on your machine; `.gitignore` keeps them out of git.

## Get started

Start with [setup](labs/setup/README.md), then work through the labs in order. Terraform runs only in `test-tenant/`.

| Lab | Goal |
|---|---|
| [setup](labs/setup/README.md) | `terraform plan` in `test-tenant/` connects to your new tenant and reports no changes |
| [first_group](labs/first_group/README.md) | One group, Lab Admins, appears in the Admin Console |
| [many_groups](labs/many_groups/README.md) | Three team groups are created from one block, and an output prints their IDs |
| [users](labs/users/README.md) | Three staged test users with a department appear under Directory > People |
| [group_rules](labs/group_rules/README.md) | A group rule places users into a team group by department |
| [import](labs/import/README.md) | A group made by hand in the Admin Console comes under Terraform, and `plan` then shows no changes |
| [app](labs/app/README.md) | An OIDC web app exists and is assigned to a team group; a data source reads a group Terraform does not manage |
| [app_sign_on_policy](labs/app_sign_on_policy/README.md) | The lab app uses its own app sign-on policy with ordered rules, and the policy's page shows them in that order |
| [global_session_policy](labs/global_session_policy/README.md) | A global session policy scoped to one team group sits at priority 1 with two ordered rules |
| [move_resources](labs/move_resources/README.md) | Lab Admins moves into the team groups and keeps its ID; the imported group leaves Terraform and stays in Okta |
| [drift](labs/drift/README.md) | A console edit to a managed group shows in `plan`, and `apply` puts it back |

## Before you paste an error anywhere

Remove the org URL, client ID and email addresses from it.

## Stuck?

- **An apply failed partway:** run `terraform plan` again and apply what it shows.
- **"Already exists":** delete the object in the Admin Console, or bring it under Terraform as in [import](labs/import/README.md).
- **Jump to a lab:** copy every earlier lab's files into `test-tenant/` in lab order, then run `terraform apply`. At import, create Console Group and paste its ID into `imports.tf`. At move_resources, delete `imports.tf`.
- **Start over:** run `terraform destroy`, then begin again at [first_group](labs/first_group/README.md).

Error messages and fixes are in [tenant setup](docs/tenant_setup.md#errors).

## Keep your tenant

An Integrator Free Plan org is deactivated after 90 days with no sign-in ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)). Sign in at least once every 90 days.

## When you're finished

**Delete everything Terraform manages.** In `test-tenant/`:

```
terraform destroy
```

Type `yes` when asked. Expected result: `Destroy complete! Resources: 15 destroyed.`

This deletes the four team groups (Engineering, Sales, Support and Lab Admins), the three test users, the group rule, Lab Web App and its group assignment, the app sign-on policy and its rules, and the global session policy and its rules.

Console Group stays, because Terraform stopped tracking it in move_resources. Delete it by hand under Directory > Groups.

## License

[MIT](LICENSE)
