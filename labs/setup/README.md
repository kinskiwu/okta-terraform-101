# setup

Goal: `terraform plan` in `test-tenant/` reads your configuration and reports no changes.

## New words

- [Terraform](../../docs/glossary.md#terraform)
- [provider](../../docs/glossary.md#provider)
- [service app](../../docs/glossary.md#service-app)

## You need

- A computer with macOS, Windows or Linux, and a terminal (Terminal on macOS, PowerShell on Windows). On macOS, search for Terminal in Spotlight, or open it from Applications > Utilities ([Apple guide](https://support.apple.com/guide/terminal/open-or-quit-terminal-apd5265185d-f365-44cb-8b09-71a064a42125/mac)). On Windows, open the Start menu and type PowerShell ([Microsoft guide](https://learn.microsoft.com/en-us/powershell/scripting/getting-started/starting-windows-powershell)).
- A GitHub account if you fork. No Okta tenant yet: step 3 creates one.

## Steps

1. **Fork this repo on GitHub.** Then install [git](https://git-scm.com/downloads) and clone your fork. Replace `your-github-user` with your GitHub user name.

   A fork of a public repo is always public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)). To keep your work private, download the ZIP instead (Code > Download ZIP) and skip the fork.

   New to Git? GitHub's [Set up Git](https://docs.github.com/en/get-started/git-basics/set-up-git) guide shows how to install it.

   ```
   git clone https://github.com/your-github-user/okta-terraform-101.git
   ```

   Expected result: a new `okta-terraform-101` folder.

   No lab needs a push. If you fork and push, push only what `.gitignore` allows. Never run `git add -f`, and keep the key file named `okta.pem`.

2. **Install Terraform** from HashiCorp's [install page](https://developer.hashicorp.com/terraform/install).

   ```
   terraform version
   ```

   Expected result: `Terraform v1.` followed by a version of 1.8.5 or later.

3. **Create your free tenant** at [developer.okta.com/signup](https://developer.okta.com/signup/). I recommend a new Integrator Free Plan tenant. A [30-day free trial](https://www.okta.com/free-trial/) also works, but it expires.

   Sign up with a business email, such as a work address or an address on your own domain. Okta rejects personal email domains such as Gmail, and each email can create only one Integrator Free Plan org ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).

   Use a browser profile that has never signed in to a work Okta account.

   Expected result: an Admin Console at a URL like `https://integrator-1234567-admin.okta.com`.

4. **Create the Terraform service app** by following Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide, with the scopes and admin role in [tenant setup](../../docs/tenant_setup.md). Generate the key in the Admin Console. Okta shows the private key only once, so keep the dialog open until step 5 is done.

   The key shows as a JSON Web Key (JWK). Click **PEM** (Privacy-Enhanced Mail) to switch.

   Expected result: the app's **Public Keys** list shows one active key with a key ID (KID).

5. **Save the private key in `test-tenant/` as `okta.pem`, not `okta.pem.txt`.** Create the file in a text editor. Paste the whole PEM key, from the `-----BEGIN` line to the `-----END` line.

   Expected result: the file's first line starts with `-----BEGIN` and its last line starts with `-----END`.

   No key conversion is needed: provider 8.0.0 reads both PKCS#1 (`BEGIN RSA PRIVATE KEY`) and PKCS#8 (`BEGIN PRIVATE KEY`) keys ([provider source](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/sdk/v2_requestExecutor.go)).

6. **Open a terminal in `test-tenant/` and copy the example variables file.** Run the `cd` from the folder that holds the clone or the unzipped folder. Use `okta-terraform-101-main` in the `cd` command if you downloaded the ZIP.

   ```
   cd okta-terraform-101/test-tenant
   cp terraform.tfvars.example terraform.tfvars
   ```

   Expected result: a new `terraform.tfvars`. Open it in a text editor and set `client_id` (from the app's General tab) and `private_key_id` (the KID from step 4). The [terraform.tfvars values](../../docs/tenant_setup.md#terraformtfvars-values) table shows where to find each value.

7. **Check where you are.**

   ```
   pwd
   ls
   ```

   Expected result: `pwd` ends in `test-tenant`, and `ls` lists `okta.pem`, `providers.tf`, `terraform.tfvars`, `terraform.tfvars.example` and `variables.tf`.

8. **Check the org name.** `org_name` in `terraform.tfvars` is the part of your tenant URL before the first dot, without `-admin`. For `https://integrator-1234567-admin.okta.com`, it is `integrator-1234567`, and `base_url` is `okta.com`.

   Expected result: `org_name` matches the first part of your tenant URL. On the Integrator Free Plan, it reads `integrator-` followed by your tenant's number.

9. **Download the provider.**

   ```
   terraform init
   ```

   Expected result: `Terraform has been successfully initialized!`

10. **Read the configuration.**

    ```
    terraform plan
    ```

    Expected result: `No changes. Your infrastructure matches the configuration.`

    If you see this instead: `No configuration files`. You are not in `test-tenant/`. See [errors](../../docs/tenant_setup.md#errors).

    This `plan` does not sign in to your tenant yet: with nothing to manage, Terraform skips the provider. The first sign-in happens at the `apply` in [first_group](../first_group/README.md).

## Check

In the Admin Console, open **Applications > Applications** and select your service app. **Okta API Scopes** shows the five scopes in `providers.tf` as granted, and **Admin roles** shows Super Administrator.

## What you learned

- Terraform runs from one folder, `test-tenant/`, and reads every `.tf` file in it.
- The provider signs in as a service app with a private key. It uses no admin password.
- `terraform.tfvars` and `okta.pem` hold your credentials and never leave your machine.

## Next lab

[first_group](../first_group/README.md)
