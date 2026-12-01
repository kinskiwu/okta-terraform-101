# first_group

Goal: one group, Lab Admins, appears in the Admin Console.

## New words

- [resource](../../docs/glossary.md#resource)
- [state file](../../docs/glossary.md#state-file)
- [lock file](../../docs/glossary.md#lock-file)

## You need

- [setup](../setup/README.md) done.
- `test-tenant/` holds `providers.tf`, `variables.tf`, `terraform.tfvars`, `okta.pem` and `.terraform.lock.hcl`.

## What changes

`groups.tf` is new:

```hcl
resource "okta_group" "lab_admins" {
  name        = "Lab Admins"
  description = "Managed by Terraform"
}
```

`okta_group` is the resource type. `lab_admins` is the name Terraform uses for it. `name` is the name Okta shows.

## Steps

1. **Copy the file in.** In `test-tenant/`:

   ```
   cp ../labs/first_group/groups.tf .
   ls
   ```

   Expected result: `ls` lists `groups.tf`.

   `terraform init` already ran in setup. Run it again only when `providers.tf` or the lock file changes. It reads both files and downloads the [provider](../../docs/glossary.md#provider) ([init](../../docs/glossary.md#init)).

2. **Format the files.**

   ```
   terraform fmt
   ```

   Expected result: no output. `fmt` prints the name of any file it reformats.

3. **Check the configuration.**

   ```
   terraform validate
   ```

   Expected result: `Success! The configuration is valid.`

4. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.` with `okta_group.lab_admins will be created`.

5. **Create the group.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

   This is the first time Terraform signs in to your tenant.

   If you see this instead: `invalid_client`, `invalid_scope` or a 403. The credentials, scopes or admin role do not match. See [errors](../../docs/tenant_setup.md#errors).

6. **List what Terraform manages.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.lab_admins`.

7. **Show what Terraform knows about the group.**

   ```
   terraform state show okta_group.lab_admins
   ```

   Expected result: the group's `id`, `name` and `description`. The `id` matches the one in the group's Admin Console URL.

`apply` wrote `terraform.tfstate`, the state file: Terraform's record of which Okta object each resource is. Without it, Terraform would try to create the group again. `.terraform.lock.hcl` records the exact provider version, 8.0.0, so your run uses the same provider as everyone else's.

## Check

In the Admin Console, open **Directory > Groups**. Lab Admins is listed with the description Managed by Terraform.

## What you learned

- A resource block describes one Okta object.
- `plan` previews the change. `apply` makes it.
- The state file maps each resource to its Okta object.
- `fmt` and `validate` catch layout and syntax mistakes before Okta sees anything.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[many_groups](../many_groups/README.md)
