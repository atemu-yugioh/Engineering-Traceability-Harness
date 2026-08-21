# Engineering Traceability Harness — Agent Guidance

Phase 1 uses Markdown/YAML, Git, schema validation, and a future CLI/CI pipeline. The Git repository is the source of truth.

- Stable ID is the entity identity. File paths and file names are locations, not identities.
- The traceability model is a constrained, typed graph. Relationships are authored only once; Harness derives reverse edges.
- Schema validates document structure. Policy validates governance and traceability expectations.
- Prefer boring, inspectable, deterministic infrastructure.
- Do not expand the domain model without an explicit design decision.

Do not introduce a database, graph database, web UI, Jira dependency, Confluence dependency, AI generation, VSCode extension, or distributed services unless a future phase explicitly requests it.
