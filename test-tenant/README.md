# Test Tenant

This folder is your Terraform project. Run every Terraform command from here.

- The labs fill in the `.tf` files already here. The first line of each file says what it holds. For Okta objects, such as `groups.tf`, it also names the Admin Console menu and the labs that fill it.
- You add `okta.pem` and `terraform.tfvars` in [Setup](../labs/01_setup/BASICS.md).
- Import, Move and remove, and Department groups have you create `imports.tf` or `moves.tf` for one apply, then delete it.
