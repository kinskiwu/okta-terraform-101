# A module names the providers it uses. Only the root folder signs in.
terraform {
  required_providers {
    okta = {
      source = "okta/okta"
    }
  }
}
