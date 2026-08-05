---
name: gprdesc
description: Generate a pull request description from the current branch and its diff against a base branch. Use when asked to write or improve a PR description.
---

This skill is backed by the provider-neutral command definition at
`~/.agents/commands/gprdesc`.

When asked to generate a pull request description:

1. Use the requested base branch if one was provided.
2. Otherwise, let the command use its configured base-branch fallback.
3. Run `~/.agents/bin/agent-command gprdesc [base-branch]` from the current repository.
4. If the command fails, report its error instead of inventing a description.
5. Follow the rendered prompt exactly.
6. Return only the generated raw Markdown description.
