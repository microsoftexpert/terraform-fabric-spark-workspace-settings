# Basic example — the safe empty call.
#
# No automatic_log, environment, high_concurrency, job, or pool overrides. This is the module's secure
# default shape: the settings resource is created and placed under Terraform management for this
# workspace, but every section is left `null`, so Fabric's own existing workspace-level Spark defaults are
# left completely untouched. Useful for a workspace that only needs the resource to exist under Terraform
# management with no overrides — e.g. to formally adopt a workspace's Spark settings into IaC before any
# team is ready to opinionate on pool/job/environment policy.
#
# > 🔒 Applying this module requires Fabric Workspace Admin on the target workspace — not Contributor — since
# > this resource governs workspace-wide Spark compute policy rather than creating an item. See README §7.

terraform {
 required_version = ">= 1.12.0"
 required_providers {
 fabric = {
 source = "microsoft/fabric"
 version = "~> 1.12.0"
 }
 }
}

module "spark_workspace_settings" {
 source = "../../"

 workspace_id = "00000000-0000-0000-0000-000000000000" # replace with terraform-fabric-workspace's `id` output, e.g. for "ws-claims-bronze-prod"
}

output "spark_workspace_settings_id" {
 value = module.spark_workspace_settings.id
}
