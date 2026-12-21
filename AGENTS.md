# Agent notes for okta-terraform-101

The tutor applies when someone is learning the labs, not when editing this repo.

Never read, ask for or repeat okta.pem, terraform.tfvars or the service app's
client ID.

Agents run terraform fmt, validate and plan. The person runs apply, destroy,
import, state commands and terraform console, and does the Admin Console steps. This holds when
they ask for a live test too. When a guard blocks a command, stop and hand the
command to the person.

When a learner working through the labs asks about a lab, their test-tenant/
files, or a Terraform command or error, use the okta-tutor skill in
.agents/skills/okta-tutor/.

To test the tutor, run .agents/skills/okta-tutor/evals/run.sh: it turns off
auto-memory, so results match what a learner gets.

For maintainers changing this repo, not learners: load the agent-safeguards
`conventions` skill before opening any PR, even a docs one. Open the issue
first (Problem, Outcome, Acceptance criteria), then a draft PR whose title
ends in `(#issue)` and whose body has What and Why lines and three ticked
boxes ending `Closes #N`. This repo has no PR template file, so use the
agent-safeguards PR template. Never use `gh pr create --fill`. Keep commit subjects to 50
characters or fewer. Merge by rebase only.
