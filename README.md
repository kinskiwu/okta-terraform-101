# Okta Terraform 101

When I was learning how to manage Okta with Terraform, I couldn't find much written for beginners. So I made the labs I wish I'd had.

They're for Okta admins who know their way around the Admin Console. Each lab takes a change you'd normally click through in the console and makes it with [Terraform](docs/glossary.md#terraform) instead, in your own free Okta tenant.

I made a video to walk you through the repo and one lab.

https://github.com/user-attachments/assets/1f12657b-74be-4b37-b361-2a154d83987c

## Start here

Do the labs in order: each one builds on the one before.

<a href="labs/README.md">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/learning-path-dark.svg">
  <img alt="Learning path: 16 labs in six stages. Basics, Users and groups, Existing objects, Apps and access, Org-wide objects, Refactor. Opens the lab list." src="docs/images/learning-path-light.svg">
</picture>
</a>

**Your first step: open [Setup](labs/01_setup/BASICS.md).** It walks you through installing everything and creating your tenant.

You need:

- to type commands in a terminal; Setup shows how to open one
- a business email for the free Okta tenant, because Okta doesn't accept personal addresses such as Gmail

## Use a test tenant

The labs give a service app Super Administrator and 23 API scopes. Don't run them in an org people depend on.

- Use a new [Integrator Free Plan](https://developer.okta.com/signup/) tenant. Setup shows you how.
- Use a browser profile that has never signed in to a work Okta account, so you never change the wrong org.

## How to use the labs

Each lab page tells you what to write in `test-tenant/`. Labs that change files keep the finished files in an `answer/` folder. Pick how you work:

- **Write the code yourself (recommended).** Typing each block builds the muscle memory you need to write Terraform on your own.
- **Ask a coding agent to tutor you.** Open the repo folder in Claude Code or Codex and say "teach me the next lab".
- **Copy the answer and read it** if you're short on time.

<details>
<summary>Watch: working on a lab in the Claude desktop app</summary>

https://github.com/user-attachments/assets/0403b050-9a21-4a52-96ed-d3a223bdc4ad

</details>

When a lab links to a section of [concepts](docs/concepts.md), read that section before you go on. The [lab list](labs/README.md) gives the order and what each lab folder holds.

## What you'll learn

By the last lab, `test-tenant/` holds one Terraform project laid out the way a real one is. Along the way you'll:

- preview a change before you make it
- bring an object made in the Admin Console under Terraform
- change an object's [resource address](docs/glossary.md#resource-address) without recreating it
- stop managing an object without deleting it
- undo an edit someone made in the console
- tear down practice objects safely

## If you get stuck

- Check the links on the lab page and the [glossary](docs/glossary.md).
- If Terraform can't sign in to Okta, use the table in [If Terraform can't sign in](labs/01_setup/BASICS.md#if-terraform-cant-sign-in).
- If a lab is wrong or unclear, open an issue on this repo's **Issues** tab and tell me which step.
- Before you paste an error anywhere, take out your org URL, client ID and any email addresses. They point straight at your tenant.

## Keep your tenant

Sign in at least once every 90 days. Okta deactivates an Integrator Free Plan org after 90 days without a sign-in ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).

## When you're done

To delete everything the labs made, work in `test-tenant/`. Keep `terraform.tfvars` as it is, apart from the `linkedin_shared_password` line, which the linkedin exercise's teardown removes: `destroy` still needs every other value in it.

Terraform deactivates the three test users, then deletes them. Okta can't undo a user deletion ([Okta docs](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-deactivate-user-account.htm)), so never run `terraform destroy` in a folder that manages real users.

<details>
<summary>Show the teardown steps</summary>

1. Tear down any exercise still in `practice.tf`, as its page says, so that `destroy` deletes only what the labs made. Most exercises tear down when you delete every line below the first line of `practice.tf`, run `terraform plan`, check the destroy count, and run `terraform apply`. The profile_enrollment exercise in Sign-on policies extra practice uses a [removed block](docs/glossary.md#removed-block) instead. Afterwards, `practice.tf` holds only its first line.

2. Open `api.tf` and delete the [lifecycle block](docs/glossary.md#lifecycle-block) that holds `prevent_destroy`. Save the file. Otherwise `destroy` stops with `Instance cannot be destroyed`.

3. Preview what would be deleted. This changes nothing ([destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy)).

   ```
   terraform plan -destroy
   ```

4. When the list looks right, delete it. Type `yes` when asked.

   ```
   terraform destroy
   ```

   You should see `Destroy complete! Resources: 27 destroyed.`

5. Delete the app_zoom_users group yourself under **Directory > Groups**. Terraform stopped tracking it in [Move and remove](labs/07_move_and_remove/BASICS.md). The bulk_import exercise's teardown already deleted app_slack_users and app_github_users.

</details>

## Disclaimer

For learning in a free test tenant only, not for production. Not affiliated with or endorsed by Okta, HashiCorp or Anthropic. Provided as is, with no warranty.

## License

[MIT](LICENSE)
