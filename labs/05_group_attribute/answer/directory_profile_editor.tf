# Directory > Profile Editor. Filled in lab 05.

resource "okta_group_schema_property" "managed_by_terraform" {
  index       = "managedByTerraform"
  title       = "Managed by Terraform"
  type        = "boolean"
  description = "True when Terraform manages this group"
}
