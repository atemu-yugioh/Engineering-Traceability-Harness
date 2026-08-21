# Acceptance Criterion Schema v0.1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add the first-class AcceptanceCriterion frontmatter schema and fixture-only structural coverage.

**Architecture:** AcceptanceCriterion composes the existing open BaseEntity fragment, requires one `use_case_id`, applies AC/UC identifier patterns, and closes the resulting object with `unevaluatedProperties: false`. Traceability graph semantics remain outside JSON Schema.

**Tech Stack:** YAML, JSON Schema Draft 2020-12, temporary AJV CLI validation.

**Spec:** User-provided AcceptanceCriterion schema v0.1 brief.

## Global Constraints

- Reuse existing lifecycle, metadata, schema composition, and fixture conventions.
- Add no runtime, test runner, CLI, dependency, or semantic graph validation.
- Do not add reverse Test Case or Business Rule references.

---

### Task 1: Establish AC fixture expectations

- [ ] Add three valid AC fixtures and fifteen structural invalid fixtures under `tests/fixtures/schemas/acceptance-criterion/`.
- [ ] Validate the fixtures before the schema exists and confirm the expected red failure.

### Task 2: Add the composed schema

- [ ] Add `acceptance-criterion.schema.yaml` with AC identity, one UC parent reference, common lifecycle, and final property closure.
- [ ] Register the schema in `entity-types.yaml`.

### Task 3: Verify schema regressions

- [ ] Parse all YAML and use temporary AJV Draft 2020-12 validation for AC, Business Rule, and Use Case fixtures.
- [ ] Require all valid fixtures to pass, all invalid fixtures to fail, and `git diff --check` to succeed.
