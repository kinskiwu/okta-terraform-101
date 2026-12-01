# users

Goal: three staged test users with a `department` attribute appear under Directory > People.

## New words

- [argument](../../docs/glossary.md#argument)

## You need

- [many_groups](../many_groups/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf`, `variables.tf` and `outputs.tf` from many_groups.

## What changes

`users.tf` is new. It holds three users; this is the first of them:

```hcl
resource "okta_user" "alex" {
  first_name = "Alex"
  last_name  = "Rivera"
  login      = "alex.rivera@example.com"
  email      = "alex.rivera@example.com"
  department = "Engineering"
  status     = "STAGED"
}
```

Sam Patel (Sales) and Jordan Lee (Support) follow the same pattern. `example.com` is reserved for documentation, so no email reaches a real person. Staged users get no activation email. Three users keep the tenant well inside the free plan's 10-active-user limit ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).

## Steps

1. **Copy the file in.** In `test-tenant/`:

   ```
   cp ../labs/users/users.tf .
   ls
   ```

   Expected result: `ls` lists `users.tf`.

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 3 to add, 0 to change, 0 to destroy.`

3. **Create the users.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.`

   If you see this instead: a 403 error. The service app does not have the Super Administrator role; see [errors](../../docs/tenant_setup.md#errors).

## Check

In the Admin Console, open **Directory > People**. Alex Rivera, Sam Patel and Jordan Lee are listed with status Staged. Each profile shows its department.

## What you learned

- Each line inside a block is an argument that sets one attribute of the Okta object.
- `status = "STAGED"` creates users without activating them.
- One file holds every object of one type, here users.

## Tested

Tested: Not yet run on a live tenant.

## Next lab

[group_rules](../group_rules/README.md)
