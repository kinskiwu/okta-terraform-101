# Directory > Groups, Rules tab. Labs that fill it: People; Department groups.

resource "okta_group_rule" "dept_engineering_rule" {
  name              = "dept_engineering_rule"
  status            = "ACTIVE"
  group_assignments = [okta_group.departments["dept_engineering"].id]
  expression_type   = "urn:okta:expression:1.0"
  expression_value  = "String.toLowerCase(user.department) == \"engineering\""
}
