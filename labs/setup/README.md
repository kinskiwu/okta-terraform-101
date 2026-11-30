# setup

Goal: `terraform plan` in `test-tenant/` connects to your new free tenant and reports no changes.

## New words

- [Terraform](../../docs/glossary.md#terraform)
- [provider](../../docs/glossary.md#provider)
- [service app](../../docs/glossary.md#service-app)

## You need

- A computer with macOS, Windows or Linux, and a terminal (Terminal on macOS, PowerShell on Windows).
- A GitHub account if you fork. No Okta account yet.

## Steps

1. **Fork this repo on GitHub, install [git](https://git-scm.com/downloads), and clone your fork.** Replace `your-github-user` with your GitHub user name.

   ```
   git clone https://github.com/your-github-user/okta-terraform-101.git
   ```

   Expected result: a new `okta-terraform-101` folder.

   A fork of a public repo is always public ([GitHub docs](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)). Push only what `.gitignore` allows, never run `git add -f`, and keep the key file named `okta.pem`. To keep your work private, download the ZIP instead (Code > Download ZIP) and skip the fork.

2. **Install Terraform** from HashiCorp's [install page](https://developer.hashicorp.com/terraform/install).

   ```
   terraform version
   ```

   Expected result: `Terraform v1.` followed by a version of 1.8.5 or later.

3. **Create your free tenant** at [developer.okta.com/signup](https://developer.okta.com/signup/). Choose the Integrator Free Plan. Use a browser profile that has never signed in to a work Okta account.

   Expected result: an Admin Console at a URL like `https://integrator-1234567-admin.okta.com`.

4. **Create the Terraform service app** by following Okta's [Enable Terraform access](https://developer.okta.com/docs/guides/terraform-enable-org-access/main/) guide, with the scopes and admin role in [tenant setup](../../docs/tenant_setup.md). Generate the key in the Admin Console. The key shows as JWK; click **PEM** to switch.

   Expected result: the app's **Public Keys** list shows one active key with a KID.

5. **Save the private key as `test-tenant/okta.pem`.** Create the file in a text editor and paste the PEM key as is, from the `-----BEGIN` line to the `-----END` line. Okta shows the private key only once.

   No `openssl` conversion is needed: provider 8.0.0 reads both `BEGIN RSA PRIVATE KEY` (PKCS#1) and `BEGIN PRIVATE KEY` (PKCS#8) keys ([provider source](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/sdk/v2_requestExecutor.go)). Okta's guide still says to convert to PKCS#1; that step predates PKCS#8 support.

6. **Open a terminal in `test-tenant/`** and check where you are.

   ```
   cd okta-terraform-101/test-tenant
   pwd
   ls
   ```

   Expected result: `pwd` ends in `okta-terraform-101/test-tenant` (`okta-terraform-101\test-tenant` on Windows), and `ls` lists `okta.pem`, `providers.tf`, `terraform.tfvars.example` and `variables.tf`.

   If you see this instead: `okta.pem.txt`. Your editor added `.txt`; rename the file to `okta.pem`.

7. **Copy the example variables file and fill it in.**

   ```
   cp terraform.tfvars.example terraform.tfvars
   ```

   Expected result: a new `terraform.tfvars`. Open it in a text editor and set `client_id` (from the app's General tab) and `private_key_id` (the KID from step 4).

8. **Check the org name.** `org_name` in `terraform.tfvars` must match your tenant URL without `-admin`: for `https://integrator-1234567-admin.okta.com`, it is `integrator-1234567`, and `base_url` is `okta.com`.

9. **Download the provider.**

   ```
   terraform init
   ```

   Expected result: `Terraform has been successfully initialized!`

10. **Connect to the tenant.**

    ```
    terraform plan
    ```

    Expected result: `No changes. Your infrastructure matches the configuration.`

    If you see this instead: `invalid_client`, `invalid_scope` or a 403. See [errors](../../docs/tenant_setup.md#errors).

## Check

In the Admin Console, open **Applications > Applications** and select your service app. **Okta API Scopes** shows the four scopes in `providers.tf` as granted, and **Admin roles** shows Super Administrator.

## What you learned

- Terraform runs from one folder, `test-tenant/`, and reads every `.tf` file in it.
- The provider signs in as a service app with a private key; no admin password is involved.
- `terraform.tfvars` and `okta.pem` hold your credentials and never leave your machine.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[first_group](../first_group/README.md)
