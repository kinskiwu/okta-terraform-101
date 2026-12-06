# Network zones: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Write the exercise's blocks into `test-tenant/practice.tf`, below its first line. Edit no other file.
- Do one exercise at a time, so the destroy count proves only that exercise goes.
- To tear an exercise down:
  1. Delete every line below the first line of `practice.tf`.
  2. Run `terraform plan`. Check it destroys exactly the exercise's count.
  3. Run `terraform apply`.
- Each exercise names only its own blocks, `okta_group.practice_users`, the three test users and the root variables `var.org_name` and `var.base_url`. That keeps its answer working after every later lab.
- Every scope is already granted from [Setup](../01_setup/BASICS.md).
- Exception: the `linkedin` exercise also adds one line to `terraform.tfvars`. Its teardown removes it.

## linkedin

Ticket: marketing shares one LinkedIn company login.

Build `variable "linkedin_shared_password"`, marked `sensitive`, and `okta_app_shared_credentials.linkedin`. Both go in `practice.tf`. The app takes:

- label `LinkedIn`
- URL `https://linkedin.example.com/login`
- button `btn-login`
- username field `txtbox-username`
- password field `txtbox-password`
- shared username `marketing-team`
- shared password from the variable

Then add this to `terraform.tfvars`, on its own line, once:

```
linkedin_shared_password = "practice-only-not-a-real-password"
```

