output "id" {
 value = fabric_spark_workspace_settings.this.id
 description = "The Spark Workspace Settings ID. Primary output — this resource is a workspace-level singleton, so this ID is unique to and inseparable from workspace_id."
}

output "workspace_id" {
 value = fabric_spark_workspace_settings.this.workspace_id
 description = "Echo of the input workspace_id, for cross-referencing. This resource has no display_name/description of its own — governance naming lives entirely on the referenced workspace (see this suite's Naming conventions)."
}
