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
.
├── .harness/
│   ├── VERSION
│   ├── core/
│   │   ├── entity-types.yaml
│   │   ├── relation-types.yaml
│   │   ├── policies.yaml
│   │   ├── schemas/
│   │   └── templates/
│   └── harness.yaml
├── traceability/
│   ├── features/
│   ├── business-rules/
│   ├── use-cases/
│   ├── acceptance-criteria/
│   ├── test-cases/
│   ├── decisions/
│   ├── changes/
│   └── releases/
├── README.md
└── AGENTS.md
```

## Ownership boundaries

`.harness/core/` answers **how** the Harness interprets and validates traceability. It is vendored, tool-managed distribution content; a future `harness update` may replace `.harness/core/**` and `.harness/VERSION`.

`.harness/harness.yaml` answers **how this project configures** the Harness. It is project-owned and contains project-specific settings and future overrides. Conceptual precedence is Harness core defaults followed by `harness.yaml` overrides; policy overrides extend the core policy registry rather than duplicate it.

`traceability/` answers **what traceability knowledge exists in this project**: requirements, rules, use cases, acceptance criteria, tests, decisions, changes, and releases. It is project-owned. Installation and normal updates must never silently create, replace, or modify traceability documents. Any future transformation requires an explicit migration operation, separate from update.

The initial layout deliberately contains no sample entities. A new project starts with empty traceability directories; its first Business Rule is project data, not Harness distribution content.

## Schema and policy

Schemas answer whether a document is structurally valid: required fields, ID format, types, allowed Business Rule statuses, and metadata shapes. Policies express governance and traceability expectations such as requiring confirmation for an approved rule. The initial policy registry is declarative only; it does not pretend to enforce policy until a future policy engine exists.

## Deliberate non-goals

Phase 1 does not build a database, graph database, web UI, dashboard, external requirement-management integration, GitHub App, VSCode extension, AI generation, identity system, or distributed service. The intended future pipeline is:

```text
Markdown → Frontmatter Parser → Schema Validator → Entity Registry
         → Reference Validator → Relationship Validator → Policy Engine
         → Traceability Graph
```
