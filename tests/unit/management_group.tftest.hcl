mock_provider "azapi" {
  mock_data "azapi_client_config" {
    defaults = {
      subscription_id          = "00000000-0000-0000-0000-000000000002"
      subscription_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000002"
      tenant_id                = "00000000-0000-0000-0000-000000000001"
    }
  }

  mock_data "azapi_resource_action" {
    defaults = {
      output = {
        parent = "avm-tests"
      }
    }
  }
}

mock_provider "azuread" {}

mock_provider "random" {
  mock_resource "random_uuid" {
    defaults = {
      result = "00000000-0000-0000-0000-000000000004"
    }
  }
}

mock_provider "time" {}

override_module {
  target = module.role_assignments
}

variables {
  enable_telemetry = false
}

run "default_parent_and_custom_role" {
  command = apply

  module {
    source = "./examples/default"
  }

  plan_options {
    target = [azapi_resource.management_group, azapi_resource.test_role_definition]
  }

  assert {
    condition     = azapi_resource.management_group.parent_id == "/" && azapi_resource.management_group.body.properties.details.parent.id == "/providers/Microsoft.Management/managementGroups/avm-tests"
    error_message = "A null display name must use the test subscription's parent management group from Resource Graph."
  }

  assert {
    condition     = azapi_resource.test_role_definition[0].parent_id == "/providers/Microsoft.Management/managementGroups/avm-tests" && azapi_resource.test_role_definition[0].body.properties.assignableScopes == ["/providers/Microsoft.Management/managementGroups/avm-tests"]
    error_message = "The custom role must be created at, and assignable from, the test parent management group."
  }

  assert {
    condition     = azapi_resource.test_role_definition[0].body.properties.roleName == "Example-Role-00000000-0000-0000-0000-000000000004"
    error_message = "The custom role name must include the generated ID."
  }
}

run "explicit_management_group_display_name" {
  command = apply

  module {
    source = "./examples/default"
  }

  variables {
    test_management_group_display_name = "Existing test parent"
  }

  override_data {
    target = data.azapi_resource_list.test_management_groups[0]
    values = {
      output = {
        value = [
          {
            id         = "/providers/Microsoft.Management/managementGroups/other"
            properties = { displayName = "Other" }
          },
          {
            id         = "/providers/Microsoft.Management/managementGroups/existing-test-parent"
            properties = { displayName = "Existing test parent" }
          }
        ]
      }
    }
  }

  plan_options {
    target = [azapi_resource.management_group]
  }

  assert {
    condition     = azapi_resource.management_group.body.properties.details.parent.id == "/providers/Microsoft.Management/managementGroups/existing-test-parent"
    error_message = "An explicit display name must select that management group as the parent."
  }

  assert {
    condition     = length(data.azapi_resource_action.subscription_management_groups) == 0
    error_message = "An explicit display name must skip the Resource Graph lookup."
  }
}

run "custom_role_disabled" {
  command = apply

  module {
    source = "./examples/default"
  }

  variables {
    include_custom_role_definition = false
  }

  plan_options {
    target = [azapi_resource.test_role_definition]
  }

  assert {
    condition     = length(azapi_resource.test_role_definition) == 0 && length(random_uuid.test_role_definition) == 0
    error_message = "Disabling the custom role must not create a role definition."
  }

}