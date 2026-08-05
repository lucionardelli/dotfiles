Generate a concise, descriptive git commit message for the following staged changes:

{{ context }}

Rules:
- Output ONLY the raw commit message. Do not include markdown code fences, conversational text, AI disclaimers, or emojis.
- Do not use Conventional Commit prefixes (e.g., feat, fix).
- Do not include "Co-authored-by:" attribution.
- Focus on WHAT changed and WHY. Explain motivation and implementation strategy only if it helps understanding.
- Avoid mentioning filenames, file paths, or function names unless they are essential to understanding the change.

Format:
Summary (required)
- Imperative mood, approximately 50 characters, no trailing period.

Optional body
- One to three short paragraphs explaining why the change was made and how it works.
- Wrap lines at approximately 72 characters.
