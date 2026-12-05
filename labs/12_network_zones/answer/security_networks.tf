# Security > Networks. Filled in lab 12.

# No policy uses this zone. Its range comes from office_cidr in terraform.tfvars.
resource "okta_network_zone" "office_zone" {
  name     = "office_zone"
  type     = "IP"
  usage    = "POLICY"
  gateways = [var.office_cidr]
}
