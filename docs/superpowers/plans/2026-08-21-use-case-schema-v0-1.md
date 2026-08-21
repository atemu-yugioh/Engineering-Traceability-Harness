# Use Case Schema v0.1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a narrowly scoped Use Case frontmatter schema and fixture-only structural validation coverage.

**Architecture:** BaseEntity remains an open reusable composition fragment. Business Rule and Use Case compose it, apply entity-specific constraints, then close their final shapes with `unevaluatedProperties: false`. Fixtures are YAML data only; validation uses a temporary Draft 2020-12 validator and introduces no committed runtime.

**Tech Stack:** YAML, JSON Schema Draft 2020-12, AJV CLI used temporarily.

**Spec:** User-provided “Continue Phase 1 — Use Case schema v0.1” brief.

## Global Constraints

- Do not add a CLI, test runner, package dependency, or new entity schema beyond Use Case.
- Keep cross-entity relation semantics out of entity schemas.
- Keep fixtures under `tests/fixtures/schemas/<entity-type>/{valid,invalid}/`.
- Do not commit validation tooling.

---

### Task 1: Establish fixture expectations

**Files:**
- Create: valid and invalid Use Case YAML fixtures, one valid Business Rule regression fixture, fixture README

- [ ] **Step 1: Add valid fixtures**

Cover a normal approved use case, a minimal draft use case, and multi-segment IDs with mixed step actors.

- [ ] **Step 2: Add invalid fixtures**

Create one fixture for each required missing field, invalid ID/step/root shape, empty optional array, and invalid lifecycle state.

- [ ] **Step 3: Run temporary validation before implementation**

Expect Use Case validation to fail because the schema does not yet exist.

### Task 2: Implement composed schemas

**Files:**
- Modify: `.harness/core/schemas/base.schema.yaml`, `.harness/core/schemas/business-rule.schema.yaml`, `.harness/core/entity-types.yaml`
- Create: `.harness/core/schemas/use-case.schema.yaml`

- [ ] **Step 1: Open the BaseEntity root composition**

Remove only the root-level `additionalProperties: false`.

- [ ] **Step 2: Apply entity ID constraints and Use Case shape**

Add the BR ID pattern. Compose BaseEntity into Use Case, require its canonical intent and main-flow fields, and close only the final object.

- [ ] **Step 3: Register the schema**

Set the Use Case entity schema path relative to `.harness/core/`.

### Task 3: Validate all fixtures

**Files:**
- Modify only to correct identified schema or fixture mismatches.

- [ ] **Step 1: Parse all YAML and compile references**

Require BaseEntity references to resolve from both concrete schemas.

- [ ] **Step 2: Validate expected outcomes**

Require every valid Use Case and Business Rule fixture to validate and every invalid Use Case fixture to fail.
