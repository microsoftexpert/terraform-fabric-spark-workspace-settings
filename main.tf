# NOTE on nested sections / `timeouts`: the live v1.12.0 schema (confirmed against the live provider schema,
# provider_doc_id 12766496) marks `automatic_log`, `environment`, `high_concurrency`,
# `job`, `pool`, and `timeouts` as Terraform Plugin Framework single nested Attributes objects, not classic
# SDKv2 nested Blocks — the resource's own Example Usage assigns every one of them directly with `=`
# (e.g. `automatic_log = { enabled = true }`), never as a `dynamic "automatic_log" { content {... } }`
# block. Assigning via `=` here mirrors that confirmed live shape and Terraform passes `null` through
# cleanly when the caller hasn't populated a given section, matching the provider's own all-optional
# schema — no section requires a caller value for `terraform plan`/`apply` to succeed.
#
# This resource is a workspace-level singleton — exactly one settings record per `workspace_id` (ForceNew
# on that field) — so it is modeled as this module's sole keystone `this`, not a for_each collection.
resource "fabric_spark_workspace_settings" "this" {
 workspace_id = var.workspace_id

 automatic_log = var.automatic_log
 environment = var.environment
 high_concurrency = var.high_concurrency
 job = var.job
 pool = var.pool

 timeouts = var.timeouts != null ? {
 create = try(var.timeouts.create, null)
 read = try(var.timeouts.read, null)
 update = try(var.timeouts.update, null)
 delete = try(var.timeouts.delete, null)
 }: null
}
