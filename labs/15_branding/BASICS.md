# Branding

Start here. This page is the lab: do every step. [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) is optional and comes after.

Goal: a new brand, Partner portal, has its own theme colors, and no domain uses it.

## New words

- [function](../../docs/glossary.md#function)
- [set](../../docs/glossary.md#set)
- [terraform console](../../docs/glossary.md#terraform-console)

## You need

- [Identity providers](../14_identity_providers/BASICS.md) done.
- `test-tenant/` holds the files from the earlier labs.

## What to build

Okta makes one theme with every brand. `okta_theme` takes over that theme instead of creating one: the theme API only reads and updates, so `theme_id` is required in practice. A data source, `okta_themes`, reads the brand's themes to find that ID.

`data.okta_themes.partner_portal.themes` is a set ("Set of Object" on the provider page). A set has no order, so `[0]` fails on it. `tolist` turns it into a list, and `[0]` takes the first item ([tolist](https://developer.hashicorp.com/terraform/language/functions/tolist)). The brand has one theme, so the first item is the only one.

`brands.tf`: below the first line, add:

```hcl
# No domain uses this brand, so its theme reaches no user.
resource "okta_brand" "partner_portal" {
  name = "Partner portal"
}

data "okta_themes" "partner_portal" {
  brand_id = okta_brand.partner_portal.id
}

resource "okta_theme" "partner_portal" {
  brand_id            = okta_brand.partner_portal.id
  theme_id            = tolist(data.okta_themes.partner_portal.themes)[0].id
  primary_color_hex   = "#1662dd"
  secondary_color_hex = "#ebebed"

  # Okta's API rejects an update that leaves these unset.
  primary_color_contrast_hex             = "#ffffff"
  secondary_color_contrast_hex           = "#000000"
  sign_in_page_touch_point_variant       = "BACKGROUND_IMAGE"
  end_user_dashboard_touch_point_variant = "FULL_THEME"
  error_page_touch_point_variant         = "BACKGROUND_IMAGE"
  email_template_touch_point_variant     = "FULL_THEME"
}
```

| Argument | Required | In the Admin Console |
|---|---|---|
| `okta_brand` `name` | yes | Brand name |
| `okta_theme` `brand_id` | yes | The brand whose **Theme** tab you edit |
| `okta_theme` `theme_id` | in practice | None: Okta made the theme with the brand |
| `okta_theme` `primary_color_hex`, `secondary_color_hex` | no | Primary color, Secondary color |
| `okta_theme` `*_touch_point_variant` | no | How the sign-in page, dashboard, error page and emails use the theme |

See [`okta_brand`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/brand.md), [`okta_theme`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/resources/theme.md) and the data source [`okta_themes`](https://github.com/okta/terraform-provider-okta/blob/v8.0.0/docs/data-sources/themes.md) for every argument.

## Steps

1. **Write the code.** In a text editor, add the three blocks to `test-tenant/brands.tf`. Then, in `test-tenant/`:

   ```
   terraform fmt
   ```

   Expected result: `fmt` prints the name of each file it reformatted, or nothing if every file was already formatted.

   Short on time or stuck? Copy the answer instead:

   ```
   cp ../labs/15_branding/answer/brands.tf .
   ```

2. **Preview the change.**

   ```
   terraform plan
   ```

   Expected result: `Plan: 2 to add, 0 to change, 0 to destroy.` The plan says `data.okta_themes.partner_portal will be read during apply`, and its values show `(known after apply)`, because the brand does not exist yet.

3. **Create the brand.**

   ```
   terraform apply
   ```

   Type `yes` when asked. Expected result: `Apply complete! Resources: 2 added, 0 changed, 0 destroyed.`

4. **Explore the result.** `terraform console` opens a prompt that evaluates what you type and changes nothing.

   ```
   terraform console
   ```

   At the `>` prompt, type each line and press Enter:

   ```
   data.okta_themes.partner_portal.themes
   tolist(data.okta_themes.partner_portal.themes)[0].id
   exit
   ```

   Expected result: the first line prints a set of one theme, which starts with `toset([`. The second prints one quoted ID, and `exit` leaves the prompt.

5. **Confirm nothing is left to do.**

   ```
   terraform plan
   ```

   Expected result: `No changes.`

## Check

In the Admin Console, **Customizations > Brands** lists Partner portal with no domain. Open it: the **Theme** tab shows the primary color #1662dd.

Compare your files with `answer/` if `plan` differs from the expected result.

## What you learned

- A function such as `tolist` turns a value into the shape another argument needs.
- A data source can read an object Okta created for you.
- `terraform console` lets you try an expression before you write it.

## At work

- Brand changes reach users only through a domain or the default brand; change those on a test brand first.
- Theme and brand settings Okta made for you can be adopted the same way: read them with a [data source](../../docs/glossary.md#data-source), then manage them.

## Extra practice

Optional: [EXTRA_PRACTICE.md](EXTRA_PRACTICE.md) has a preview and a customized sign-in page on a brand of their own. Skip it if you like; the next lab does not need it.

## Next lab

[Department groups](../16_department_groups/BASICS.md)
