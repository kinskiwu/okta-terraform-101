# Customizations > Brands. Lab that fills it: Branding.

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
