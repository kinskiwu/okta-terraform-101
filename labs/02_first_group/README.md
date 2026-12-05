# Your first group

Goal: one group, dept_it, appears in the Admin Console.

## New words

- [resource](../../docs/glossary.md#resource)
- [state file](../../docs/glossary.md#state-file)
- [lock file](../../docs/glossary.md#lock-file)

## You need

- [Setup](../01_setup/README.md) done.
- `test-tenant/` holds `providers.tf`, `variables.tf`, `terraform.tfvars`, `okta.pem` and `.terraform.lock.hcl`.

## What to build

Create `groups.tf` in `test-tenant/` and add the dept_it group:

```
resource "okta_group" "dept_it" {
  name        = "dept_it"
  description = "IT department members"
}
```

The whole `resource` section is a [block](../../docs/glossary.md#block). Each `name = value` line inside its braces is an [argument](../../docs/glossary.md#argument).

`okta_group` is the resource type. `dept_it` is the name Terraform uses for it. `name` is the name Okta shows. For every group in these labs, the two names are the same. That is this course's convention, not an Okta rule.

| Argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Name |
| `description` | no | Description |

See [`okta_group`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/group.md) for every argument.

## Steps

1. **Write the code.** In a text editor, create `groups.tf` in `test-tenant/` and type the block from What to build. Then, in `test-tenant/`:

   ```
   ls
   ```

   Expected result: `ls` lists `groups.tf`.

   Short on time or stuck? Copy the answer instead: `cp ../labs/02_first_group/answer/groups.tf .`

   You ran [`terraform init`](../../docs/glossary.md#init) in setup. It downloads the [provider](../../docs/glossary.md#provider). Run it again only when `providers.tf` or the lock file changes.

2. **Format the files.**

   ```
   terraform fmt
   ```

   Expected result: no output, or `groups.tf` if `fmt` changed its layout.

3. **Check the configuration.**

   ```
   terraform validate
   ```

   Expected result: `Success! The configuration is valid.`

4. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.` with `okta_group.dept_it will be created`. [Read a plan before you apply](../../docs/concepts.md#read-a-plan-before-you-apply) explains the symbols.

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

   Expected result: `No changes. Your infrastructure matches the configuration.`

7. **List what Terraform manages.**

   ```
   terraform state list
   ```

   Expected result: `okta_group.dept_it`.

8. **Show what Terraform knows about the group.**

   ```
   terraform state show okta_group.dept_it
   ```

   Expected result: the group's `id`, `name` and `description`. The `id` matches the one in the group's Admin Console URL.

`apply` wrote `terraform.tfstate`, the state file: Terraform's record of which Okta object each resource is. Without it, Terraform would create the group again. `providers.tf` allows any 8.x provider with `~> 8.0`. `.terraform.lock.hcl` records the version `init` installed, so every learner runs the same one.

## Check

In the Admin Console, open **Directory > Groups**. dept_it is listed with the description IT department members.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- A resource block describes one Okta object.
- `fmt` and `validate` catch layout and syntax mistakes. `plan` previews the change. `apply` makes it.
- The state file maps each resource to its Okta object.

## At work

- Read every plan for `-` and `-/+` before you type `yes`. A destroy or replacement you did not expect is a reason to stop ([read a plan](../../docs/concepts.md#read-a-plan-before-you-apply)).

## Next lab

[More groups](../03_many_groups/README.md)
