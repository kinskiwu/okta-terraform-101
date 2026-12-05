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

6. **Open a terminal in `test-tenant/`.** Run the `cd` from the folder that holds the clone or the unzipped folder. Use `okta-terraform-101-main` in the `cd` command if you downloaded the ZIP.

   ```
   cd okta-terraform-101/test-tenant
   pwd
   ```

   Expected result: `pwd` ends in `test-tenant`.

7. **Write `providers.tf`.** In a text editor, create `providers.tf` in `test-tenant/` and type:

   ```
   terraform {
     required_version = ">= 1.8.5"

     required_providers {
       okta = {
         source  = "okta/okta"
         version = "~> 8.0"
       }
     }
   }

   provider "okta" {
     org_name       = var.org_name
     base_url       = var.base_url
     client_id      = var.client_id
     private_key_id = var.private_key_id
     private_key    = "${path.module}/okta.pem"

     # Must match the scopes granted to the service app.
     scopes = [
       "okta.groups.manage",
       "okta.users.manage",
       "okta.apps.manage",
       "okta.policies.manage",
       "okta.schemas.manage",
     ]
   }
   ```

   - `required_version` is the oldest Terraform these labs run on.
   - `required_providers` names the provider Terraform downloads: `okta/okta` from the Terraform Registry. `~> 8.0` allows any 8.x release and blocks 9.0, whose breaking changes could stop the labs working. The [lock file](../../docs/glossary.md#lock-file) already in `test-tenant/` records the exact version, 8.0.0, the one these labs were tested on.
   - The `provider "okta"` block says how to sign in: your org, its domain, the service app's client ID and key ID, and the key file. `var.` reads a value from a [variable](../../docs/glossary.md#variable). [`path.module`](../../docs/glossary.md#pathmodule) is this folder, so the provider finds `okta.pem` next to this file.
   - `scopes` must match the scopes granted to the service app in step 4.

   See the provider's [configuration docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md) for every argument.

8. **Write `variables.tf`.** Create `variables.tf` in `test-tenant/` and type:

   ```
   variable "org_name" {
     description = "Org name from the tenant URL, without -admin, for example integrator-1234567"
     type        = string
   }

   variable "base_url" {
     description = "Domain from the tenant URL, for example okta.com"
     type        = string
   }

   variable "client_id" {
     description = "Client ID of the Terraform service app"
     type        = string
   }

   variable "private_key_id" {
     description = "Key ID (kid) of the service app's public key"
     type        = string
   }
   ```

   Each `variable` block names a value that `providers.tf` reads. The values themselves go in `terraform.tfvars`, which `.gitignore` keeps out of git, so no `.tf` file holds your tenant's details.

9. **Write `terraform.tfvars`.** Create `terraform.tfvars` in `test-tenant/` and type, with your own values:

   ```
   org_name       = "integrator-1234567"
   base_url       = "okta.com"
   client_id      = "paste-client-id-here"
   private_key_id = "paste-key-id-here"
   ```

   `org_name` is the part of your tenant URL before the first dot, without `-admin`. For `https://integrator-1234567-admin.okta.com`, it is `integrator-1234567`, and `base_url` is `okta.com`. Set `client_id` from the app's General tab and `private_key_id` to the KID from step 4. The [terraform.tfvars values](../../docs/tenant_setup.md#terraformtfvars-values) table shows where to find each value.

   Expected result: `org_name` matches the first part of your tenant URL. On the Integrator Free Plan, it reads `integrator-` followed by your tenant's number.

10. **Check your files.**

    Short on time or stuck? Copy the two `.tf` files from the answer first, and write `terraform.tfvars` as in step 9:

    ```
    cp ../labs/setup/answer/providers.tf .
    cp ../labs/setup/answer/variables.tf .
    ```

    Then run:

    ```
    terraform fmt
    ls
    ```

    Expected result: `ls` lists `okta.pem`, `providers.tf`, `README.md`, `terraform.tfvars` and `variables.tf`.

11. **Download the provider.**

    ```
    terraform init
    ```

    Expected result: `Terraform has been successfully initialized!` `init` installs the exact version that `.terraform.lock.hcl` records, 8.0.0, and checks its checksums.

12. **Read the configuration.**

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
- `providers.tf` says which provider to download and how it signs in: as a service app with a private key, with no admin password.
- `terraform.tfvars` and `okta.pem` hold your credentials and never leave your machine.

## Next lab

[first_group](../first_group/README.md)
