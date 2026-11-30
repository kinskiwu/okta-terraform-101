resource "okta_group_rule" "engineering" {
  name              = "Engineering by department"
  status            = "ACTIVE"
  group_assignments = [okta_group.team["engineering"].id]
  expression_type   = "urn:okta:expression:1.0"
  expression_value  = "user.department == \"Engineering\""
}
