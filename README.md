# 📊 Microsoft Fabric **Spark Workspace Settings** Terraform Module

> Manages the workspace-wide Apache Spark administrative settings singleton
> (`fabric_spark_workspace_settings`) — automatic logging, the default Spark environment, high-concurrency
> session sharing, job admission/session-timeout policy, and compute pool configuration — targeting the
> `microsoft/fabric` provider `~> 1.12.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?style=flat-square&logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/microsoft%2Ffabric-~%3E1.12.0-0F6CBD?style=flat-square)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB?style=flat-square)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5?style=flat-square)
![Resources](https://img.shields.io/badge/resources-1-2E7D32?style=flat-square)
![Posture](https://img.shields.io/badge/posture-plan--only-143551?style=flat-square)

---

## 🧩 Overview

- Creates and manages exactly one Fabric Spark Workspace Settings record
 (`fabric_spark_workspace_settings.this`) — a workspace-wide **singleton** keyed solely by `workspace_id`
 (ForceNew).
- **Newly discovered this batch** — no prior catalog entry existed in this suite's Fabric module catalog
 before this Discovery phase.
- Governs workspace-level Apache Spark administrative/compute policy: automatic logging
 (`automatic_log`), the default Spark environment and runtime version (`environment`), high-concurrency
 session sharing (`high_concurrency`), job admission and session-timeout policy (`job`), and compute pool
 sizing — default pool and starter pool (`pool`).
- **Distinct from a per-environment `fabric_spark_environment_settings` record** (see
 `terraform-fabric-environment`) — this module governs Spark policy for the workspace as a whole, not the
 configuration of any individual Environment item.
- Every top-level section is optional; the empty call creates the resource under Terraform management
 without changing any of the workspace's existing Spark behavior.

> 💡 **Why it matters:** unlike almost every other module in this batch, applying this module requires
> Fabric **Workspace Admin**, not Contributor — it governs workspace-wide compute policy (pool sizing, job
> admission, session timeouts) that affects every user and every Spark job running in the workspace, not
> just the item the caller happens to be creating. A caller with only Contributor access will get an
> authorization error at `apply`, not at `plan` (this module has no visibility into the caller's actual
> Fabric RBAC role at `validate` time).

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
graph LR
 workspace["terraform-fabric-workspace"]:::keystone
 settings["terraform-fabric-spark-workspace-settings"]:::this
 pool["terraform-fabric-spark-custom-pool"]:::sibling
 environment["terraform-fabric-environment"]:::sibling

 workspace -->|"workspace_id"| settings
 pool -->|"pool.default_pool name + type"| settings
 settings -.->|"distinct from (per-environment settings)"| environment

 classDef this fill:#0F6CBD,color:#FFFFFF,stroke:#0F6CBD;
 classDef keystone fill:#143551,color:#FFFFFF,stroke:#143551;
 classDef sibling fill:#E8EAED,color:#1A1A1A,stroke:#B0B7C0;

 class settings this;
 class workspace keystone;
 class pool,environment sibling;
```

This module never creates the workspace it configures — it consumes `terraform-fabric-workspace`'s `id`
output as its required `workspace_id`. `pool.default_pool.name`/`.type` can reference a custom pool created
by `terraform-fabric-spark-custom-pool` (a sibling module, not yet authored in this batch as of this writing).
`terraform-fabric-environment` is shown as a related-but-distinct sibling: it manages a specific Environment
item's own settings, whereas this module manages the workspace-wide default environment pointer and
runtime version.

---

## 🧬 What this builds

```mermaid
graph TD
 workspace_id["workspace_id"]
 automatic_log["automatic_log"]
 environment_input["environment"]
 high_concurrency["high_concurrency"]
 job["job"]
 pool_input["pool"]
 timeouts["timeouts"]

 this["fabric_spark_workspace_settings.this"]:::this

 workspace_id -->|"required, ForceNew"| this
 automatic_log -->|"optional"| this
 environment_input -->|"optional"| this
 high_concurrency -->|"optional"| this
 job -->|"optional"| this
 pool_input -->|"optional"| this
 timeouts -->|"optional"| this

 this -->|"id"| id_out["id"]
 this -->|"workspace_id"| workspace_id_out["workspace_id"]

 classDef this fill:#0F6CBD,color:#FFFFFF,stroke:#0F6CBD;
 classDef io fill:#E8EAED,color:#1A1A1A,stroke:#B0B7C0;

 class this this;
 class workspace_id,automatic_log,environment_input,high_concurrency,job,pool_input,timeouts,id_out,workspace_id_out io;
```

