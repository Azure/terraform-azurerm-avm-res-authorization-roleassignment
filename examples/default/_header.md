# Default example

This is an end-to-end example of the module's Azure Resource Manager role assignments at resource, resource group, subscription, management group, and arbitrary scopes.

The principals are the identity running Terraform plus managed identities that the example creates through Azure Resource Manager: system-assigned identities on Automation accounts, and user-assigned identities. The example creates no Entra ID users, groups, or app registrations, so it needs no Microsoft Graph write permissions. It also assigns only non-privileged roles, such as Contributor and Reader.

The test management group's parent defaults to the test subscription's parent management group, found through Azure Resource Graph. Set `test_management_group_display_name` to use a different existing management group. The deployment identity needs access to that group; this example does not grant permissions.

The example also creates a custom role definition under that parent management group and assigns it by name. Set `include_custom_role_definition` to `false` to skip it.
