# Module blocks and practice_users for the optional lab 17, organize by console menu.

module "directory" {
  source = "./directory"
}

# Stays in the root folder, so extra practice answers that name it never change.
resource "okta_group" "practice_users" {
  name                      = "practice_users"
  description               = "Empty group that extra practice objects are scoped to"
  custom_profile_attributes = jsonencode({ managedByTerraform = true })
  depends_on                = [module.directory]
}