**Resource inventory:** 1 resource — `fabric_spark_workspace_settings.this` (single instance, the sole
keystone; not a `for_each` collection, since the provider keys this resource solely by `workspace_id` and
there is exactly one settings record per workspace).

---

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| Provider | `microsoft/fabric` `~> 1.12.0` |
| Provider configuration | **None in this module** — the caller configures `provider "fabric" {}` (auth, tenant, any preview toggle) at the root |

**Schema notes that bite** (confirmed against the live v1.12.0 schema,
provider_doc_id `12766496`):

- This is a **workspace-wide singleton** — exactly one `fabric_spark_workspace_settings` record per
 `workspace_id`, and `workspace_id` is `ForceNew` — changing it replaces the settings record rather than
 updating it in place.
- Every top-level section (`automatic_log`, `environment`, `high_concurrency`, `job`, `pool`) is
 **Optional**, so a caller can create this resource with zero configuration and inherit whatever Spark
 defaults the workspace already has (starter pool, `20` minute session timeout, Optimistic job admission,
 etc., per Fabric's own platform defaults documented at
 [Data Engineering workspace administration settings](https://learn.microsoft.com/fabric/data-engineering/workspace-admin-settings)).
- `automatic_log`, `environment`, `high_concurrency`, `job`, `pool`, and `timeouts` are all Terraform Plugin
 Framework single nested **Attributes** objects, not classic SDKv2 nested Blocks — the provider's own
 Example Usage assigns every one of them directly with `=` (e.g. `automatic_log = { enabled = true }`),
 and this module's `main.tf` mirrors that shape rather than using `dynamic "automatic_log" { content {
... } }`-style blocks.
- `pool.default_pool.id` is **mutually exclusive** with `pool.default_pool.name` + `.type` — the provider's
 own schema states "Ensure that if an attribute is set, these are not set" in both directions. Set `id`
 (e.g. the all-zero GUID for the starter pool) OR `name`+`type` (a named custom pool), never both — this
 module enforces both mutual-exclusion directions as `validation {}` blocks at `terraform validate` time,
 ahead of the provider's own `apply`-time rejection.
- `environment.runtime_version` is a **closed, three-value enum** (`"1.1"`, `"1.2"`, `"1.3"`) as of provider
 v1.12.0. Fabric ships new Spark runtime versions on its own platform cadence
 ([Apache Spark runtimes](https://learn.microsoft.com/fabric/data-engineering/runtime)), independent of
 this provider's own ~biweekly release cadence — **reconfirm this enum against the live
 provider docs before relying on it again**; a `validate`-time rejection here is not proof the
 value is wrong if Fabric has shipped a newer runtime since this module was authored.
- `job.session_timeout_in_minutes` is capped at `20160` (14 days) by the provider's own schema; this
 module enforces the same cap as a `validation {}` block.
- Custom pool sizing (`pool.default_pool`/`pool.starter_pool`) is bounded by the workspace's assigned
 capacity SKU — a sizing request the assigned capacity can't serve fails at `apply`, not at `validate`,
 since this module has no visibility into the caller's `capacity_id`/SKU tier (same caveat documented for
 `terraform-fabric-spark-custom-pool`).
- This resource explicitly documents Service Principal authentication support in its own provider doc
 (`-> This resource supports Service Principal authentication.`) — no delegated/user-context auth
 exception applies here, unlike some Git-integration or OneLake-shortcut resources.

---

## 🔑 Required Fabric / Entra Permissions

- **Fabric Workspace Admin** on the target workspace — **not Contributor**. Confirmed directly against
 Microsoft Learn: *"To make changes to the Apache Spark settings in a workspace, you should have the admin
 role for that workspace"*
 ([Data Engineering workspace administration settings in Microsoft Fabric](https://learn.microsoft.com/fabric/data-engineering/workspace-admin-settings)).
 This is a materially more privileged action than creating an item (which typically only needs
 Contributor) because it governs workspace-wide compute policy affecting every user and every Spark job in
 the workspace, not just the caller's own content.
- Entra: the calling Service Principal (or Managed Identity) must be included in the tenant's allowed
 security group under the **"Service principals can call Fabric public APIs"** Developer setting (see
 Microsoft Fabric Prerequisites below) — this resource's own provider doc explicitly confirms Service
 Principal authentication is supported, so no delegated-auth exception applies.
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
 visibility into capacity state itself; the caller is responsible for confirming capacity health (e.g. via
 a `data "fabric_capacity"` lookup with a `lifecycle { postcondition {... } }` guard upstream in
 `terraform-fabric-workspace`).
- `pool.default_pool`/`pool.starter_pool` sizing (`max_executors`, `max_node_count`) is bounded by the
 workspace's assigned capacity SKU tier — the same capacity-sizing caveat documented for
 `terraform-fabric-spark-custom-pool`. A sizing request beyond what the capacity can serve fails at `apply`.
- No Fabric trial/license prerequisite beyond an active capacity being available for the workspace.

---

## 📁 Module Structure

```
terraform-fabric-spark-workspace-settings/
├── providers.tf # required_providers (fabric ~> 1.12.0), no provider {} block
├── variables.tf # workspace_id, automatic_log, environment, high_concurrency, job, pool, timeouts
├── main.tf # fabric_spark_workspace_settings.this (sole keystone, singleton)
├── outputs.tf # id, workspace_id
├── README.md # this file
├── SCOPE.md # lightweight cross-module contract (standalone)
└── examples/
 ├── basic/ # safe empty call — accept all Fabric workspace defaults
 └── complete/ # fuller policy — automatic_log, high_concurrency, job, pool (named default_pool + starter_pool sizing)
