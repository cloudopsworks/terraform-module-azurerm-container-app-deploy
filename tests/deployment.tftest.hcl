##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#     Distributed Under Apache v2.0 License

mock_provider "azurerm" {}

run "container_app_digest" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      resource_group               = "deploy-rg"
      container_app_environment_id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.App/managedEnvironments/example-environment"
      identity_id                  = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/example"
      registry_server              = "sample.azurecr.io"
      target_port                  = 8080
      external_ingress             = true
    }
    artifact = { image = "sample.azurecr.io/apps/example@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" }
  }

  assert {
    condition     = azurerm_container_app.this.template[0].container[0].image == "sample.azurecr.io/apps/example@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
    error_message = "The OCI artifact must be deployed by digest."
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].target_port == 8080
    error_message = "The specified ingress port must be exposed."
  }
}

run "container_app_rejects_tag" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      resource_group               = "deploy-rg"
      container_app_environment_id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.App/managedEnvironments/example-environment"
      identity_id                  = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/example"
      registry_server              = "sample.azurecr.io"
      target_port                  = 8080
      external_ingress             = true
    }
    artifact = { image = "sample.azurecr.io/apps/example:mutable" }
  }

  expect_failures = [azurerm_container_app.this]
}

run "container_app_named_environment_and_identity" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      resource_group                           = "deploy-rg"
      container_app_environment_name           = "example-environment"
      container_app_environment_resource_group = "platform-rg"
      identity_name                            = "example"
      registry_server                          = "sample.azurecr.io"
      target_port                              = 8080
      external_ingress                         = true
    }
    artifact = { image = "sample.azurecr.io/apps/example@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" }
  }

  override_data {
    target = data.azurerm_resources.container_app_environment
    values = { resources = [{ id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/platform-rg/providers/Microsoft.App/managedEnvironments/example-environment", name = "example-environment", resource_group_name = "platform-rg", type = "Microsoft.App/managedEnvironments", location = "eastus", tags = {} }] }
  }

  override_data {
    target = data.azurerm_user_assigned_identity.identity
    values = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/identity-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/example" }
  }

  assert {
    condition     = data.azurerm_resources.container_app_environment[0].name == "example-environment" && data.azurerm_resources.container_app_environment[0].resource_group_name == "platform-rg" && azurerm_container_app.this.container_app_environment_id == "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/platform-rg/providers/Microsoft.App/managedEnvironments/example-environment"
    error_message = "Resolve the environment name in the specified resource group."
  }

  assert {
    condition     = data.azurerm_user_assigned_identity.identity[0].name == "example" && data.azurerm_user_assigned_identity.identity[0].resource_group_name == "deploy-rg" && azurerm_container_app.this.registry[0].identity == "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/identity-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/example" && one(azurerm_container_app.this.identity[0].identity_ids) == "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/identity-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/example"
    error_message = "Resolve the identity in the app group and attach it to the app and registry."
  }
}

run "container_app_rejects_environment_name_and_id" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      resource_group                 = "deploy-rg"
      container_app_environment_id   = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/platform-rg/providers/Microsoft.App/managedEnvironments/example-environment"
      container_app_environment_name = "example-environment"
      identity_id                    = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/example"
      registry_server                = "sample.azurecr.io"
      target_port                    = 8080
      external_ingress               = true
    }
    artifact = { image = "sample.azurecr.io/apps/example@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" }
  }

  expect_failures = [var.settings]
}
