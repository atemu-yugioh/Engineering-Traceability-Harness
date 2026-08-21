# Harness Layout Refactor Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Separate vendored Harness core, project configuration, and project traceability data without introducing new runtime features.

**Architecture:** `.harness/core/` holds tool-managed vendored defaults; `.harness/harness.yaml` holds project overrides; `traceability/` holds project-owned entities. The sample BR-001 is intentionally removed so a fresh installation starts with no project data.

**Tech Stack:** Markdown, YAML, JSON Schema Draft 2020-12, Git.

**Spec:** User-provided “Refactor Engineering Traceability Harness Repository Layout” brief.

## Global Constraints

- Preserve stable entity IDs; paths are locations only.
- Do not add new entity schemas, a CLI, installer, remote dependency, or commit.
- Normal Harness updates may change only `.harness/core/**` and `.harness/VERSION`.
- Project configuration and `traceability/**` must never be silently overwritten.

---

### Task 1: Relocate ownership domains

**Files:**
- Move: core registries, schemas, and template to `.harness/core/`
- Move: root domain directories to `traceability/`
- Remove: `traceability/business-rules/BR-001-payment-limit.md`
- Create: `.harness/VERSION`, `.harness/core/entity-types.yaml`, `traceability/business-rules/.gitkeep`

- [ ] **Step 1: Move core defaults and replace the former entity registry**

Create `entity-types.yaml` with schema paths relative to the core directory; keep only BaseEntity and Business Rule schemas.

- [ ] **Step 2: Move domain directories under traceability**

Preserve empty directory markers and remove the example project entity so installation remains data-free.

### Task 2: Reconfigure and document boundaries

**Files:**
- Modify: `.harness/harness.yaml`, `README.md`, `AGENTS.md`, existing implementation documentation

- [ ] **Step 1: Reduce project configuration to overrides and traceability root**

Set `harness_version: "0.1"`, `traceability.root: traceability`, `validation.fail_on: [error]`, and empty policy overrides.

- [ ] **Step 2: Document managed ownership and update path references**

Describe core-default then project-override precedence, vendoring semantics, protected project data, and explicit-only migration behavior.

### Task 3: Validate the refactor

**Files:**
- Modify only if validation identifies a stale path or schema-resolution issue.

- [ ] **Step 1: Parse YAML and compile schemas**

Validate all YAML, compile Draft 2020-12 schemas with `base.schema.yaml` resolvable from `business-rule.schema.yaml`, and confirm the empty data root contains no entity IDs.

- [ ] **Step 2: Search for active stale paths and inspect the tree**

Require no old core or root-domain locations in active configuration and documentation.