```

---

## ⚙️ Quick Start

```hcl
# Caller's root module configures the provider — never this module.
provider "fabric" {
  tenant_id     = var.tenant_id
  client_id     = var.client_id
  client_secret = var.client_secret # sourced from Key Vault / pipeline secret, never literal
}

module "spark_workspace_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-spark-workspace-settings.git?ref=v1.0.0"

  workspace_id = module.workspace.id # terraform-fabric-workspace's `id` output
}
```

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| `workspace_id` | `string` (required) | `terraform-fabric-workspace`'s `id` output |
| `pool.default_pool.name` / `.type` | `string` (optional, nested) | `terraform-fabric-spark-custom-pool`'s outputs, when referencing a named custom pool rather than the starter pool |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Spark Workspace Settings ID. Inseparable from `workspace_id` since this is a workspace-level singleton | Informational / cross-referencing |
| `workspace_id` | Echo of the input `workspace_id` | Informational / cross-referencing |

---

## 📚 Example Library

<details><summary><strong>1 · Zero-config defaults (safe empty call)</strong></summary>

The module's secure default shape — every section left `null`. Creates the resource under Terraform
management without changing any of the workspace's existing Spark behavior.

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id # e.g. for "ws-claims-bronze-prod"
}
```
</details>

<details><summary><strong>2 · automatic_log enabled</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  automatic_log = {
    enabled = true
  }
}
```
</details>

<details><summary><strong>3 · high_concurrency — both flags enabled</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  high_concurrency = {
    notebook_interactive_run_enabled = true
    notebook_pipeline_run_enabled    = true
  }
}
```
</details>

<details><summary><strong>4 · Reserve max cores for active Spark jobs (conservative job admission)</strong></summary>

> ℹ️ Disables Fabric's default Optimistic job admission in favor of reserving the maximum cores active jobs
> need up front — trades job start throughput for job reliability under contention.

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  job = {
    conservative_job_admission_enabled = true
  }
}
```
</details>

<details><summary><strong>5 · Job session-timeout tuning</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  job = {
    session_timeout_in_minutes = 60
  }
}
```
</details>

<details><summary><strong>6 · Default Spark environment — runtime_version "1.1"</strong></summary>

> ⚠️ `runtime_version` is a closed, provider-defined enum current as of v1.12.0 — reconfirm against live
> provider docs before assuming this value is still supported; Fabric retires older runtimes over time.

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  environment = {
    runtime_version = "1.1"
  }
}
```
</details>

<details><summary><strong>7 · Default Spark environment — runtime_version "1.2"</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  environment = {
    runtime_version = "1.2"
  }
}
```
</details>

