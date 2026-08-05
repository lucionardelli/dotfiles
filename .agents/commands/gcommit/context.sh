#!/usr/bin/env bash

# Ensure we are in a git repository
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Error: Not a git repository" >&2
    exit 1
fi

# Get staged changes
STAGED_DIFF=$(git diff --staged)

if [ -z "$STAGED_DIFF" ]; then
    echo "Error: No staged changes found. Use 'git add' to stage files." >&2
    exit 1
fi

echo "## Staged Changes"
echo
echo "$STAGED_DIFF"
