# Security > Identity Providers. Lab that fills it: Identity providers.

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