<details><summary><strong>8 · Default Spark environment — named environment + runtime_version "1.3"</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  environment = {
    name            = "env-claims-standard-prod"
    runtime_version = "1.3"
  }
}
```
</details>

<details><summary><strong>9 · default_pool pinned to the starter pool via id</strong></summary>

> 💡 `"00000000-0000-0000-0000-000000000000"` is the provider's own sentinel meaning "use the Starter
> Pool." `name`/`type` must be left unset when `id` is supplied — the mutual-exclusion `validation {}`
> block rejects setting both.

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  pool = {
    default_pool = {
      id = "00000000-0000-0000-0000-000000000000"
    }
  }
}
```
</details>

<details><summary><strong>10 · default_pool referencing a named custom pool by name + type</strong></summary>

> 💡 In a real composition, `name`/`type` are typically sourced from `terraform-fabric-spark-custom-pool`'s
> outputs rather than hardcoded (see the end-to-end composition below).

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  pool = {
    default_pool = {
      name = "pool-claims-standard-prod"
      type = "Workspace"
    }
  }
}
```
</details>

<details><summary><strong>11 · starter_pool sizing</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  pool = {
    starter_pool = {
      max_executors  = 3
      max_node_count = 4
    }
  }
}
```
</details>

<details><summary><strong>12 · Allow item-level compute customization</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  pool = {
    customize_compute_enabled = true
  }
}
```
</details>

<details><summary><strong>13 · Custom timeouts</strong></summary>

```hcl
module "spark_workspace_settings" {
  source = "../../"

  workspace_id = module.workspace.id

  timeouts = {
    create = "30m"
    update = "15m"
  }
}
```
</details>

<details><summary><strong>14 · Fleet-wide governance across multiple workspaces</strong></summary>

> 💡 A caller wraps this module in its own `for_each` to stamp out a consistent Spark compute policy
> (session timeout, job admission) across a bronze/silver/gold medallion set — the same pattern
> `terraform-fabric-workspace`'s example library uses for naming.

```hcl
locals {
  medallion_workspace_ids = {
    bronze = module.workspace_bronze.id
    silver = module.workspace_silver.id
    gold   = module.workspace_gold.id
  }
}

module "spark_workspace_settings" {
  source   = "../../"
  for_each = local.medallion_workspace_ids

  workspace_id = each.value

  job = {
    conservative_job_admission_enabled = true
    session_timeout_in_minutes         = 60
  }
}
```
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition</strong></summary>

Wires a workspace, a named custom Spark pool, and this module's workspace-wide settings — the composition
a real production data-engineering workspace looks like in this library, pinning the workspace default pool
to the custom pool rather than the starter pool.

```hcl
module "workspace" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-workspace.git?ref=v1.0.0"

  display_name = "ws-claims-bronze-prod"
  description  = "Bronze-layer claims ingestion workspace — prod. Owner: Data Engineering."
  capacity_id  = data.fabric_capacity.shared.id
}

module "spark_custom_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-spark-custom-pool.git?ref=v1.0.0"

  workspace_id = module.workspace.id
  name         = "pool-claims-standard-prod"
  #... node family / sizing inputs per that module's own schema
}

module "spark_workspace_settings" {
  source = "git::https://github.com/microsoftexpert/terraform-fabric-spark-workspace-settings.git?ref=v1.0.0"

  workspace_id = module.workspace.id

  automatic_log = {
    enabled = true
  }

  high_concurrency = {
    notebook_interactive_run_enabled = true
    notebook_pipeline_run_enabled    = true
  }

  job = {
    conservative_job_admission_enabled = true
    session_timeout_in_minutes         = 120
  }

