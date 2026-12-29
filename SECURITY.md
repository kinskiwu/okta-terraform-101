# Security

**Report vulnerabilities privately with [GitHub's report form](https://github.com/kinskiwu/okta-terraform-101/security/advisories/new).**

Do not open a public issue or pull request. Include:

- the lab, file or step
- what happens when someone follows it
- what an attacker gains

Leave your org URL, client ID, private key and email addresses out of the report.

## What counts

- a step that exposes a private key, a token or `terraform.tfvars`
- a step that gives more access than the page says
- a tutor instruction that makes an agent read a secret or change a tenant

The labs give a service app Super Administrator on purpose, so [use a test tenant](README.md#use-a-test-tenant).

For a lab that is wrong or unclear, open an issue instead.

For a flaw in Okta or its Terraform provider, report it to them.

## Fixes

Fixes land on `main` and go into the next release.
