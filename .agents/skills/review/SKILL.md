---
name: review
description: Pre-PR review of the current branch diff (all related repos) against a project checklist, triaging findings as new, pre-existing or out of scope. Use before opening or updating a pull request, after extracting code into a shared library, or when asked to review local changes.
---

Review the changes before they reach a PR. Never run the tests unless the user asks.

## Steps

1. Identify every repo touched by the work (for example the app repo and `~/AHS/dfd-pylib-common`).
   For each: `git diff <base>...HEAD` plus uncommitted changes. Ask for the base branch if unclear.
2. Launch the `code-review` agent for each repo, in parallel, with the diff scope and the checklist below.
   If a repo's code is consumed by another, tell the agent how it is consumed.
3. Review code that was MOVED or EXTRACTED as new code. "Copied verbatim" is not a reason to skip it,
   especially when it becomes shared or public API, or gains a new consumer.
4. Triage every finding into one of:
   - **New**: introduced by this branch (fix).
   - **Pre-existing, moved as-is**: existed before the move (ask the user: fix now or defer to a ticket).
   - **Out of scope**: unrelated to the diff (mention only).
5. Report findings by severity with `file:line`, why it matters, and a proposed fix. Do not edit
   files unless the user approves.

## Checklist

- **Shared-library hygiene**: no service-specific names, tables, columns or settings in shared code;
  behaviour must be configurable by the consumer. Check that the code works when mapped or used by a
  second consumer (another declarative `Base`, async vs sync session, no Flask context).
- **Sensitive data**: logs, audit rows, errors or telemetry must not contain values of password, token,
  code, PHI or PII fields. Check excluded fields too.
- **ORM correctness**: use mapped attribute keys, not column names; `column_property` and hybrid
  attributes; Python properties vs mapped attributes; scalar vs collection relationships; unflushed
  objects whose primary key is still `None`.
- **Session and transaction lifecycle**: state that outlives a rollback or savepoint, module-level or
  ContextVar state that is not cleaned up, events firing before flush, snapshots that alias mutable values.
- **Serialization**: every value is JSON-safe (`Decimal`, `date`, `Enum`, `UUID`, bytes), falsy values
  included; snapshots are detached copies.
- **Migrations and schema**: shared definitions match existing migrations; indexes and constraints are
  declared per mapping (`declared_attr`), not as shared class-level objects; concurrent index builds.
- **Behavioural equivalence** (when refactoring): list every intentional difference from the old code.
- **Performance**: N+1 queries, missing indexes for new filters or order-bys, unbounded loops over rows.
- **Complexity and lint**: Sonar cognitive complexity of 20 or less per function, plus the repo's
  ruff, mypy and pre-commit rules.
- **Tests**: new behaviour is covered by a few focused tests, with no filler tests; tests are deterministic.
- **Docs and release**: docs updated, and version pins bumped where a library change needs a release.
