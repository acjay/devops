#!/usr/bin/env bash
# Copy the shared workflow and skills into a project, so every session there follows them:
# local ones, and cloud ones, which only see what's in the project's repository.
#
#   ./sync.sh <project-dir>
#
# It writes:
#   <project>/.claude/devops/WORKFLOW.md   the shared rules, imported by the project's CLAUDE.md
#   <project>/.claude/devops/SOURCE        which version of devops it came from
#   <project>/.claude/skills/<name>/       each shared skill, replacing the copy from the last sync
# and, if the project's CLAUDE.md doesn't import WORKFLOW.md yet, adds the import (creating
# CLAUDE.md, with a Project settings template, if there's none). Run it again to update.

set -euo pipefail

project="${1:?Usage: sync.sh <project-dir>}"
devops="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project="$(cd "$project" && pwd)"

shared="$project/.claude/devops"
skills="$project/.claude/skills"
mkdir -p "$shared" "$skills"

# The rules, and where they came from.
cp "$devops/WORKFLOW.md" "$shared/WORKFLOW.md"
version="$(git -C "$devops" rev-parse --short HEAD 2>/dev/null || echo unknown)"
cat > "$shared/SOURCE" <<EOF
Copied from https://github.com/acjay/devops at $version by sync.sh.
Change these files there, not here, then sync again (the devops-sync skill does this).
EOF

# The skills: those from the last sync are replaced, and any devops no longer has, removed.
if [[ -f "$shared/skills.txt" ]]; then
  while read -r name; do
    [[ -n "$name" ]] && rm -rf "${skills:?}/$name"
  done < "$shared/skills.txt"
fi
: > "$shared/skills.txt"
for skill in "$devops"/skills/*/; do
  name="$(basename "$skill")"
  cp -R "$skill" "$skills/$name"
  echo "$name" >> "$shared/skills.txt"
done

# The project's CLAUDE.md imports the rules.
claude_md="$project/CLAUDE.md"
if [[ ! -f "$claude_md" ]]; then
  cat > "$claude_md" <<'EOF'
# Notes for AI agents

> 🤖 **Agent-written.** This document was written by an AI agent.

## Project settings

The shared workflow (below) refers to these.

- **Preview URL:** `https://<branch>-<project>.<account>.workers.dev`
- **Screenshots repository:** `<owner>/<project>-screenshots`
- **Default branch:** `main`
- **Build:** `npm run build`. **Serve a build:** `npx vite preview --outDir <dir> --port <port>`
- **Format:** `npm run format`. **Type-check:** `npx tsc --noEmit -p .`. **Test:** `npm test`
EOF
  echo "Created $claude_md: fill in its Project settings."
fi
if ! grep -q '@.claude/devops/WORKFLOW.md' "$claude_md"; then
  cat >> "$claude_md" <<'EOF'

## Shared workflow

This project follows the workflow shared across projects, from [acjay/devops](https://github.com/acjay/devops), copied into `.claude/` by its sync script:

@.claude/devops/WORKFLOW.md
EOF
  echo "Added the shared workflow's import to $claude_md."
fi

echo "Synced devops $version into $project: WORKFLOW.md and $(wc -l < "$shared/skills.txt" | tr -d ' ') skills."
