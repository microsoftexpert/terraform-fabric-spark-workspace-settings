# Complete example — a fuller Spark workspace policy for a production medallion workspace.
#
# automatic_log enabled, both high_concurrency flags enabled, a conservative_job_admission_enabled job
# policy with a bounded session timeout, and a pool section pinning the default pool to a named custom pool
# by name+type plus a starter_pool sizing for any items that fall back to it.
#
# > 🔒 Applying this module requires Fabric Workspace Admin on the target workspace — not Contributor. A
# > Service Principal with only Contributor on "ws-claims-bronze-prod" will get an authorization error at
# > apply time (see README § Troubleshooting).
#
# > 💡 pool.default_pool.name/.type reference an existing custom pool (e.g. sourced from
# > terraform-fabric-spark-custom-pool's outputs in a real composition — see README § end-to-end composition).
# > default_pool.id is intentionally left unset here since name+type is supplied; setting both is rejected.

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

 workspace_id = "33333333-3333-3333-3333-333333333333" # terraform-fabric-workspace's `id` output for "ws-claims-bronze-prod"

 automatic_log = {
 enabled = true
 }

 environment = {
 name = "env-claims-standard-prod"
 runtime_version = "1.3"
 }

 high_concurrency = {
 notebook_interactive_run_enabled = true
 notebook_pipeline_run_enabled = true
 }

 job = {
 conservative_job_admission_enabled = true
 session_timeout_in_minutes = 120
 }

 pool = {
 customize_compute_enabled = true

 default_pool = {
 name = "pool-claims-standard-prod"
 type = "Workspace"
 }

 starter_pool = {
 max_executors = 3
 max_node_count = 4
 }
 }

 timeouts = {
 create = "30m"
 }
}

output "spark_workspace_settings_id" {
 value = module.spark_workspace_settings.id
}
