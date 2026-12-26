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
  - [`release-prep`](skills/release-prep/SKILL.md): gets a site ready for its public launch. It covers a release checklist of content, accessibility, performance, security, hosting and search-engine checks, with scripts for links, axe-core and the keyboard. It also sets up a daily health check of production, and private notes of accounts, secrets and costs. Its templates are the checklist and the health check's script and workflow.
  - [`devops-sync`](skills/devops-sync/SKILL.md): updates a project from this repository.
- **[`new-project/`](new-project/SKILL.md):** the playbook for starting a project. It stays here, rather than being copied into each project. It covers the repositories, the shared workflow, hosting on Cloudflare Workers with a preview build for every branch, server code in the same Worker, and the project's settings. Its templates are next to it: hosting (`wrangler.jsonc`, or `wrangler-server.jsonc` with server code, and `docs/hosting.md`), the automatic sync (`sync-devops.yml`), and code (the Prettier settings, and the regex helpers with their test).
- **[`sync.sh`](sync.sh):** copies the rules and skills into a project.

## Starting a new project

Follow the playbook, [`new-project`](new-project/SKILL.md). In short:

1. **You:** create the project's repository and `<project>-screenshots` beside it, with a README so it has a `main` branch.
2. **You:** start a Claude Code session with both, and this repository, attached. Ask: "set this project up with acjay/devops".
3. **The agent** sets the project up and opens a pull request:
   - the app, if there's none yet;
   - the shared rules and skills, and the workflow that keeps them up to date;
   - the project's settings;
   - the Cloudflare configuration.
4. **You:** on GitHub, allow Actions to create pull requests in the project, so that it can sync. The agent gives you the steps.
5. **You:** connect the repository in Cloudflare's dashboard. The agent gives you the exact values. Leave the screenshots repository unconnected, so it uses no build quota.
6. **The agent** checks that the pull request gets its preview build, and you merge it.
7. **You:** add the project to this repository's `SYNC_TOKEN` token and `SYNC_PROJECTS` variable, so that changes here reach it. The agent checks that the sync runs.

**Hosting defaults to Cloudflare Workers.** Production deploys from the default branch, and every other branch gets a preview build at its own URL. The free plan covers it. A project with server code, such as calls that need an API key, runs it in the same Worker, with the keys as Cloudflare secrets.

## Adding it to an existing project

Ask the agent in the project: "set this project up with acjay/devops". It follows the same playbook, skipping what the project already has. To do the shared part by hand instead:

```bash
git clone https://github.com/acjay/devops ~/devops
```

```bash
~/devops/sync.sh path/to/project
```

This puts the rules in `.claude/devops/`, and the skills in `.claude/skills/`, where every session in the project finds them. It also adds an import of the rules to the project's `CLAUDE.md`, whose **Project settings** you then fill in.

To keep it updated automatically, copy [`sync-devops.yml`](new-project/templates/sync-devops.yml) to the project's `.github/workflows/`, and turn on **Allow GitHub Actions to create and approve pull requests** in its **Settings** → **Actions** → **General**. Without it, "sync the shared workflow" updates the project on request.

### How projects stay up to date

When the shared files change on `main`, [`trigger-syncs.yml`](.github/workflows/trigger-syncs.yml) starts the sync workflow in each project. The project then pulls the files from here, and opens a pull request. Nothing here can write to a project:

- **This repository's token can only manage workflow runs,** such as starting or cancelling them. It can't push code, or open or merge pull requests. The sync itself uses the project's own built-in Actions token.
- **The sync copies files and never runs them,** and changes only the shared files in `.claude/`.
- **A project can opt in to direct commits,** with `MODE: commit` in its own workflow file. That can't be turned on from here.

The shared files are still instructions and scripts that agents follow, so in a project that handles user data, review each sync pull request before merging it.

#### Letting this repository start the syncs

1. **Create a fine-grained token** on GitHub: your **Settings** → **Developer settings** → **Personal access tokens** → **Fine-grained tokens** → **Generate new token**.
   - **Repository access:** **Only select repositories**, and choose the projects.
   - **Permissions:** under **Repositories**, add **Actions** with **Read and write**. GitHub adds read-only **Metadata** itself. Add nothing else.
2. **Save two settings** in this repository, under **Settings** → **Secrets and variables** → **Actions**.
   - `SYNC_TOKEN`, on the **Secrets** tab: the token.
   - `SYNC_PROJECTS`, on the **Variables** tab: the projects, one `<owner>/<name>` on each line. Their names appear in this repository's logs, which are public.
3. **Test it:** run **Trigger syncs** from the **Actions** tab. It only reports that each sync started, so look for the results in each project's **Actions** tab.

To add a project later, add it to both. When the token expires, **Trigger syncs** fails: renew the token, and save it again.

The token can start any workflow in those projects that allows manual runs, so leave out a project where that would be a risk. Its sync can still be run by hand.

### Why copies, not a plugin

Claude Code plugins can't be relied on in cloud sessions:

- cloud sessions don't add plugin marketplaces that a repository lists in its settings;
- plugins enabled only in your own settings don't load there.

A project's own `.claude/` folder loads everywhere, local and cloud. The cost is a sync step when this repository changes, which each project's sync workflow does by itself.

## Changing the workflow

Edit it here, not in a project's copy:

1. Open a pull request here.
2. Once it merges, each project in `SYNC_PROJECTS` opens a pull request within minutes. To sync a project at another time, run **Sync devops** from its **Actions** tab.
