# More groups

Goal: three more department groups appear in the Admin Console. An output prints all four department IDs.

## New words

- [reference](../../docs/glossary.md#reference)
- [output](../../docs/glossary.md#output)

## You need

- [Your first group](../02_first_group/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf` from the previous lab.

## What to build

`groups.tf`: keep `okta_group.dept_it` as it is, and add three blocks below it:

```
resource "okta_group" "dept_engineering" {
  name        = "dept_engineering"
  description = "Engineering department members"
}

resource "okta_group" "dept_sales" {
  name        = "dept_sales"
  description = "Sales department members"
}

resource "okta_group" "dept_marketing" {
  name        = "dept_marketing"
  description = "Marketing department members"
}
```

`outputs.tf` (new): add an output that prints each department group's ID:

```
output "dept_group_ids" {
  description = "Okta ID of each department group"
  value = {
    dept_it          = okta_group.dept_it.id
    dept_engineering = okta_group.dept_engineering.id
    dept_sales       = okta_group.dept_sales.id
    dept_marketing   = okta_group.dept_marketing.id
  }
}
```

`okta_group.dept_engineering.id` is a reference: it reads the ID Okta gave that group.

## Steps

1. **Write the code.** In a text editor, add the three groups to `test-tenant/groups.tf`, and create `outputs.tf` in `test-tenant/` with the output. Then, in `test-tenant/`:

   ```
   terraform fmt
   ls
   ```

   Expected result: `ls` lists `groups.tf` and `outputs.tf`.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/03_many_groups/answer/groups.tf .
   cp ../labs/03_many_groups/answer/outputs.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.` The new [addresses](../../docs/glossary.md#resource-address) are `okta_group.dept_engineering`, `okta_group.dept_sales` and `okta_group.dept_marketing`. dept_it is not in the plan.

   If you see this instead: `No configuration files`. The terminal is not in `test-tenant/`. See [errors](../../docs/tenant_setup.md#errors).

3. **Create the groups.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.` and `dept_group_ids` with four IDs.

4. **Print the output again.**

   ```
   terraform output dept_group_ids
   ```

   Expected result: the same four names and IDs.

## Check

In the Admin Console, open **Directory > Groups**. dept_engineering, dept_sales and dept_marketing are listed next to dept_it.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- Each `resource` block makes one object in Okta.
- Adding to a file leaves existing resources untouched.
- An output prints values Terraform learned from Okta, read through references.

## At work

- Renaming a block deletes the group and creates a new one with a new ID, unless you add a `moved` block ([what deletes a real object](../../docs/concepts.md#what-deletes-a-real-object)).

## Next lab

[Test users](../04_users/README.md)
