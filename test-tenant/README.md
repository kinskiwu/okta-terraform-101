# test-tenant

Your Terraform project. Run every Terraform command from this folder. The labs fill the `.tf` files already here. The first line of each file says what it holds. For a file of Okta objects, such as `groups.tf` or `policies.tf`, it names the Admin Console menu and the labs that fill it. You add `okta.pem` and `terraform.tfvars` in [Setup](../labs/01_setup/BASICS.md). Import, Move and remove, Department groups and Organize by console menu also have you create `imports.tf` or `moves.tf` for one apply and then delete it, and Organize by console menu adds a `directory/` folder.
