---
name: gcommit
description: Generate a concise commit message from the currently staged changes. Use when asked to create or suggest a git commit message.
---

This skill is backed by the provider-neutral command definition at
`~/.agents/commands/gcommit`.

When asked to generate a commit message:

1. Run `~/.agents/bin/agent-command gcommit` from the current repository.
2. If the command fails, report its error instead of inventing a commit message.
3. Follow the rendered prompt exactly.
4. Return only the generated commit message, without Markdown fences or commentary.
