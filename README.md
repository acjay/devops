# devops

> 🤖 **Agent-written.** This document was written by an AI agent.

The workflow shared across my projects, for the agents that work in them: how pull requests are opened, how changes are verified and how screenshots are kept. It began in [fakestory](https://github.com/acjay/fakestory).

## What's here

- **[`WORKFLOW.md`](WORKFLOW.md):** the shared rules. Each project's `CLAUDE.md` imports them.
- **[`skills/`](skills):** step-by-step procedures, with the scripts they use. The scripts need only Node and Playwright, both pre-installed in Claude Code's cloud sessions.
  - [`open-pr`](skills/open-pr/SKILL.md): opening and updating pull requests. Covers the preview URL, the Verification section, screenshots in the sibling repository, stacked pull requests, and follow-ups after a merge.
  - [`verify-refactor`](skills/verify-refactor/SKILL.md): clicks through the UI of the old and new builds and compares every state, to show a refactor changed no behavior.
  - [`verify-visual`](skills/verify-visual/SKILL.md): a pixel diff of two builds at phone and desktop widths, in light and dark, with the differences highlighted.
  - [`record-frames`](skills/record-frames/SKILL.md): records an interaction frame by frame, to catch glitches that last a frame or two.
  - [`screenshot-sheet`](skills/screenshot-sheet/SKILL.md): composes screenshots into one image.
  - [`devops-sync`](skills/devops-sync/SKILL.md): updates a project from this repository.
- **[`sync.sh`](sync.sh):** copies all of it into a project.

## Using it in a project

```bash
git clone https://github.com/acjay/devops ~/devops
```

```bash
~/devops/sync.sh path/to/project
```

This puts the rules in `.claude/devops/`, and the skills in `.claude/skills/`, where every session in the project finds them. It also adds an import of the rules to the project's `CLAUDE.md`. Fill in its **Project settings**:

- the preview URL pattern
- the screenshots repository
- the build, serve, format, type-check and test commands

Then commit the result.

Or ask the agent in the project: "set this project up with acjay/devops" (or, once it has the skills, "sync the shared workflow"). It runs the same steps and opens a pull request.

### Why copies, not a plugin

Claude Code plugins can't be relied on in cloud sessions:

- cloud sessions don't add plugin marketplaces that a repository lists in its settings;
- plugins enabled only in your own settings don't load there.

A project's own `.claude/` folder loads everywhere, local and cloud. The cost is a sync step when this repository changes, and `devops-sync` makes that a one-line request.

### Outside the repository

The workflow also expects two things to be set up for each project:

1. **Preview builds:** connect the project's repository to a host that builds every pushed branch at its own URL. Cloudflare Workers does this for fakestory. Put the URL pattern in the project's settings.
2. **A screenshots repository** next to it, e.g. `<project>-screenshots`, with a `main` branch. Don't connect it to the host, so screenshots don't use build quota. In cloud sessions, attach it to the session along with the project.

## Changing the workflow

Edit it here, not in a project's copy:

1. Open a pull request here.
2. Once it merges, sync each project.
