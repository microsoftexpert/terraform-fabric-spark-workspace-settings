variable "workspace_id" {
 type = string
 description = <<-EOT
 The GUID of the Workspace this Spark Workspace Settings record governs. Required; ForceNew — changing
 this value replaces the settings record rather than updating it in place, since the provider keys
 `fabric_spark_workspace_settings` solely by `workspace_id` (there is exactly one settings record per
 workspace). Consume as the `id` output of terraform-fabric-workspace.

 This resource governs workspace-wide Spark administrative/compute policy, not per-item behavior — the
 Service Principal applying this module needs Fabric **Workspace Admin** on the target workspace, not
 Contributor (see README § Required Fabric / Entra Permissions).
 EOT

 validation {
 condition = length(var.workspace_id) > 0
 error_message = "workspace_id must not be empty."
 }
}

variable "automatic_log" {
 type = object({
 enabled = optional(bool)
 })
 default = null
 description = <<-EOT
 Optional Automatic Log settings for the workspace's Spark notebooks. Left `null` by default (the
 provider omits the section entirely and the workspace keeps whatever automatic-log posture it already
 has, per this suite's Secure-by-default convention — this module manages the resource without silently overriding
 an existing workspace's behavior) — set explicitly to change it.

 enabled = optional(bool) # true enables automatic logging of Spark session metrics/output
 EOT
}

variable "environment" {
 type = object({
 name = optional(string)
 runtime_version = optional(string)
 })
 default = null
 description = <<-EOT
 Optional default Spark Environment settings for the workspace. Left `null` by default — the provider
 omits the section and the workspace's existing default environment/runtime is left untouched.

 name = optional(string) # display name of the default Spark environment for this workspace
 runtime_version = optional(string) # one of "1.1" | "1.2" | "1.3" (see validation below)

 `runtime_version` is a closed, provider-defined enum current as of provider v1.12.0
 (https://learn.microsoft.com/fabric/data-engineering/runtime). Fabric ships new runtime versions on its
 own cadence, independent of this module or the fabric provider's own release cadence — reconfirm this
 enum against the live provider docs before assuming it is still complete; do not treat a
 validation failure here as proof the value is invalid without first checking whether Fabric has shipped
 a newer runtime this list doesn't yet include.
 EOT

 validation {
 condition = var.environment == null || var.environment.runtime_version == null || contains(["1.1", "1.2", "1.3"], var.environment.runtime_version)
 error_message = "environment.runtime_version must be one of: 1.1, 1.2, 1.3 (per the live v1.12.0 fabric_spark_workspace_settings schema)."
 }
}

variable "high_concurrency" {
 type = object({
 notebook_interactive_run_enabled = optional(bool)
 notebook_pipeline_run_enabled = optional(bool)
 })
 default = null
 description = <<-EOT
 Optional High Concurrency settings for the workspace's Spark sessions. Left `null` by default — the
 provider omits the section and the workspace's existing high-concurrency posture is left untouched.

 notebook_interactive_run_enabled = optional(bool) # allow interactive notebook runs to share a session
 notebook_pipeline_run_enabled = optional(bool) # allow pipeline-triggered notebook runs to share a session
 EOT
}

variable "job" {
 type = object({
 conservative_job_admission_enabled = optional(bool)
 session_timeout_in_minutes = optional(number)
 })
 default = null
 description = <<-EOT
 Optional Spark job admission and session-timeout policy for the workspace. Left `null` by default — the
 provider omits the section and the workspace's existing job policy is left untouched.

 conservative_job_admission_enabled = optional(bool) # reserve max cores for active Spark jobs before starting new ones
 session_timeout_in_minutes = optional(number) # inactive-session termination timeout; max 20160 (14 days)
 EOT

 validation {
 condition = var.job == null || var.job.session_timeout_in_minutes == null || var.job.session_timeout_in_minutes <= 20160
 error_message = "job.session_timeout_in_minutes must be at most 20160 (14 days), per the live fabric_spark_workspace_settings schema."
 }
}

variable "pool" {
 type = object({
 customize_compute_enabled = optional(bool)
 default_pool = optional(object({
 id = optional(string)
 name = optional(string)
 type = optional(string)
 }))
 starter_pool = optional(object({
 max_executors = optional(number)
 max_node_count = optional(number)
 }))
 })
 default = null
 description = <<-EOT
 Optional Spark compute pool policy for the workspace. Left `null` by default — the provider omits the
 section and the workspace's existing pool configuration is left untouched.

 customize_compute_enabled = optional(bool) # allow item authors to override compute at the item level

 default_pool = optional(object({
 id = optional(string) # Pool GUID; "00000000-0000-0000-0000-000000000000" means "use the Starter Pool"
 name = optional(string) # Pool display name; "Starter Pool" means "use the Starter Pool"
 type = optional(string) # one of "Capacity" | "Workspace" — must be set together with `name`
 }))
 # `id` is mutually exclusive with `name`/`type` (the provider's own "ensure these are not set"
 # constraint) — reference an existing custom pool by `name` + `type` (e.g. sourced from
 # terraform-fabric-spark-custom-pool), OR pin to the starter pool via `id`, never both.

 starter_pool = optional(object({
 max_executors = optional(number) # maximum executor count for the workspace's starter pool
 max_node_count = optional(number) # maximum node count for the workspace's starter pool
 }))

 Pool sizing here is bounded by the workspace's assigned capacity SKU — a `starter_pool` or
 `default_pool` sizing request that exceeds what the assigned capacity can serve fails at `apply`, not at
 `validate`, since this module has no visibility into the caller's `capacity_id`/SKU tier.
 EOT

 validation {
 condition = (var.pool == null || var.pool.default_pool == null || (var.pool.default_pool.id == null || (var.pool.default_pool.name == null && var.pool.default_pool.type == null)))
 error_message = "pool.default_pool.id is mutually exclusive with pool.default_pool.name/.type — set either id (e.g. the all-zero GUID for the starter pool) OR name+type (a named custom pool), never both."
 }

 validation {
 condition = (var.pool == null || var.pool.default_pool == null || ((var.pool.default_pool.name == null) == (var.pool.default_pool.type == null)))
 error_message = "pool.default_pool.name and pool.default_pool.type must be set together — supplying one without the other is rejected by the provider's own schema constraint."
 }
}

variable "timeouts" {
 type = object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
 description = <<-EOT
 Optional per-operation timeout overrides for `fabric_spark_workspace_settings`, passed through to the
 resource's `timeouts` object. Each value is a duration string (e.g. "30m", "1h"). Omit any operation to
 use the provider's default. This resource has no `tags` argument — it is not a workspace-hosted item,
 it is the workspace-wide Spark admin settings singleton itself (see this suite's Naming conventions for
 the confirmed per-resource `tags` split).
 EOT
}
