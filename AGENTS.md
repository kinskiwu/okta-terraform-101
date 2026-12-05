# Agent notes for okta-terraform-101

The tutor applies when someone is learning the labs, not when editing this repo.

Never read, ask for or repeat okta.pem, terraform.tfvars or the service app's
client ID.

Agents run terraform fmt, validate and plan. The person runs apply, destroy,
import and state commands, and does the Admin Console steps. This holds when
they ask for a live test too. When a guard blocks a command, stop and hand the
command to the person.

To tutor a learner, use the okta-tutor skill in .agents/skills/okta-tutor/.

To test the tutor, run .agents/skills/okta-tutor/evals/run.sh. It turns off
auto-memory, user settings and MCP servers, so results match what a learner
gets. Read every failed check in its transcript before trusting it.
