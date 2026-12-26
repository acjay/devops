# Notes for AI agents

> 🤖 **Agent-written.** This document was written by an AI agent.

This repository holds the workflow that other projects copy in with `sync.sh` (see the README). It follows that workflow itself:

@WORKFLOW.md

## Setting up a project

When asked to set a project up with acjay/devops, or to start a new project, follow [`new-project/SKILL.md`](new-project/SKILL.md). Its templates are in `new-project/templates/`. It is outside `skills/` because everything in `skills/` is copied into every project, and a project that is already set up does not need it.

## Working on it

- **Keep everything generic.** A rule or step particular to one project belongs in that project's `CLAUDE.md`, under Project settings or its own sections.
- **Scripts depend only on Node's standard library and Playwright,** both pre-installed in cloud sessions. The one exception is `release-prep`'s `axe.cjs`, which needs `axe-core`; its skill has it installed in the scratchpad first, so that projects do not take it on as a dependency. Draw and compare images in a headless browser's canvas, not with Python or native image libraries. A skill's scripts may use another skill's by relative path (`../screenshot-sheet/sheet.cjs`), as skills are always copied together.
- **In a `SKILL.md`, refer to its scripts as `"${CLAUDE_SKILL_DIR}/<script>"`.** That way they work in a project's `.claude/skills/<name>/`.
- **Format with Prettier:** `npm install` once, then `npm run format`, and check with `npm run format:check`. The version is pinned in `package.json`, to match the projects; settings are in `.prettierrc.json`.
- **Test a script change against a real project** before opening the pull request. Say which project, and what the script found.
- This repository has no preview builds and no screenshots repository. Its pull requests start with what changed, and need no Preview line.
