# first_group

Goal: one group, okta_admins, appears in the Admin Console.

## New words

- [resource](../../docs/glossary.md#resource)
- [state file](../../docs/glossary.md#state-file)
- [lock file](../../docs/glossary.md#lock-file)

## You need

- [setup](../setup/README.md) done.
- `test-tenant/` holds `providers.tf`, `variables.tf`, `terraform.tfvars`, `okta.pem` and `.terraform.lock.hcl`.

## What to build

Create `groups.tf` in `test-tenant/` and add the okta_admins group:

```
resource "okta_group" "okta_admins" {
  name        = "okta_admins"
  description = "People who administer this Okta org"
}
```

`okta_group` is the resource type. `okta_admins` is the name Terraform uses for it. `name` is the name Okta shows. `description` says what the group is for.

In these labs a group's Terraform name and its Okta name are the same, written in lowercase with underscores, such as `okta_admins`. That is this course's convention, not an Okta rule. Okta publishes no naming standard. Its [support article on group names](https://support.okta.com/help/s/article/what-s-in-a-name-how-to-use-group-friendly-names-and-descriptions?language=en_US) advises picking one convention and holding to it.

| Argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name |
| `description` | no | Description |
| `custom_profile_attributes` | no | Custom attributes on the group's profile, written as JSON |

See [`okta_group`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group.md) for every argument.

## Steps

1. **Write the code.** In a text editor, create `groups.tf` in `test-tenant/` and type the block from What to build. Then, in `test-tenant/`:

   ```
   ls
   ```

   Expected result: `ls` lists `groups.tf`.

   Short on time or stuck? Copy the answer instead: `cp ../labs/first_group/answer/groups.tf .`

   `terraform init` already ran in setup. Run it again only when `providers.tf` or the lock file changes. It reads both files and downloads the [provider](../../docs/glossary.md#provider) ([init](../../docs/glossary.md#init)).

2. **Format the files.**

   ```
   terraform fmt
   ```

   `fmt` keeps every file in one style. A CI pipeline checks the same with `terraform fmt -check` ([production](../../docs/production.md#how-a-change-moves)).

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

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.` with `okta_group.okta_admins will be created`. [Read a plan before you apply](../../docs/concepts.md#read-a-plan-before-you-apply) explains the symbols.

5. **Create the group.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

   This is the first time Terraform signs in to your tenant.

   If you see this instead: `invalid_client`, `invalid_scope` or a 403. The credentials, scopes or admin role do not match. See [errors](../../docs/tenant_setup.md#errors).

6. **Preview again.** Okta now matches the configuration, so nothing is left to change.

   ```
   terraform plan
   ```

   Expected result: `No changes. Your infrastructure matches the configuration.` Running `plan` and `apply` again changes nothing until the code or Okta changes.

7. **List what Terraform manages.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.okta_admins`.

8. **Show what Terraform knows about the group.**

   ```
   terraform state show okta_group.okta_admins
   ```

   Expected result: the group's `id`, `name` and `description`. The `id` matches the one in the group's Admin Console URL.

`apply` wrote `terraform.tfstate`, the state file: Terraform's record of which Okta object each resource is. Without it, Terraform would try to create the group again. `.terraform.lock.hcl`, written by `init` in setup, records the exact provider version, 8.0.0, and its checksums, so every later run uses the same provider build.

## Check

In the Admin Console, open **Directory > Groups**. okta_admins is listed with the description People who administer this Okta org.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- A resource block describes one Okta object.
- `plan` previews the change. `apply` makes it.
- The state file maps each resource to its Okta object.
- `fmt` and `validate` catch layout and syntax mistakes before Okta sees anything.

## At work

- Read every plan for `-` and `-/+` before you type `yes`. A destroy or replacement you did not expect is a reason to stop ([read a plan](../../docs/concepts.md#read-a-plan-before-you-apply)).

## Next lab

[many_groups](../many_groups/README.md)
