# How Terraform signs in to Okta. You read it in Setup; Identity providers adds the tls provider.

terraform {
  required_version = ">= 1.8.5"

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
    "okta.trustedOrigins.manage",
    "okta.networkZones.manage",
    "okta.behaviors.manage",
    "okta.authorizationServers.manage",
    "okta.linkedObjects.manage",
    "okta.userTypes.manage",
    "okta.inlineHooks.manage",
    "okta.brands.manage",
    "okta.roles.manage",
    "okta.appGrants.manage",
    "okta.authenticators.read",
    "okta.uischemas.manage",
    "okta.eventHooks.manage",
    "okta.idps.manage",
    "okta.profileMappings.manage",
    "okta.deviceAssurance.manage",
    "okta.principalRateLimits.manage",
    "okta.pushProviders.manage",
  ]
}