  pool = {
    customize_compute_enabled = true

    default_pool = {
      name = module.spark_custom_pool.name
      type = "Workspace"
    }

    starter_pool = {
      max_executors  = 3
      max_node_count = 4
    }
  }
}
```

> 🔒 Applying `spark_workspace_settings` here requires Fabric **Workspace Admin** on
> `module.workspace.id` — a pipeline SPN with only Contributor (sufficient for `spark_custom_pool` and most
> item modules) will fail at `apply` on this module specifically. Grant Workspace Admin explicitly for any
> pipeline identity that applies this module.
</details>

---

## 📥 Inputs

| Variable | Type | Default | Notes |
|---|---|---|---|
| `workspace_id` | `string` | — (required) | ForceNew; consume from `terraform-fabric-workspace`'s `id` output |
| `automatic_log` | `object({ enabled = optional(bool) })` | `null` | Left unset — inherits existing workspace behavior |
| `environment` | `object({ name = optional(string), runtime_version = optional(string) })` | `null` | `runtime_version` constrained to `"1.1"` \| `"1.2"` \| `"1.3"` |
| `high_concurrency` | `object({ notebook_interactive_run_enabled = optional(bool), notebook_pipeline_run_enabled = optional(bool) })` | `null` | Left unset — inherits existing workspace behavior |
| `job` | `object({ conservative_job_admission_enabled = optional(bool), session_timeout_in_minutes = optional(number) })` | `null` | `session_timeout_in_minutes` capped at `20160` (14 days) |
| `pool` | `object({ customize_compute_enabled = optional(bool), default_pool = optional(object({...})), starter_pool = optional(object({...})) })` | `null` | `default_pool.id` mutually exclusive with `.name`/`.type` |
| `timeouts` | `object({...})` | `null` | Applies to `fabric_spark_workspace_settings.this` |

<details><summary>Full <code>object</code> schemas</summary>

```hcl
variable "environment" {
  type = object({
    name            = optional(string)
    runtime_version = optional(string) # one of: "1.1", "1.2", "1.3"
  })
  default = null
}

variable "pool" {
  type = object({
    customize_compute_enabled = optional(bool)
    default_pool = optional(object({
      id   = optional(string) # "00000000-0000-0000-0000-000000000000" = starter pool
      name = optional(string) # e.g. "Starter Pool" or a custom pool name
      type = optional(string) # one of: "Capacity", "Workspace" — must be set together with `name`
    }))
    starter_pool = optional(object({
      max_executors  = optional(number)
      max_node_count = optional(number)
    }))
  })
  default = null
}

variable "timeouts" {
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}
```
</details>

---

## 🧾 Outputs

| Output | Description | Sensitive |
|---|---|---|
| `id` | Spark Workspace Settings ID | — |
| `workspace_id` | Echo of the input `workspace_id` | — |

---

## 🧠 Architecture Notes

- All five optional sections (`automatic_log`, `environment`, `high_concurrency`, `job`, `pool`) and
 `timeouts` are Terraform Plugin Framework single nested Attributes objects on the resource, not classic
 nested Blocks — `main.tf` assigns each one directly with `=` (`automatic_log = var.automatic_log`, etc.),
 mirroring the provider's own Example Usage. No `dynamic` block is needed anywhere in this module; `null`
 passes through cleanly when a caller hasn't populated a given section, matching the provider's own
 all-optional schema. `timeouts` follows the same direct-assignment pattern used in
 `terraform-fabric-workspace`, expanded via a ternary + `try` so a caller-supplied partial `timeouts` object
 (e.g. only `create` set) doesn't error on the unset fields.
- `pool.default_pool.id` is mutually exclusive with `pool.default_pool.name`/`.type` — enforced by two
 `validation {}` blocks on `var.pool` (one for the exclusion itself, one requiring `name` and `type` be
 set together) so a caller's mistake is caught at `terraform validate`, ahead of the provider's own
 `apply`-time rejection.
- This resource is modeled as a **true singleton**, not a `for_each`-keyed collection: `workspace_id` is
 `ForceNew` and the provider itself enforces exactly one settings record per workspace — there is no
 plural relationship to key a map over, unlike `fabric_workspace_role_assignment` or similar child
 collections elsewhere in this library.
- This module has zero visibility into whether the calling principal actually holds Workspace Admin on the
 target workspace, or whether `pool.default_pool.name`/`.type` resolves to a Spark pool that actually
 exists — both are `apply`-time-only failure modes (see 🧪 Testing and 🔍 Troubleshooting).

---

## 🧱 Design Principles

| Concern | Safe default | Opt-out |
|---|---|---|
| `automatic_log` | `null` — leave workspace's existing automatic-log posture untouched | Caller supplies `{ enabled = true }` (or `false`) |
| `environment` | `null` — leave workspace's existing default environment/runtime untouched | Caller supplies `name`/`runtime_version` |
| `high_concurrency` | `null` — leave workspace's existing high-concurrency posture untouched | Caller supplies either or both flags |
| `job` | `null` — leave workspace's existing job admission/session-timeout policy untouched | Caller supplies `conservative_job_admission_enabled`/`session_timeout_in_minutes` |
| `pool` | `null` — leave workspace's existing pool configuration untouched | Caller supplies `default_pool`/`starter_pool`/`customize_compute_enabled` |

Unlike most modules in this library, this module's secure default isn't a specific opinionated policy — it
is **"manage the resource under Terraform without overriding anything the workspace already has."** Every
section defaults to `null`, so the empty call (see Example 1) changes nothing about the workspace's
existing Spark behavior; a caller must be explicit to change any workspace-wide compute policy. This is
this module's realization of this suite's Secure-by-default convention: the empty call must produce the safe (here,
*no-op*) result.

---

## 🚀 Runbook

```powershell
cd C:\GitHubCode\newfabricmodules\terraform-fabric-spark-workspace-settings
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin consumers to `?ref=v1.0.0` — never a branch. This module is plan-only; a human applies from a reviewed,
approved CI pipeline.

