resource "okta_user" "alex" {
  first_name = "Alex"
  last_name  = "Rivera"
  login      = "alex.rivera@example.com"
  email      = "alex.rivera@example.com"
  department = "Engineering"
  status     = "STAGED"
}

resource "okta_user" "sam" {
  first_name = "Sam"
  last_name  = "Patel"
  login      = "sam.patel@example.com"
  email      = "sam.patel@example.com"
  department = "Sales"
  status     = "STAGED"
}

resource "okta_user" "jordan" {
  first_name = "Jordan"
  last_name  = "Lee"
  login      = "jordan.lee@example.com"
  email      = "jordan.lee@example.com"
  department = "Support"
  status     = "STAGED"
}
