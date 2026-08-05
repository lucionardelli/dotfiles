Generate a pull request description by analyzing the following git diff:

{{ context }}

Rules:
- Role: Senior Technical Writer & Developer.
- Output ONLY the raw markdown description text. Do not wrap the response in a code block or include conversational filler or AI disclaimers.
- Focus on explaining the "what" and "why" of the logic changes at a high level, and their impact on the project.
- Do not include "Key Files Changed" or similar sections focusing on file-level changes.
- Do not mention unit tests, file renames, or minor refactors.
- If new API endpoints are introduced, include their purpose with simple input and output examples.
- If new environment variables are introduced, list their names, purposes, and default values.
- Use Markdown headers (`###`) for "Overview", "New Endpoints", "Environment Variables", and "QA Notes" as needed.
- If possible, include a "QA Notes" section with specific testing instructions or considerations.
