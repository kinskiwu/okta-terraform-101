# Concepts

The ideas the labs rely on. Each lab links to the section it needs.

## Desired state, not a script

Your `.tf` files describe how Okta should end up, not the steps to get there ([What is Terraform?](https://developer.hashicorp.com/terraform/intro)). On each `plan`, Terraform compares three things: your files, its [state file](glossary.md#state-file), and Okta. It then changes only the difference.

That has two results you see in the labs:

- An edit made in the Admin Console to a managed object is [drift](glossary.md#drift). The next `apply` puts the object back to match the files.
- Removing a block, or an entry from a [for_each](glossary.md#for_each) map, tells Terraform the object should not exist. The next `apply` deletes it.

A script runs its steps every time and does not know what already exists. Terraform knows, so running `apply` twice in a row changes nothing the second time.

## Read a plan before you apply

`plan` marks each object with a symbol ([Terraform's plan legend](https://github.com/hashicorp/terraform/blob/v1.17.2/internal/command/jsonformat/plan.go)):

| Symbol | Meaning |
|---|---|
| `+` | create |
| `-` | destroy |
| `~` | update in place: the object keeps its ID |
| `-/+` | destroy, then create a replacement |

Two more markers matter ([HashiCorp plan tutorial](https://developer.hashicorp.com/terraform/tutorials/cli/plan)):

- `# forces replacement` sits next to the argument that makes Terraform replace the object instead of updating it.
- `(known after apply)` marks a value Okta sets during `apply`, such as a new object's ID.

In Okta, a replacement is a new object with a new ID. Anything that pointed at the old ID by hand, outside Terraform, no longer points at the object. Stop and find the cause of any destroy or replacement you did not expect before you type `yes`.

## What deletes a real object

- **Deleting a resource block** plans a destroy of its object.
- **Deleting a map entry** under `for_each` plans a destroy of that entry's object.
- **Renaming a map key** changes the object's [resource address](glossary.md#resource-address). Terraform identifies `for_each` objects by key ([for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each)), so it plans to delete the object and create a new one with a new ID. A [moved block](glossary.md#moved-block) turns that into a move.
- **A [removed block](glossary.md#removed-block) with `destroy = false`** stops Terraform from tracking the object and leaves it in Okta ([removed](https://developer.hashicorp.com/terraform/language/block/removed)).
- **`prevent_destroy`** in a `lifecycle` block does not help when you delete the block itself: the setting goes with it ([lifecycle](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)).
- **Users** are deleted for good. Okta can't undo a user deletion (see [destroy](glossary.md#destroy)).

## When something goes wrong

- **An apply fails partway.** Terraform records what finished in the state file and does not roll back the rest ([HashiCorp apply tutorial](https://developer.hashicorp.com/terraform/tutorials/cli/apply)). Run `plan` again and apply what it shows.
- **The state file is lost.** Terraform no longer knows the objects exist, so it plans to create them again ([State](https://developer.hashicorp.com/terraform/language/state)). Bring each one back under Terraform with an [import block](glossary.md#import-block), as in the [import](../labs/import/README.md) lab.
- **You want to undo a change.** Terraform has no undo command. Change the code back, then run `plan` and `apply`. Objects that were deleted and created again get new IDs. Deleted users can't come back.

## Which Okta policy applies

- A **global session policy** controls how a user signs in to Okta and how long the session lasts. An **app sign-on policy** adds checks before a user opens one app. The Admin Console calls app sign-on policies Authentication Policies; Terraform calls them `okta_app_signon_policy`. Identity Engine evaluates both ([Okta policies](https://developer.okta.com/docs/concepts/policies/)).
- Okta checks policies in priority order, then the rules inside the matching policy in priority order. The default policy is always last and applies to all users ([Okta policies](https://developer.okta.com/docs/concepts/policies/)).
- When a new policy or rule takes a priority already in use, Okta shifts the existing one down by one, and the ones below it too ([Okta priority guide](https://developer.okta.com/docs/guides/policy-rule-prioritization/main/)). So a policy created at priority 1 in a working org moves every existing custom policy of that type down. Global session policies keep their priorities sequential from 1. Authentication policies start at 0 and allow gaps.
- Every new app, except API service apps, starts on the shared default app sign-on policy. Editing that default changes every app on it ([Okta app sign-on policies](https://help.okta.com/oie/en-us/content/topics/identity-engine/policies/about-app-sign-on-policies.htm)). Removing `authentication_policy` from an app ([`okta_app_oauth`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_oauth.md)), or destroying a custom policy ([`okta_app_signon_policy`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_signon_policy.md)), puts its apps back on the default.
- A global session policy covers only the users in its groups. The [global_session_policy](../labs/global_session_policy/README.md) lab scopes it to a group of staged test users, so it does not cover your admin account. A scope that covers your own account can lock you out.
