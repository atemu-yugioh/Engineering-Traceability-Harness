# Engineering Traceability Harness

Engineering Traceability Harness is a Git-native foundation for maintaining engineering traceability as inspectable Markdown documents with YAML metadata. Phase 1 establishes the repository contract—schemas, typed relationship definitions, policies, and a Business Rule authoring model—without introducing an application runtime.

## Phase 1 goals

- Keep the repository as the source of truth.
- Give every entity a stable, immutable ID; paths and file names are locations only.
- Model traceability as a constrained typed graph, with each edge authored once.
- Separate structural schema validation from governance policy validation.
- Provide a small foundation for future CLI and CI validation.

## Conceptual graph

```text
Feature
   ↓
Business Rule
   ↓
Use Case
   ↓
Acceptance Criteria
   ↓
Test Case

Decision / Change Request provide provenance and evolution context.
```

This is a conceptual flow, not a strict hierarchy. Typed shortcut edges are allowed where the relation registry permits them—for example, an Acceptance Criterion may directly verify a Business Rule. Reverse edges are derived by the future Harness; they are not authored twice.

## Repository structure

```text
.harness/                 Harness configuration, schemas, relation and policy registries
templates/                Authoring templates
features/                 Future Feature documents
business-rules/           Business Rule documents
use-cases/                Future Use Case documents
acceptance-criteria/      Future Acceptance Criterion documents
test-cases/               Future Test Case documents
decisions/                Future Decision and ADR documents
changes/                  Future Change Request documents
releases/                 Future Release documents
```

## Example Business Rule

[`BR-001`](business-rules/BR-001-payment-limit.md) is a draft Business Rule stating that a payment must not exceed the current outstanding payable balance. Its frontmatter carries identity, lifecycle, owner, scope, provenance, tags, and typed relationships; its Markdown body holds the human-readable rule.

## Schema and policy

Schemas answer whether a document is structurally valid: required fields, ID format, types, allowed Business Rule statuses, and metadata shapes. Policies express governance and traceability expectations such as requiring confirmation for an approved rule. The initial policy registry is declarative only; it does not pretend to enforce policy until a future policy engine exists.

## Deliberate non-goals

Phase 1 does not build a database, graph database, web UI, dashboard, external requirement-management integration, GitHub App, VSCode extension, AI generation, identity system, or distributed service. The intended future pipeline is:

```text
Markdown → Frontmatter Parser → Schema Validator → Entity Registry
         → Reference Validator → Relationship Validator → Policy Engine
         → Traceability Graph
```
