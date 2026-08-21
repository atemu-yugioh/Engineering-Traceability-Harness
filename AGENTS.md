# Engineering Traceability Harness — Agent Guidance

Phase 1 uses Markdown/YAML, Git, schema validation, and a future CLI/CI pipeline. The Git repository is the source of truth.

- Stable ID is identity. Path is location. Title is presentation.
- The traceability model is a graph, not a strict hierarchy. Relationships are typed and authored only once; Harness derives reverse edges.
- Schema validates document structure. Policy validates governance and traceability expectations.
- Prefer boring, inspectable, deterministic infrastructure.
- Do not expand the domain model without an explicit design decision.

Harness distribution files live under `.harness/core/`. Harness core is tool-managed and vendored so Git history reproduces the exact schemas, policies, and templates used by each revision.

`.harness/harness.yaml` is project-managed configuration. `traceability/` is project-owned domain knowledge. Harness installation or normal update operations must never silently modify `.harness/harness.yaml` or `traceability/**`; an explicit migration command is required for any future transformation of project-owned traceability documents.

Configuration precedence is Harness core defaults followed by project `harness.yaml` overrides. A normal future update may replace only `.harness/core/**` and `.harness/VERSION`.

Do not introduce a database, graph database, web UI, Jira dependency, Confluence dependency, AI generation, VSCode extension, or distributed services unless a future phase explicitly requests it.
