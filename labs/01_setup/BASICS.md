# Setup

Do every step.

Goal: `terraform plan` in `test-tenant/` reads your configuration and reports no changes.

## New words

- [Terraform](../../docs/glossary.md#terraform)
- [provider](../../docs/glossary.md#provider)
- [variable](../../docs/glossary.md#variable)

## You need

- A computer with macOS, Windows or Linux, and a terminal: Terminal on macOS ([how to open it](https://support.apple.com/guide/terminal/open-or-quit-terminal-apd5265185d-f365-44cb-8b09-71a064a42125/mac)), PowerShell on Windows ([how to open it](https://learn.microsoft.com/en-us/powershell/scripting/windows-powershell/starting-windows-powershell)).
- A GitHub account if you fork. No Okta tenant yet: step 3 creates one.

## Steps

1. **Fork this repo on GitHub, and clone your fork.**

   1. On GitHub, click **Fork** on this repo's page.

      A fork of a public repo is always public ([GitHub docs](https://docs.github.com/en/pull-requests/reference/forks)). For private work, skip the fork and download the ZIP instead (**Code > Download ZIP**). Move the unzipped `okta-terraform-101-main` folder to your home folder.
   2. Install [git](https://git-scm.com/downloads). Open a terminal (see You need) and run:

      ```
      git --version
      ```

      Expected result: a line that starts with `git version`.
   3. In the same terminal, clone your fork. Replace `your-github-user` with your GitHub user name:

      ```
      git clone https://github.com/your-github-user/okta-terraform-101.git
      ```

   Expected result: a new `okta-terraform-101` folder in your home folder, where a new terminal starts.

   **No lab needs a push. If you push, push only what `.gitignore` allows: never run `git add -f`, and keep the key file named `okta.pem`.**

2. **Install Terraform** from HashiCorp's [install page](https://developer.hashicorp.com/terraform/install).

   ```
   terraform version
   ```

   Expected result: `Terraform v1.8.5` or a later version.

3. **Create an Integrator Free Plan tenant** at [developer.okta.com/signup](https://developer.okta.com/signup/). A [30-day free trial](https://www.okta.com/free-trial/) also works, but it expires. Use a browser profile that has never signed in to a work Okta account.

   Sign up with a business email, such as a work address or an address on your own domain. Some email addresses can't be used to sign up. Each email can create only one Integrator Free Plan org ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).

   Expected result: an Admin Console at a URL like `https://integrator-1234567-admin.okta.com`.

4. **Create the Terraform service app.** Terraform signs in as this [service app](../../docs/glossary.md#service-app). In the Admin Console:

   1. Open **Applications and Resources > Applications**. Click **Create App Integration**, select **API Services**, and click **Next**. Not on an Integrator Free Plan org? The path is **Create App Integration > Classic experience**.
   2. Name it `Terraform` and click **Save**.
   3. On the **General** tab, in **Client Credentials**, click **Edit** and select **Public key / Private key**.
   4. Click **Add key**, then **Generate new key**. In **Private key**, click **PEM**. Okta shows the [private key](../../docs/glossary.md#private-key) only once. Do not click **Done** yet.
   5. **Save the private key before you close the dialog.** In a plain-text editor, paste the whole key, from the `-----BEGIN` line to the `-----END` line. Save it as `okta.pem` in the `test-tenant/` folder of your copy of the repo.

      Keep this dialog open. Do step 5 now: it checks the file and has tips for TextEdit and Notepad. Then come back to sub-step 6.
   6. Click **Done**, **Save**, and then **Save** again.
   7. In a text editor, open `test-tenant/providers.tf` in your copy of the repo. Find the `scopes` list: 23 scopes in all. On the **Okta API Scopes** tab, click **Grant** next to every [scope](../../docs/glossary.md#scope) in that list. Confirm with **Grant Scope** if asked. Each `.manage` scope includes read access.
   8. On the **Admin roles** tab, click **Edit assignments**, then **Add assignment**. Select the role **Super Administrator** and click **Save Changes**.

      Organization Administrator cannot manage the app sign-on policies that [Sign-on policies](../11_sign_on_policies/BASICS.md) creates ([admin role comparison](https://help.okta.com/oie/en-us/content/topics/security/administrators-admin-comparison.htm)). Granting scopes also needs Super Administrator. The account that created the tenant has it.

   Expected result: **Public Keys** shows one active key with a key ID (KID). **Okta API Scopes** shows the 23 scopes as granted. **Admin roles** shows Super Administrator.

   Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide covers the same ground, for reference.

5. **Check that the key file is `okta.pem`, not `okta.pem.txt`.** It must be plain text, in `test-tenant/`.

   - TextEdit on macOS: choose **Format > Make Plain Text** before you save ([TextEdit guide](https://support.apple.com/guide/textedit/txtee6663a0e/mac)).
   - Notepad on Windows: in **Save as**, set **Save as type** to **All files**, and type the name with its quotes, `"okta.pem"`, so Notepad adds no `.txt`.

   Expected result: the file's first line starts with `-----BEGIN` and its last line starts with `-----END`.

   Skip the PKCS#1 conversion in Okta's guide. Provider 8.0.0 reads both `BEGIN RSA PRIVATE KEY` and `BEGIN PRIVATE KEY` keys ([provider docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md)).

   Lost the key? On the app's **General** tab, in **Public Keys**, click **Add key**, then **Generate new key**. Save the new private key as in this step. Set the old public key to Inactive. Put the new key ID (KID) in `private_key_id` in `terraform.tfvars` (step 9).

6. **Open a terminal in `test-tenant/`.** A new terminal starts in your home folder. That folder holds your clone, or the unzipped folder you moved there. Downloaded the ZIP? Use `okta-terraform-101-main` in the `cd` command.

   ```
   cd okta-terraform-101/test-tenant
   pwd
   ```

   Expected result: `pwd` ends in `test-tenant`.

   If you see this instead: `no such file or directory` on macOS, or `Cannot find path` in PowerShell. The folder is not in your home folder. Move it there, then run the `cd` again.

7. **Read `providers.tf`.** Open it in a text editor. Do not change it.

   - `required_version` is the oldest Terraform these labs run on.
   - `required_providers` names the provider Terraform downloads: `okta/okta` from the Terraform Registry.
   - `~> 8.0` allows any 8.x release. It blocks 9.0, whose breaking changes could stop the labs working.
   - The [lock file](../../docs/glossary.md#lock-file) already in `test-tenant/` records the exact version: 8.0.0, the one these labs were tested on.
   - The `provider "okta"` block says how to sign in: your org, its domain, the service app's client ID and key ID, and the key file. `var.` reads a value from a variable. [`path.module`](../../docs/glossary.md#pathmodule) is this folder. The provider finds `okta.pem` there, next to this file.
   - `scopes` must match the scopes granted to the service app in step 4.

   Expected result: `providers.tf` is unchanged.

   See the provider's [configuration docs](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/index.md) for every argument.

8. **Read `variables.tf`.** Open it in a text editor. Do not change it.

   Each `variable` block names a value that `providers.tf` reads. The values go in `terraform.tfvars`, so no `.tf` file holds your tenant's details. `.gitignore` keeps `terraform.tfvars` out of git.

   Expected result: four `variable` blocks: `org_name`, `base_url`, `client_id` and `private_key_id`.

9. **Write `terraform.tfvars`.** Create `terraform.tfvars` in `test-tenant/` as a plain-text file, the same way you saved `okta.pem` in step 5. Type these lines, with your own values:

   ```hcl
   org_name       = "integrator-1234567"
   base_url       = "okta.com"
   client_id      = "paste-client-id-here"
   private_key_id = "paste-key-id-here"
   ```

   Example values for a tenant at `https://integrator-1234567.okta.com`:

   | Variable | Value | Where to find it |
   |---|---|---|
   | `org_name` | `integrator-1234567` | The part of the tenant URL before the first dot. Leave out `-admin`: it is part of the Admin Console URL, not the org name. |
   | `base_url` | `okta.com` | The part of the tenant URL after the org name and its dot. |
   | `client_id` | the app's client ID | Applications and Resources > Applications > your service app > General > Client Credentials. |
   | `private_key_id` | the key's ID (KID) | The **Public Keys** list on the same General tab, next to the key you generated. |

   Expected result: `org_name` reads `integrator-` followed by your tenant's number.

10. **Check your files.**

    ```
    terraform fmt
    ls
    ```

    Expected result: `fmt` prints nothing, or `terraform.tfvars` if it changed that file's layout. `ls` lists `okta.pem` and `terraform.tfvars` next to the 14 `.tf` files and `README.md`. PowerShell also lists `.terraform.lock.hcl`.

11. **Download the provider.**

    ```
    terraform init
    ```

    Expected result: `Terraform has been successfully initialized!`

12. **Read the configuration.**

    ```
    terraform plan
    ```

    Expected result: `No changes. Your infrastructure matches the configuration.`

    If you see this instead: `No configuration files`. You are not in `test-tenant/`. Run the `cd` from step 6 again.

    This `plan` does not sign in to your tenant: with nothing to manage, Terraform skips the provider. Wrong credentials still show no changes here. The first sign-in is the `apply` in [Groups](../02_groups/BASICS.md).

## Check

In the Admin Console, open **Applications and Resources > Applications** and select **Terraform**. **Okta API Scopes** shows every scope in `providers.tf` as granted, and **Admin roles** shows Super Administrator.

## What you learned

- Terraform runs from one folder, `test-tenant/`, and reads every `.tf` file in it.
- `providers.tf` says which provider to download and how it signs in: as a service app with a private key, with no admin password.
- `terraform.tfvars` and `okta.pem` hold your credentials and never leave your machine.

## At work

- At work, grant only the scopes and admin permissions a project needs ([least privilege](../../docs/production.md#custom-least-privilege-roles)).

## If Terraform can't sign in

Find the row that matches your error. Before you share an error, see [If you get stuck](../../README.md#if-you-get-stuck).

| Error contains | Cause | Fix |
|---|---|---|
| `401` or `invalid_client` | Wrong client ID, key ID or private key. | Compare `client_id` and `private_key_id` in `terraform.tfvars` with the app's General tab. Check that `okta.pem` holds the key for that key ID. |
| `invalid private key` | The provider found no key in `okta.pem`: the file is missing, is named `okta.pem.txt`, or is not plain text. | Save the key again as in step 4, check it as in step 5, then check the name with `ls`. |
| `Custom scopes are not allowed for this request` | `providers.tf` requests a scope that does not exist, such as a misspelled one. | Compare the `scopes` list with the one in the repo's `providers.tf`, and fix the spelling. |
| `403` | The app does not have an admin role that can change the object. | Assign the app Super Administrator (step 4). |
| `429` | You reached Okta's [rate limit](https://developer.okta.com/docs/reference/rate-limits/) for that API. Most limits count requests per minute. | Wait one minute, then run the command again. [production.md](../../docs/production.md#rate-limits) covers rate limits for large configurations. |
| `No configuration files` | Terraform ran outside `test-tenant/`. | Open the terminal in `test-tenant/`. Check the folder with `pwd`, then run the command again. |

## Next lab

[Groups](../02_groups/BASICS.md)
