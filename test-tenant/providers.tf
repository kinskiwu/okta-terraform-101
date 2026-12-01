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
