##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#     Distributed Under Apache v2.0 License

# Read ARM metadata without listing Log Analytics workspaces in the subscription.
data "azurerm_resources" "container_app_environment" {
  count = var.settings.container_app_environment_name == null ? 0 : 1

  name                = var.settings.container_app_environment_name
  resource_group_name = coalesce(var.settings.container_app_environment_resource_group, var.settings.resource_group)
  type                = "Microsoft.App/managedEnvironments"

  lifecycle {
    postcondition {
      condition     = length(self.resources) == 1
      error_message = "Expected exactly one Container Apps environment with the configured name in the configured resource group."
    }
  }
}

data "azurerm_user_assigned_identity" "identity" {
  count = var.settings.identity_name == null ? 0 : 1

  name                = var.settings.identity_name
  resource_group_name = coalesce(var.settings.identity_resource_group, var.settings.resource_group)
}

locals {
  container_app_environment_id = var.settings.container_app_environment_name == null ? var.settings.container_app_environment_id : try(one(data.azurerm_resources.container_app_environment[0].resources).id, null)
  identity_id                  = var.settings.identity_name == null ? var.settings.identity_id : data.azurerm_user_assigned_identity.identity[0].id
}
