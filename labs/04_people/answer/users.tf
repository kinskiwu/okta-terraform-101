# Directory > People. Lab that fills it: People.

resource "okta_user" "alex_rivera" {
  first_name = "Alex"
  last_name  = "Rivera"
  login      = "test.alex.rivera@<your-domain>"
  email      = "test.alex.rivera@<your-domain>"
  department = "Engineering"
  status     = "STAGED"
}

resource "okta_user" "sam_patel" {
  first_name = "Sam"
  last_name  = "Patel"
  login      = "test.sam.patel@<your-domain>"
  email      = "test.sam.patel@<your-domain>"
  department = "Sales"
  status     = "STAGED"
}

resource "okta_user" "jordan_lee" {
  first_name = "Jordan"
  last_name  = "Lee"
  login      = "test.jordan.lee@<your-domain>"
  email      = "test.jordan.lee@<your-domain>"
  department = "Marketing"
  status     = "STAGED"
}
