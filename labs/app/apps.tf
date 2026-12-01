# TODO: an okta_app_oauth resource named salesforce, with these arguments:
#   label          = "Salesforce"
#   type           = "web"
#   grant_types    = ["authorization_code"]
#   response_types = ["code"]
#   redirect_uris  = ["http://localhost:8080/authorization-code/callback"]
#   omit_secret    = true

# TODO: an okta_app_group_assignments resource named salesforce.
#   Its app_id is the id of okta_app_oauth.salesforce.
#   One nested group block, with id set to the id of okta_group.app_salesforce_users.

# TODO: an okta_group data source named everyone that reads
#   the group with name "Everyone" and type "BUILT_IN".
