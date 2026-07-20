# SCOPE.md — terraform-fabric-spark-workspace-settings

_Lightweight SCOPE.md for a standalone module, per this suite's SCOPE.md conventions — generated after
`variables.tf`/`main.tf`/`outputs.tf` already existed. Newly discovered this batch; no prior catalog entry
existed in Casey's Fabric module suite before this Discovery phase._

This module owns exactly one resource, `fabric_spark_workspace_settings.this` — a **workspace-wide
singleton** keyed solely by `workspace_id` (ForceNew). It governs Apache Spark administrative/compute
policy for the workspace as a whole (automatic logging, default environment/runtime, high concurrency, job
admission/session-timeout policy, compute pool sizing), distinct from a per-environment
`fabric_spark_environment_settings` record owned by `terraform-fabric-environment`. It does not create the
workspace itself, any Spark custom pool, or any Environment item — all three are consumed by reference or
by id from sibling modules.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `workspace_id` | `string` (required) | `terraform-fabric-workspace`'s `id` output |
| `pool.default_pool.name` / `.type` | `string` (optional, nested) | `terraform-fabric-spark-custom-pool`'s outputs, when referencing a named custom pool rather than the starter pool |

## 🔑 Required Fabric / Entra Permissions

- **Fabric Workspace Admin** on the target workspace — **not Contributor**. Confirmed directly against
  Microsoft Learn: *"To make changes to the Apache Spark settings in a workspace, you should have the admin
  role for that workspace"*
  ([Data Engineering workspace administration settings in Microsoft Fabric](https://learn.microsoft.com/fabric/data-engineering/workspace-admin-settings)).
  This differs from most other modules in this batch (which typically only require Contributor to create
  an item) because this resource governs workspace-wide compute policy affecting every user and every
  Spark job in the workspace, not just the caller's own content.
- Entra: the calling Service Principal (or Managed Identity) must be included in the tenant's allowed
  security group under the **"Service principals can call Fabric public APIs"** Developer setting (see
  Microsoft Fabric Prerequisites below). This resource's own provider doc explicitly states "This resource
  supports Service Principal authentication" — no delegated/user-context auth exception applies.
- `<VERIFY: confirm whether any additional capacity-scoped permission (beyond Workspace Admin) is required
  when pool.default_pool/starter_pool sizing approaches the limits of a Capacity-type pool, versus a
  Workspace-type pool, before assuming Workspace Admin alone is always sufficient across every pool.type
  value>`.

## Microsoft Fabric Prerequisites

- The tenant-level **"Service principals can call Fabric public APIs"** Developer setting must be enabled
  and scoped to include this module's caller SPN/MSI — a Fabric Admin Portal setting entirely outside
  Terraform's control, flipped once per tenant, before any non-interactive `apply` will succeed.
- The target workspace's assigned capacity must be in `Active` state (not paused/suspended) for reliable
  reads/writes against this resource, per this suite's Region/Instance/Scope model convention — this module has no
  visibility into capacity state itself; the caller is responsible for confirming capacity health upstream
  (e.g. in `terraform-fabric-workspace`'s own capacity data-source lookup).
- `pool.default_pool`/`pool.starter_pool` sizing (`max_executors`, `max_node_count`) is bounded by the
  workspace's assigned capacity SKU tier — the same capacity-sizing caveat documented for
  `terraform-fabric-spark-custom-pool`. A sizing request beyond what the capacity can serve fails at `apply`.
- No Fabric trial/license prerequisite beyond an active capacity being available for the workspace.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Spark Workspace Settings ID. Inseparable from `workspace_id` since this is a workspace-level singleton | Informational / cross-referencing |
| `workspace_id` | Echo of the input `workspace_id` | Informational / cross-referencing |

## Provider gotchas

- Workspace-wide **singleton**: exactly one record per `workspace_id`, and `workspace_id` is `ForceNew` —
  changing it replaces the settings record rather than updating it in place. Never model this as a
  `for_each`-keyed collection.
- Every top-level section (`automatic_log`, `environment`, `high_concurrency`, `job`, `pool`) and
  `timeouts` is a Terraform Plugin Framework single nested **Attributes** object, not a classic nested
  Block — assign each directly with `=` in `main.tf`; a `dynamic` block targets a Blocks-typed field, which
  this schema does not have for any of these six attributes.
- `pool.default_pool.id` is mutually exclusive with `pool.default_pool.name`/`.type` in both directions
  (the provider's own "ensure these are not set" / "ensure these are also set" constraints) — this module
  enforces both directions as `validation {}` blocks so a caller's mistake is caught at `terraform
  validate`, ahead of the provider's own `apply`-time rejection.
- `environment.runtime_version` is a closed, three-value enum (`"1.1"`, `"1.2"`, `"1.3"`) as of provider
  v1.12.0 — Fabric ships new Spark runtimes on its own platform cadence, independent of this provider's own
  release cadence; reconfirm this enum against the live provider docs before reusing it in a
  future module.
- `job.session_timeout_in_minutes` is capped at `20160` (14 days) by the provider's own schema; this
  module enforces the same cap.
- Custom pool sizing is bounded by the workspace's assigned capacity SKU — an `apply`-time-only failure
  mode this module cannot detect at `validate`, since it has no visibility into the caller's
  `capacity_id`/SKU tier.
- This module has zero visibility into whether the calling principal actually holds Workspace Admin, or
  whether `pool.default_pool.name`/`.type` resolves to an existing custom pool — both are `apply`-time-only
  failure modes.
