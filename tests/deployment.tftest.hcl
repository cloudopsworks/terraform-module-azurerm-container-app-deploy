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
