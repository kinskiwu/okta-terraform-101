# Test users

Goal: three staged test users with a `department` attribute appear under Directory > People.

## New words

- [argument](../../docs/glossary.md#argument)

## You need

- [More groups](../03_many_groups/README.md) done.
- `test-tenant/` holds the setup files and `groups.tf` and `outputs.tf` from the previous lab.

## What to build

`users.tf` (new): add three staged users. The first one:

```
resource "okta_user" "alex_rivera" {
  first_name = "Alex"
  last_name  = "Rivera"
  login      = "alex.rivera@example.com"
  email      = "alex.rivera@example.com"
  department = "Engineering"
  status     = "STAGED"
}
```

Write the other two the same way:

- `sam_patel`: Sam Patel, `sam.patel@example.com` as login and email, department `Sales`.
- `jordan_lee`: Jordan Lee, `jordan.lee@example.com` as login and email, department `Marketing`.

| Argument | Required | In the Admin Console |
|---|---|---|
| `first_name`, `last_name` | yes | First name, Last name |
| `login` | yes | Username |
| `email` | yes | Primary email |
| `department` | no | Department |
| `status` | no | Status: `ACTIVE` (the default), `STAGED`, `SUSPENDED` or `DEPROVISIONED` |

See [`okta_user`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/user.md) for every argument.

- `example.com` is reserved for documentation, so no email reaches a real person.
- Okta sends the activation email only when a user is activated, so staged users get none ([activate users](https://help.okta.com/oie/en-us/content/topics/users-groups-profiles/usgp-activate-user-account.htm)).
- Three users stay well inside the Integrator Free Plan's limit of 10 active users ([org defaults](https://developer.okta.com/docs/reference/org-defaults/)).

## Steps

1. **Write the code.** In a text editor, create `users.tf` in `test-tenant/` with the three users. Then, in `test-tenant/`:

   ```
   terraform fmt
   ls
   ```

   Expected result: `ls` lists `users.tf`.

   Short on time or stuck? Copy the answer instead: `cp ../labs/04_users/answer/users.tf .`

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

   If you see this instead: a `403` error. The service app lacks the Super Administrator role ([errors](../../docs/tenant_setup.md#errors)).

## Check

In the Admin Console, open **Directory > People**. Alex Rivera, Sam Patel and Jordan Lee are listed with status Staged. Each profile shows its department.

Compare your file with `answer/` if `plan` differs from the expected result.

## What you learned

- Each line inside a block is an argument that sets one attribute of the Okta object.
- `status = "STAGED"` creates users without activating them.
- One file holds every object of one type, here users.

## At work

- An HR system or directory usually owns users, not Terraform ([what belongs in Terraform](../../docs/production.md#what-belongs-in-terraform-at-work)).
- Removing an `okta_user` block deactivates and deletes the user in one `apply`, and Okta can't undo a deletion. Deprovision a user first ([deprovision first](../../docs/production.md#deprovision-users-before-you-delete-them)).

## Next lab

[Group rules](../05_group_rules/README.md)
