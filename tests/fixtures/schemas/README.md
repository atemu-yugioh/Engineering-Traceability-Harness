# Schema Fixtures

Fixtures are YAML frontmatter payloads grouped by entity type and expected outcome:

- `valid/` documents must validate against the named entity schema.
- `invalid/` documents must fail structural validation against the named entity schema.

They are data fixtures only. Phase 1 intentionally has no committed test runner or validator dependency.
