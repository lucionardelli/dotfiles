# AI Commands System

A provider-agnostic command system for managing custom AI prompts and commands. This allows a single source of truth for all AI instructions, which can be invoked by multiple AI CLIs (such as GitHub Copilot CLI, AGY/Gemini CLI, Claude Code, Codex CLI, and future tools).

## Target Structure

```text
~/.agents/
├── bin/
│   ├── agent-command      # Reusable prompt dispatcher
│   ├── gcommit            # Wrapper command for gcommit
│   ├── gprdesc            # Wrapper command for gprdesc
│   └── ...
├── commands/
│   ├── gcommit/           # Command folder for gcommit
│   │   ├── prompt.md      # Static instructions template
│   │   ├── context.sh     # Dynamic context gathering script
│   │   └── manifest.yaml  # Minimal metadata and configuration
│   ├── gprdesc/           # Command folder for gprdesc
│   │   ├── prompt.md
│   │   ├── context.sh
│   │   └── manifest.yaml
│   └── ...
├── adapters/
│   ├── copilot/           # Integration hooks/scripts for GitHub Copilot
│   ├── agy/               # Integration hooks/scripts for AGY/Gemini
│   ├── claude/            # Integration hooks/scripts for Claude Code
│   └── codex/             # Integration hooks/scripts for Codex CLI
├── skills/
│   ├── gcommit/
│   │   └── SKILL.md       # Native GitHub Copilot CLI skill
│   └── gprdesc/
│       └── SKILL.md       # Native GitHub Copilot CLI skill
└── README.md
```

## How It Works

1. **Dispatcher (`bin/agent-command`)**:
   - Accepts a command name (e.g. `gcommit`) and any extra arguments.
   - Loads the command's `manifest.yaml` and parses the list of scripts under `context`.
   - Passes all extra arguments (e.g., base branch name) to the context scripts.
   - Extracts the basename of each context script (without file extension) and uses it as the template placeholder name (e.g., `context.sh` -> `{{ context }}`).
   - Runs placeholder replacement on `prompt.md` with the stdout of the context script(s) and prints the final rendered prompt to stdout.

2. **Wrapper Commands (e.g. `bin/gcommit`)**:
   - Lightweight wrapper scripts placed in the path. They resolve the dispatcher relative to their own location and call:
     ```bash
     agent-command <command_name> "$@"
     ```

3. **GitHub Copilot CLI skills (`skills/<command>/SKILL.md`)**:
   - Make provider-neutral commands discoverable inside an interactive Copilot CLI
     session.
   - Delegate context gathering to the existing `agent-command` dispatcher, so
     `commands/` remains the single source of truth.
   - Are personal skills and apply across repositories.

## Adding a New Command

To add a new command, say `gexplain`:

1. Create a directory `~/.agents/commands/gexplain/`.
2. Create `~/.agents/commands/gexplain/manifest.yaml`:
   ```yaml
   name: gexplain
   description: Explain a piece of code or logic
   context:
     - ./context.sh
   ```
3. Create `~/.agents/commands/gexplain/context.sh` containing the dynamic shell context gatherer:
   ```bash
   #!/usr/bin/env bash
   # Gather context, e.g., git diff, system info, code blocks
   cat <<EOF
   ## Selected Code
   $(pbpaste)
   EOF
   ```
   Ensure this script is executable (the dispatcher will automatically run `chmod +x` if needed).
4. Create `~/.agents/commands/gexplain/prompt.md` using the placeholder:
   ```markdown
   Explain the following code snippet:

   {{ context }}

   Explain it clearly and highlight potential performance bottlenecks.
   ```
5. Create a wrapper link or script under `~/.agents/bin/gexplain`:
   ```bash
   #!/usr/bin/env bash
   DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
   exec "$DIR/agent-command" gexplain "$@"
   ```
   Run `chmod +x ~/.agents/bin/gexplain`.

6. If the command should be available inside GitHub Copilot CLI, create
   `~/.agents/skills/gexplain/SKILL.md`:
   ```markdown
   ---
   name: gexplain
   description: Explain a selected piece of code or logic. Use when asked to explain code.
   ---

   This skill is backed by `~/.agents/commands/gexplain`.

   When asked to explain code:
   1. Run `~/.agents/bin/agent-command gexplain` from the current repository.
   2. If it fails, report the error instead of inventing context.
   3. Follow the rendered prompt exactly.
   ```

   Reload skills in an active Copilot CLI session with:
   ```text
   /skills reload
   ```

   Then verify the skill with:
   ```text
   /skills info gexplain
   ```

## Adapters & Provider Integration

Adapters reside under `~/.agents/adapters/` and are designed to feed the dispatcher's output into specific AI CLIs or API endpoints.

Because the dispatcher output is a raw text prompt, adapters can wrap the dispatcher output for the respective tool.

### Examples of calling the dispatcher from adapters/integrations:

#### 1. Claude Code
If you want to feed a generated prompt to a tool like Claude Code:
```bash
# In adapters/claude/gcommit
#!/usr/bin/env bash
PROMPT=$(~/.agents/bin/agent-command gcommit "$@")
# Pass prompt to claude CLI
claude "$PROMPT"
```

#### 2. AGY / Gemini CLI
To stream the prompt output directly to the Gemini CLI or `agy`:
```bash
# In adapters/agy/gcommit
#!/usr/bin/env bash
~/.agents/bin/agent-command gcommit "$@" | agy
```

#### 3. GitHub Copilot CLI (Implemented)
Copilot adapters are implemented under `adapters/copilot/`. They resolve the
dispatcher, query it for the rendered prompt, and execute it using the local
`copilot` CLI in non-interactive mode:
```bash
# In adapters/copilot/gcommit
#!/usr/bin/env bash
AGENTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROMPT=$("$AGENTS_DIR/bin/agent-command" gcommit "$@")
exec copilot -p "$PROMPT" -s
```

To run a command through the Copilot adapter:
```bash
~/.agents/adapters/copilot/gcommit
# Or with arguments for gprdesc:
~/.agents/adapters/copilot/gprdesc develop
```

### Using commands inside an interactive Copilot CLI session

The files under `commands/` are not automatically interpreted as Copilot
slash commands. The native Copilot integration is provided by personal skills
under `~/.agents/skills/`.

Start or restart Copilot CLI, or reload skills in the current session:

```text
/skills reload
/skills list
/skills info gcommit
/skills info gprdesc
```

Invoke the skills explicitly:

```text
Use the /gcommit skill to generate a commit message.
Use the /gprdesc skill with develop as the base branch to write the PR description.
```

The skills call `~/.agents/bin/agent-command`, so they preserve the existing
dynamic context gathering and prompt templates. If a context script fails,
the error is surfaced instead of producing a prompt with missing context.

### Shell usage

To use the wrappers directly, add the bin directory to your shell `PATH`:

```bash
export PATH="$HOME/.agents/bin:$PATH"
```

Then use:

```bash
gcommit
gprdesc develop
```

Shell wrappers and Copilot skills are complementary: wrappers launch an
external provider process, while skills run within the active Copilot CLI
session.
