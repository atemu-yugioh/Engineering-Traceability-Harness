# Engineering Traceability Harness Phase 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the Git-native YAML/Markdown schema contract for Phase 1 traceability. This plan's original paths were superseded by the core/data layout refactor; current locations are documented in `2026-08-21-layout-refactor.md`.

**Architecture:** Markdown documents hold human-readable specifications and YAML frontmatter holds machine-readable metadata. JSON Schema validates structure; separate YAML registries define edge semantics and declared governance policies.

**Tech Stack:** Markdown, YAML, JSON Schema Draft 2020-12, Git, local YAML/JSON Schema validation.

**Spec:** `docs/superpowers/specs/2026-08-21-phase-1-bootstrap-design.md`

## Global Constraints

- The Git repository is the source of truth; IDs are stable identity and paths are locations.
- Do not add a database, UI, CLI runtime, integrations, or unfinished-entity schemas.
- Author graph edges once; reverse edges are future derived behavior.
- Keep schema validation separate from policy validation.

---

### Task 1: Create the repository contract

**Files:**
- Create: `.harness/harness.yaml`, `.harness/core/relation-types.yaml`, `.harness/core/policies.yaml`
- Create: `.harness/core/schemas/base.schema.yaml`, `.harness/core/schemas/business-rule.schema.yaml`
- Create: empty domain directory `.gitkeep` files

**Interfaces:**
- Produces: a YAML configuration registry and Draft 2020-12 schemas consumable by a future validator.

- [ ] **Step 1: Define BaseEntity and Business Rule schemas**

Create a closed BaseEntity object with required `id`, `type`, `title`, and `status`; use composition in the Business Rule schema to constrain the type, lifecycle, scope, provenance, and relation names.

- [ ] **Step 2: Define semantic registries**

Add the supplied entity registry, eight typed relations, and BR001–BR007 declarative policies, marking unevaluable policies as `future`.

- [ ] **Step 3: Parse all YAML files**

Run a local parser over every `.yaml` file and require zero parse errors.

### Task 2: Add authoring guidance and example content

**Files:**
- Create: `AGENTS.md`, `.gitignore`, and `.harness/core/templates/BR-template.md`; the initial sample Business Rule was later removed so a fresh project begins with no traceability data.
- Modify: `README.md`

**Interfaces:**
- Produces: a canonical Business Rule frontmatter shape and repository-level architectural guidance.

- [ ] **Step 1: Document constraints and authoring workflow**

Write README and AGENTS guidance that distinguish identity from location, graph edges from hierarchy, and schema from policy.

- [ ] **Step 2: Add the BR template and draft example**

Use YAML frontmatter for metadata and keep the normative rule statement in the Markdown body.

- [ ] **Step 3: Validate the example document**

Parse the frontmatter, resolve `business-rule.schema.yaml`, and validate BR-001 with a Draft 2020-12 validator.

### Task 3: Verify and publish

**Files:**
- Modify: all Phase 1 files as necessary after validation.

- [ ] **Step 1: Inspect the repository tree and run YAML/schema validation**

Confirm each requested artifact exists and the example satisfies its schema.

- [ ] **Step 2: Review the diff and commit only intended files**

Exclude the pre-existing untracked `.DS_Store`; commit the Phase 1 bootstrap with message `feat: bootstrap phase 1 traceability harness`.

- [ ] **Step 3: Push `codex/phase-1-bootstrap` to origin**

Run `git push -u origin codex/phase-1-bootstrap` and report the resulting branch URL.
