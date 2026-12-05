# Branding: extra practice

You finished the basics in [BASICS.md](BASICS.md). This page is optional practice with less help.

## How every exercise works

- Write the exercise's blocks into `test-tenant/practice.tf`, below its first line. Edit no other file.
- Do one exercise at a time. To tear it down, delete every line below the first line of `practice.tf`, run `terraform plan` and check it destroys exactly the exercise's count, then run `terraform apply`. One at a time, so the destroy count proves only that exercise goes.
- Each exercise names only its own blocks, `okta_group.practice_users`, the three test users and the root variables `var.org_name` and `var.base_url`, so its answer works after every later lab.
- Every scope is already granted from [Setup](../01_setup/BASICS.md).

## signin_pages

Ticket: design wants to try a custom sign-in page on a test brand.

Build `okta_brand.signin_practice` (name `Sign-in practice`), `okta_preview_signin_page.signin_practice` and `okta_customized_signin_page.signin_practice`, both on that brand. Both pages take the same HTML, the one in the answer.

The answer keeps the HTML once, in a local value `signin_page_html` written as a heredoc string, so both pages share one copy. A `locals` block names a value once; [Department groups](../16_department_groups/BASICS.md) covers it. The local is optional: you may put the HTML in each `page_content` instead.

Provider page: [`okta_preview_signin_page`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/preview_signin_page.md), [`okta_customized_signin_page`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/customized_signin_page.md), [heredoc strings](https://developer.hashicorp.com/terraform/language/expressions/strings#heredoc-strings), [locals](https://developer.hashicorp.com/terraform/language/values/locals).

Guard: the pages sit on their own brand, which no domain uses, so no user sees them.

The third-generation widget needs widget version 7.8 or later, so set `widget_version = "^7"` with `widget_generation = "G3"`.

Expected plan: `3 to add`. Teardown: `3 to destroy`.

<details>
<summary>Answer</summary>

```hcl
locals {
  signin_page_html = <<-HTML
    <!DOCTYPE html>
    <html>
    <head>
      <title>{{pageTitle}}</title>
      {{{SignInWidgetResources}}}
    </head>
    <body>
      <div id="okta-login-container"></div>
      {{{OktaUtil}}}
      <script type="text/javascript" nonce="{{nonceValue}}">
        var oktaSignIn = new OktaSignIn(OktaUtil.getSignInWidgetConfig());
        oktaSignIn.renderEl({ el: "#okta-login-container" }, OktaUtil.completeLogin);
      </script>
    </body>
    </html>
  HTML
}

resource "okta_brand" "signin_practice" {
  name = "Sign-in practice"
}

resource "okta_preview_signin_page" "signin_practice" {
  brand_id       = okta_brand.signin_practice.id
  page_content   = local.signin_page_html
  widget_version = "^7" # The third-generation widget needs 7.8 or later.

  widget_customizations {
    widget_generation = "G3"
  }
}

resource "okta_customized_signin_page" "signin_practice" {
  brand_id       = okta_brand.signin_practice.id
  page_content   = local.signin_page_html
  widget_version = "^7" # The third-generation widget needs 7.8 or later.

  widget_customizations {
    widget_generation = "G3"
  }
}
```

</details>

Back to [Branding](BASICS.md).
