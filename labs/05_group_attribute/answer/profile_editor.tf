# Directory > Profile Editor. Lab that fills it: Group attribute.

resource "okta_group_schema_property" "managed_by_terraform" {
  index       = "managedByTerraform"
  title       = "Managed by Terraform"
  type        = "boolean"
  description = "True when Terraform manages this group"
}