Provider page: [`okta_app_shared_credentials`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/app_shared_credentials.md), and [sensitive variables](https://developer.hashicorp.com/terraform/language/block/variable#sensitive).

Guard: the URL and password are placeholders, and no one is assigned the app.

**Use only the placeholder password.**

`plan` shows `(sensitive value)`, but the [state file](../../docs/glossary.md#state-file) still holds it in plain text. After the teardown, `terraform.tfstate.backup` still holds it too, until the next `apply` that changes state.

Expected plan: `1 to add`.

Teardown: when you delete the lines in `practice.tf`, also delete the `linkedin_shared_password` line from `terraform.tfvars`. Do it before you run `plan`. Then `plan` shows `1 to destroy`.

Left in, the `linkedin_shared_password` line makes Terraform warn about a value for an undeclared variable.

<details>
<summary>Answer</summary>

```hcl
variable "linkedin_shared_password" {
  description = "Password of the shared LinkedIn company login"
  type        = string
  sensitive   = true
}

resource "okta_app_shared_credentials" "linkedin" {
  label           = "LinkedIn"
  url             = "https://linkedin.example.com/login"
  button_field    = "btn-login"
  username_field  = "txtbox-username"
  password_field  = "txtbox-password"
  shared_username = "marketing-team"
  shared_password = var.linkedin_shared_password
}
```

</details>

## partner_portal

Ticket: a partner portal will call Okta from its own web address.

Build `okta_trusted_origin.partner_portal` (name `partner_portal`, origin `https://partner-portal.example.com`) with one `scopes` block whose `type` is `CORS`. `scopes` is a block, as taught in [Apps](../09_apps/BASICS.md).

Provider page: [`okta_trusted_origin`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/trusted_origin.md).

Guard: no web page calls Okta from this address.

Expected plan: `1 to add`.

Try next: add a second `scopes` block with `type = "REDIRECT"`. `plan` shows `1 to change`.

Teardown: `1 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_trusted_origin" "partner_portal" {
  name   = "partner_portal"
  origin = "https://partner-portal.example.com"

  scopes {
    type = "CORS"
  }
}
```

</details>

## behaviors

Ticket: security wants Okta to flag sign-ins from a new city, IP or device, or at impossible speed.

Build four behavior detections, each with a `settings` block:

- `okta_behavior_anomalous_location.unfamiliar_city` (`granularity = "CITY"`, `max_events_used_for_evaluation = 20`)
- `okta_behavior_anomalous_ip.unfamiliar_ip` (`max_events_used_for_evaluation = 20`)
- `okta_behavior_anomalous_device.unfamiliar_device` (`max_events_used_for_evaluation = 20`)
- `okta_behavior_velocity.impossible_travel` (`velocity_kph = 805`)

Provider page: [`okta_behavior_velocity`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/behavior_velocity.md). The other three follow the same shape. Each also needs `name`, equal to its Terraform name, and `type`: `ANOMALOUS_LOCATION`, `ANOMALOUS_IP`, `ANOMALOUS_DEVICE` or `VELOCITY`.

Guard: no policy rule uses them, so nothing acts on what they detect. Their names differ from Okta's built-in behaviors.

The provider documents no import for these four. If state is lost, delete them by hand under **Security > Behavior Detection**.

Expected plan: `4 to add`.

Try next: `velocity_kph = 1000`, `1 to change`.

Teardown: `4 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_behavior_anomalous_location" "unfamiliar_city" {
  name = "unfamiliar_city"
  type = "ANOMALOUS_LOCATION"

  settings {
    granularity                    = "CITY"
    max_events_used_for_evaluation = 20
  }
}

resource "okta_behavior_anomalous_ip" "unfamiliar_ip" {
  name = "unfamiliar_ip"
  type = "ANOMALOUS_IP"

  settings {
    max_events_used_for_evaluation = 20
  }
}

resource "okta_behavior_anomalous_device" "unfamiliar_device" {
  name = "unfamiliar_device"
  type = "ANOMALOUS_DEVICE"

  settings {
    max_events_used_for_evaluation = 20
  }
}

resource "okta_behavior_velocity" "impossible_travel" {
  name = "impossible_travel"
  type = "VELOCITY"

  settings {
    velocity_kph = 805
  }
}
```

</details>

## hooks

Ticket: the identity team prepares a token hook and a user-created event hook before the receiving service exists.

Build these, each with `name` equal to its label:

- `okta_hook_key.hook_signing_key`: a key the provider documents for use with Okta inline hooks. This exercise does not connect it to the inline hook.
- `okta_inline_hook.token_enrichment_hook`: type `com.okta.oauth2.tokens.transform`, version `1.0.0`, URI `https://example.com/hooks/token`, method `POST`.
- `okta_event_hook.user_created_hook`: event `user.lifecycle.create`, URI `https://example.com/hooks/user-created`.

Okta refuses some placeholder hosts, such as `hooks.example.com`, with `Invalid URL provided`.

Provider page: [`okta_hook_key`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/hook_key.md), [`okta_inline_hook`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/inline_hook.md), [`okta_event_hook`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/event_hook.md).

Guard: Okta sends no events until an event hook is verified, and this exercise never verifies it. Nothing in Okta calls the inline hook.

`channel` is an argument written `channel = { ... }`, not a block. The inline hook's channel takes `version`, `uri` and `method`. The event hook's takes `type = "HTTP"`, `version` and `uri`.

Expected plan: `3 to add`.

Teardown: `3 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_hook_key" "hook_signing_key" {
  name = "hook_signing_key"
}

resource "okta_inline_hook" "token_enrichment_hook" {
  name    = "token_enrichment_hook"
  type    = "com.okta.oauth2.tokens.transform"
  version = "1.0.0"

  channel = {
    version = "1.0.0"
    uri     = "https://example.com/hooks/token"
    method  = "POST"
  }
}

resource "okta_event_hook" "user_created_hook" {
  name   = "user_created_hook"
  events = ["user.lifecycle.create"]

  channel = {
    type    = "HTTP"
    version = "1.0.0"
    uri     = "https://example.com/hooks/user-created"
  }
}
```

</details>

## device_assurance

Ticket: security drafts a baseline for each phone and laptop platform before any policy uses it.

Build one device assurance policy per platform:

- `okta_policy_device_assurance_android.android_baseline_policy` (`secure_hardware_present = true`)
- `okta_policy_device_assurance_ios.ios_baseline_policy` (`jailbreak = false`)
- `okta_policy_device_assurance_macos.macos_baseline_policy` (`secure_hardware_present = true`)
- `okta_policy_device_assurance_windows.windows_baseline_policy` (`secure_hardware_present = true`)

Provider page: [`okta_policy_device_assurance_ios`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/policy_device_assurance_ios.md). Each needs `name`, equal to its Terraform name, and `platform`, which must match its resource type: `ANDROID`, `IOS`, `MACOS` or `WINDOWS`.

Guard: no app sign-on policy rule uses them, so they check no device.

Expected plan: `4 to add`.

Try next: `jailbreak = true` on iOS, `1 to change`.

Teardown: `4 to destroy`.

<details>
<summary>Answer</summary>

```hcl
resource "okta_policy_device_assurance_android" "android_baseline_policy" {
  name                    = "android_baseline_policy"
  platform                = "ANDROID"
  secure_hardware_present = true
}

resource "okta_policy_device_assurance_ios" "ios_baseline_policy" {
  name      = "ios_baseline_policy"
  platform  = "IOS"
  jailbreak = false
}

resource "okta_policy_device_assurance_macos" "macos_baseline_policy" {
  name                    = "macos_baseline_policy"
  platform                = "MACOS"
  secure_hardware_present = true
}

resource "okta_policy_device_assurance_windows" "windows_baseline_policy" {
  name                    = "windows_baseline_policy"
  platform                = "WINDOWS"
  secure_hardware_present = true
}
```

</details>

Back to [Network zones](BASICS.md).
