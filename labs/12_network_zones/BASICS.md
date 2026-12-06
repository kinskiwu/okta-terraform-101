# Network zones

Start here. This page is the lab: do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: an IP network zone, office_zone, takes its range from a variable you set in `terraform.tfvars`, and nothing uses it.

## New words

- [variable](../../docs/glossary.md#variable)
- [validation](../../docs/glossary.md#validation)

## You need

- [Sign-on policies](../11_sign_on_policies/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

A zone with `usage = "POLICY"`, like this one, matters only when a policy rule names it, so one that nothing uses is safe to create and change. A blocklist zone is different: it blocks its range for the whole org, with no rule. This one takes its IP range from a variable, so the range lives in `terraform.tfvars` and not in a `.tf` file.

`variables.tf`: at the end, add:

```hcl
variable "office_cidr" {
  description = "Office public IP range in CIDR form, for example 203.0.113.0/24"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.office_cidr))
    error_message = "office_cidr must be an IPv4 range in CIDR form, such as 203.0.113.0/24."
  }
}
```

- `type` rejects a value of the wrong kind.
- `description` shows when Terraform asks you for a value.
- `validation` checks the value before any change ([custom validation rules](https://developer.hashicorp.com/terraform/language/block/variable#validation)). CIDR form is an address, a slash and the number of fixed leading bits: `203.0.113.0/24` covers `203.0.113.0` to `203.0.113.255`. [`cidrnetmask`](https://developer.hashicorp.com/terraform/language/functions/cidrnetmask) fails on anything else, and `can` turns that failure into `false`, so `can(cidrnetmask(...))` is true only for an IPv4 range in CIDR form.

`networks.tf`: below the first line, add:

```hcl
# No policy uses this zone. Its range comes from office_cidr in terraform.tfvars.
resource "okta_network_zone" "office_zone" {
  name     = "office_zone"
  type     = "IP"
  usage    = "POLICY"
  gateways = [var.office_cidr]
}
```

`203.0.113.0/24` and `198.51.100.0/24` are reserved for documentation (RFC 5737), so no real traffic comes from them.

| `okta_network_zone` argument | Required | In the Admin Console |
|---|---|---|
| `name` | yes | Zone name |
| `type` | yes | IP Zone or Dynamic Zone |
| `usage` | no | `POLICY` (the default) or `BLOCKLIST`. Never use `BLOCKLIST` here: it blocks sign-in from the zone |
| `gateways` | no | Gateway IPs (ranges in CIDR form, as here) |

See [`okta_network_zone`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/network_zone.md) for every argument.

## Steps

1. **Write the code.** In a text editor, add the variable to `test-tenant/variables.tf` and the zone to `networks.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answers instead:

   ```
   cp ../labs/12_network_zones/answer/variables.tf .
   cp ../labs/12_network_zones/answer/networks.tf .
   ```

2. **Set the value.** Open `terraform.tfvars` and add this on its own line, once:

   ```
   office_cidr = "203.0.113.0/24"
   ```

   Copying the answer does not do this step for you.

3. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 1 to add, 0 to change, 0 to destroy.`

   If you see this instead: a prompt `var.office_cidr` asking for a value. `terraform.tfvars` has no `office_cidr` line. Press Ctrl+C and do step 2.

4. **Create the zone.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

5. **Override the value for one run.**

   ```
   terraform plan -var "office_cidr=198.51.100.0/24"
   ```

   Expected result: `~ gateways` and `Plan: 0 to add, 1 to change, 0 to destroy.` Do not apply. `-var` beats `terraform.tfvars` for that run only.

6. **Try a bad value.** The range below has no `/24`, so it is not in CIDR form.

   ```
   terraform plan -var "office_cidr=203.0.113.0"
   ```

   Expected result: `Error: Invalid value for variable`, then the `error_message` text. Nothing changes. The error can take a few seconds: Terraform reads every object from Okta first.

7. **Confirm nothing is left to do.**

   ```
   terraform plan
   ```

   Expected result: `No changes.` Without `-var`, Terraform reads the range from `terraform.tfvars` again.

## Check

In the Admin Console, **Security > Networks** lists office_zone as an IP zone with the range 203.0.113.0/24. No policy uses it.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A variable with `type`, `description` and `validation` checks its value before any change.
- `terraform.tfvars` sets a variable, and `-var` overrides it for one run.
- An object that nothing uses is safe to practice on.

## At work

- One configuration can serve several tenants with a different `terraform.tfvars` each ([environments](../../docs/production.md#environments)).
- Use a zone in a sign-on policy rule only after testing it on a test group.

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has a shared-login app with a sensitive variable, a trusted origin, behavior detections, hooks and device assurance policies. Skip it if you like; the next lab does not need it.

## Next lab

[Authorization server](../13_authorization_server/BASICS.md)
