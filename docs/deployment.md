# Azure Container Apps Deployment

## Blueprint deployment

Copy `inputs-AZURE-CONTAINERAPP-ENV.yaml` into the environment's application configuration. The existing provider-specific Blueprint job selects this module and supplies `release_name`, `settings`, and the prepared `artifact`.

Pin the repository root, for example `git::https://github.com/cloudopsworks/terraform-module-azurerm-container-app-deploy.git?ref=<approved-release>`. Use the existing target directory, backend key, release identity, and provider configuration when switching from the earlier application-deploy repository. This source move does not add a Terraform module nesting level or rename existing resources.

The caller must stage absolute application artifact paths, configure the backend and providers, and give the deployment identity only the needed permissions. Do not commit credentials or sensitive settings.

## Prerequisites and ownership

Use `container_app_environment_name` for the existing environment and `identity_name` if attaching a user-assigned identity. Both lookups default to the app resource group; set `container_app_environment_resource_group` or `identity_resource_group` for resources in a different group in the same subscription. Use the corresponding `_id` instead of a name to skip a lookup. Name lookups require read access to resource metadata in the selected resource group(s).

Container Apps uses one revision with an image referenced by SHA-256. Configure a matching `registry_server` and an attached user-assigned identity with pull permission to use a private ACR. Without `target_port` there is no ingress; specify it and enable `external_ingress` to make the app externally reachable.

## Standalone Terragrunt

Blueprint consumers should not scaffold a second deployment. To generate a separate Terragrunt unit in an existing platform hierarchy, run:

```sh
terragrunt scaffold 'github.com/cloudopsworks/terraform-module-azurerm-container-app-deploy?ref=<approved-release>'
```