---

## 🧪 Testing

- `terraform validate` catches: a malformed `environment.runtime_version` (not one of `"1.1"`/`"1.2"`/
 `"1.3"`), a `job.session_timeout_in_minutes` over `20160`, and the `pool.default_pool.id`-vs-`.name`/
 `.type` mutual-exclusion violation (in either direction).
- `terraform fmt -check` catches formatting drift without silently rewriting files.
- **Not caught offline:** whether the calling principal actually holds Fabric Workspace Admin on the target
 workspace (this fails only at `apply`, with an authorization error), whether a
 `pool.default_pool.name`/`.type` combination actually resolves to an existing custom pool, whether
 `pool.starter_pool`/`default_pool` sizing exceeds what the workspace's assigned capacity SKU can serve,
 and whether the tenant's "Service principals can call Fabric public APIs" setting is enabled. These
 require a live `plan`/`apply` against a real tenant.

---

## 💬 Example Output

```
module.spark_workspace_settings.id = "3f8a1c2d-6b4e-4f7a-9c1d-2e3f4a5b6c7d"
module.spark_workspace_settings.workspace_id = "8f4e2c1a-9b3d-4a7e-b2f1-6c5d8e9f0a1b"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` fails with an authorization/403 error on `fabric_spark_workspace_settings.this` | Calling SPN/MSI only has Contributor (or lower) on the workspace, not Admin | Grant Fabric **Workspace Admin** on the target workspace to the pipeline identity applying this module |
| `terraform validate` rejects a `pool.default_pool` block setting both `id` and `name` | `id` is mutually exclusive with `name`/`type` per the provider's own schema constraint | Set either `id` (e.g. the all-zero GUID for the starter pool) OR `name`+`type` (a custom pool), never both |
| `apply` fails on `pool.default_pool` even though `validate` passed | `name`/`type` resolved to a custom pool that doesn't exist in the workspace, or `id` doesn't match an existing pool GUID | Confirm the referenced pool exists (e.g. via `terraform-fabric-spark-custom-pool`'s outputs) before applying |
| `apply` fails or is rejected on `pool.starter_pool`/`default_pool` sizing | Requested `max_executors`/`max_node_count` exceeds the workspace's assigned capacity SKU limits | Reduce the sizing request, or assign a larger capacity SKU to the workspace |
| `terraform validate` rejects `environment.runtime_version` | Value isn't one of the three enum values modeled in this module's `validation {}` | Reconfirm the current live enum via the live provider docs — Fabric ships new runtimes on its own cadence and this module's enum can lag |
| Entire module fails on every apply, every environment | Tenant-level "Service principals can call Fabric public APIs" setting not enabled | Have a Fabric administrator flip the Developer setting in the Fabric Admin Portal |

---

## 🔗 Related Docs

- [`fabric_spark_workspace_settings` provider resource docs](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/spark_workspace_settings)
- [Data Engineering workspace administration settings in Microsoft Fabric](https://learn.microsoft.com/fabric/data-engineering/workspace-admin-settings)
- [Apache Spark workspace administration settings FAQ](https://learn.microsoft.com/fabric/data-engineering/spark-admin-settings-faq)
- [Roles in workspaces in Microsoft Fabric](https://learn.microsoft.com/fabric/fundamentals/roles-workspaces)
- [Apache Spark runtimes in Microsoft Fabric](https://learn.microsoft.com/fabric/data-engineering/runtime)
- Sibling modules: `terraform-fabric-workspace`, `terraform-fabric-spark-custom-pool`, `terraform-fabric-environment`
- This module's `SCOPE.md`
