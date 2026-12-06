# Identity providers

Start here. This page is the lab: do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: a SAML identity provider, Partner SAML IdP, signed by a test certificate that Terraform makes, exists in the Admin Console, and no routing rule sends anyone to it.

## New words

- [provider](../../docs/glossary.md#provider)
- [init](../../docs/glossary.md#init)
- [lock file](../../docs/glossary.md#lock-file)

## You need

- [Authorization server](../13_authorization_server/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

A SAML IdP in Okta needs the partner's signing certificate. This lab has no partner, so Terraform makes a throwaway key and certificate with a second provider, `hashicorp/tls`. A provider is a plugin for one product's API. `tls` makes keys and certificates on your machine and calls no service.

`providers.tf`: in `required_providers`, after the `okta` entry, add the `tls` entry. The block then reads:

```hcl
  required_providers {
    okta = {
      source  = "okta/okta"
      version = "~> 8.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
```

`identity_providers.tf`: below the first line, add:

```hcl
# Throwaway key and certificate for the placeholder SAML IdP. They sign nothing.
resource "tls_private_key" "partner_saml_idp" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

# Ten years, so the certificate does not expire and get replaced while you work through the course.
resource "tls_self_signed_cert" "partner_saml_idp" {
  private_key_pem       = tls_private_key.partner_saml_idp.private_key_pem
  validity_period_hours = 87600
  allowed_uses          = ["digital_signature"]

  subject {
    common_name = "partner-idp.example.com"
  }
}

resource "okta_idp_saml_key" "partner_saml_idp" {
  # x5c takes the base64 DER body, so the PEM header, footer and line breaks are removed.
  x5c = [replace(replace(replace(tls_self_signed_cert.partner_saml_idp.cert_pem, "-----BEGIN CERTIFICATE-----", ""), "-----END CERTIFICATE-----", ""), "\n", "")]
}

# No routing rule points at this IdP, so no user is ever sent to it. The URLs are placeholders.
resource "okta_idp_saml" "partner_saml_idp" {
  name              = "Partner SAML IdP"
  issuer            = "https://partner-idp.example.com"
  sso_url           = "https://partner-idp.example.com/sso"
  sso_destination   = "https://partner-idp.example.com/sso" # Okta copies sso_url here; unset, it shows as drift.
  kid               = okta_idp_saml_key.partner_saml_idp.id
  username_template = "idpuser.email"
}
```

- The `x5c` line: copy it as it is. It strips the certificate's header, footer and line breaks, which Okta's `x5c` field rejects.
- The tls private key lands in the state file in plain text. Here it signs nothing. At work, keep state in a protected backend ([state and secrets](../../docs/production.md#state-and-secrets)).
- An IdP signing key can't be updated in place, and can't be removed while an IdP uses it. When `x5c` changes, the provider creates a new key and moves every IdP that uses the old one to it, including IdPs Terraform does not manage ([`okta_idp_saml_key`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/idp_saml_key.md)).

| Resource | Required arguments |
|---|---|
| [`okta_idp_saml`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/idp_saml.md) | `issuer`, `kid`, `name`, `sso_url` |
| [`okta_idp_saml_key`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/idp_saml_key.md) | `x5c` |

In the Admin Console, the IdP's `name` shows as **Name**, `issuer` as **IdP Issuer URI**, `sso_url` as **IdP Single Sign-On URL**, `kid` as **IdP Signature Certificate** and `username_template` as **IdP username**.

The tls resources are on HashiCorp's pages: [`tls_private_key`](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) and [`tls_self_signed_cert`](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/self_signed_cert).

## Steps

1. **Write the code.** In a text editor, add the `tls` entry to `test-tenant/providers.tf` and the four blocks to `identity_providers.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/14_identity_providers/answer/providers.tf .
   cp ../labs/14_identity_providers/answer/identity_providers.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Error: Inconsistent dependency lock file`, saying `hashicorp/tls` is `required by this configuration but no version is selected`, and suggesting `terraform init -upgrade`. Terraform has not downloaded the new provider yet. Nothing changes. Run plain `terraform init` in step 3 instead: `-upgrade` can move okta to a newer 8.x than the 8.0.0 these labs were tested on.

3. **Download the new provider.**

   ```
   terraform init
   ```

   Expected result: a line that it installed `hashicorp/tls`, then `Terraform has been successfully initialized!`

   Open `.terraform.lock.hcl` in a text editor. It is a hidden file in `test-tenant/`, because its name starts with a dot; open it from your editor's file list. It now has a `provider "registry.terraform.io/hashicorp/tls"` block next to okta's.

4. **Preview the change again.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 4 to add, 0 to change, 0 to destroy.`

5. **Create the IdP.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 4 added, 0 changed, 0 destroyed.`

## Check

In the Admin Console, **Security > Identity Providers** lists Partner SAML IdP with the type Saml2. No rule under **Security > Identity Providers > Routing rules** names it.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- One configuration can use several providers.
- `init` downloads a new provider and records it in the lock file.
- Terraform can make a key and certificate for an Okta object.

## At work

- At work, keys usually come from a secrets manager, not from Terraform ([state and secrets](../../docs/production.md#state-and-secrets)).
- An IdP takes effect only through a routing rule; test one on a test group first.

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has an OIDC IdP with a profile mapping, a Google IdP and a push provider. Skip it if you like; the next lab does not need it.

## Next lab

[Branding](../15_branding/BASICS.md)
