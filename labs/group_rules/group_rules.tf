# TODO: make the dept_engineering_rule group rule. Remove the # marks from the block below.
# resource "okta_group_rule" "dept_engineering_rule" {
#   name              = "dept_engineering_rule"
#   status            = "ACTIVE"
#   group_assignments = [okta_group.managed["dept_engineering"].id]
#   expression_type   = "urn:okta:expression:1.0"
#   expression_value  = "user.department == \"Engineering\""
# }
